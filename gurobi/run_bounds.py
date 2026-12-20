"""Bound the 20 MAALPS large instances using the new placement formulation.

Use a compact relaxation for an initial bound and give the remaining solve
time to the exact formulation in large_packing.py.

Summing the original placement variables over time keeps the frequency
constraints: a selected level f requires exactly f placements and f <= T.
Replace pixel non-overlap by total capacity in each discount block and allow
fractional placement counts. Every original schedule then maps to this model.

An ad's overlap with a block is the product of its horizontal and vertical
overlaps. Between starts where an ad edge meets a block boundary, each axis's
overlap is linear. So the coverage vector (and discounted revenue) of any
placement is a convex combination of the four surrounding breakpoint
placements. These columns suffice for the relaxation without rounding any
ad or banner dimensions.
"""

import argparse
import csv
from functools import reduce
from math import gcd, isfinite
from pathlib import Path

import numpy as np
from gurobipy import GRB, Env, Model, quicksum
from scipy.io import loadmat

from large_packing import exact_bound


ROOT = Path(__file__).resolve().parent.parent
MATLAB = ROOT / "data"
# (name, width, height), in Batch2.m and large_instances.mat order.
BANNERS = [
    ("Leader board", 728, 90),
    ("Half banner", 234, 60),
    ("Square button", 125, 125),
    ("Skyscraper", 120, 600),
    ("Large rectangle", 336, 280),
]
TIME_SLOTS = (3, 5, 8, 10)
ALGORITHMS = ("LJA", "OA", "GSA", "RGRASP", "PLJA", "BRA")
BLOCK = 100
# Use hundreds of pixels in the solver and convert back when reporting revenue.
AREA_UNIT = 100
STATUS_NAMES = {
    GRB.OPTIMAL: "OPTIMAL",
    GRB.TIME_LIMIT: "TIME_LIMIT",
    GRB.INTERRUPTED: "INTERRUPTED",
    GRB.MEM_LIMIT: "MEM_LIMIT",
}


def block_edges(length):
    return np.array([*range(0, length, BLOCK), length])


def block_discounts(percentage, rows, columns):
    # discount_banner.m and Langendoen et al. (2024), Eq. (17), Fig. 4.
    # The banner starts 100 pixels from the top and left of the web page.
    viewing_time = percentage[1 : rows + 1, 1 : columns + 1]
    span = viewing_time.max() - viewing_time.min()
    if span == 0:
        return np.zeros_like(viewing_time)
    return 0.2 * (viewing_time.max() - viewing_time) / span


def axis_overlaps(edges, size):
    """Lengths covered in each block at the feasible breakpoint starts."""
    last_start = edges[-1] - size
    starts = np.union1d(edges, edges - size)
    starts = starts[(starts >= 0) & (starts <= last_start)]
    ends = starts + size
    overlaps = np.minimum(ends[:, None], edges[1:]) - np.maximum(
        starts[:, None], edges[:-1]
    )
    return np.unique(overlaps.clip(min=0), axis=0)


def placement_areas(x_edges, y_edges, ad_width, ad_height):
    horizontal = axis_overlaps(x_edges, ad_width)
    vertical = axis_overlaps(y_edges, ad_height)
    return np.einsum("yr,xc->yxrc", vertical, horizontal).reshape(
        len(vertical) * len(horizontal), -1
    ) / AREA_UNIT


def add_packing_bounds(model, counts, ad_widths, ad_heights, width, height, slots):
    # Flooring coordinates and sizes in each axis preserves both separation
    # and containment. Each resulting grid therefore gives an area inequality.
    for step_width in np.unique(ad_widths):
        for step_height in np.unique(ad_heights):
            areas = (ad_widths // step_width) * (ad_heights // step_height)
            grid_capacity = slots * (width // step_width) * (height // step_height)
            model.addConstr(quicksum(int(areas[i]) * counts[i] for i in np.flatnonzero(areas))
                            <= grid_capacity)

    # Ads that cannot fit side by side or one above the other must use
    # different slots, even if they would satisfy the area inequalities.
    conflicts = ((ad_widths[:, None] + ad_widths > width)
                 & (ad_heights[:, None] + ad_heights > height))
    for first, second in zip(*np.nonzero(np.triu(conflicts, k=1))):
        model.addConstr(counts[first] + counts[second] <= slots)


def relaxation(env, ads, x_edges, y_edges, slots, price_factor, time_limit, threads):
    width, height = x_edges[-1], y_edges[-1]
    block_widths, block_heights = np.diff(x_edges), np.diff(y_edges)
    capacity = slots * np.outer(block_heights, block_widths) / AREA_UNIT
    rows, columns = capacity.shape
    price_factor = price_factor.ravel()
    ad_widths, ad_heights, targets = ads[:, 2:5].astype(int).T
    if (ad_widths.min() < 1 or ad_widths.max() > width
            or ad_heights.min() < 1 or ad_heights.max() > height
            or targets.min() < 1 or targets.max() > slots):
        raise ValueError("Invalid ad size or frequency for this banner.")

    with Model("MAALPS_large_upper_bound", env=env) as model:
        model.Params.TimeLimit = time_limit
        model.Params.Threads = threads
        model.Params.MIPFocus = 3
        model.Params.MIPGap = 0
        model.Params.MIPGapAbs = 0
        model.ModelSense = GRB.MAXIMIZE
        used = model.addMVar(rows * columns, ub=capacity.ravel(), name="block_area")
        # A horizontal (vertical) line can use only a multiple of the
        # common ad width (height) divisor. Apply this bound to each strip.
        width_unit = reduce(gcd, ad_widths)
        height_unit = reduce(gcd, ad_heights)
        for row in range(rows):
            strip_width = (width // width_unit) * width_unit
            model.addConstr(used[row * columns : (row + 1) * columns].sum()
                            <= slots * block_heights[row] * strip_width / AREA_UNIT)
        for column in range(columns):
            strip_height = (height // height_unit) * height_unit
            model.addConstr(used[column::columns].sum()
                            <= slots * block_widths[column] * strip_height / AREA_UNIT)

        areas_by_size = {}
        block_terms = [[] for _ in range(rows * columns)]
        counts = []
        for i, (ad_width, ad_height, target, mpp) in enumerate(
            zip(ad_widths, ad_heights, targets, ads[:, 1])
        ):
            size = (ad_width, ad_height)
            if size not in areas_by_size:
                areas_by_size[size] = placement_areas(x_edges, y_edges, *size)
            areas = areas_by_size[size]
            base_price = mpp * (areas @ price_factor)
            y = model.addVars(int(target), vtype=GRB.BINARY, name=f"y_{i}")
            model.addConstr(y.sum() <= 1)
            counts.append(quicksum(f * y[f - 1] for f in range(1, target + 1)))
            for f in range(1, target + 1):
                # The original x[t,i,f,p,q], summed over t and relaxed.
                x = model.addVars(
                    len(areas), obj=(base_price * (f / target)).tolist(),
                    name=f"x_{i}_{f}",
                )
                model.addConstr(x.sum() == f * y[f - 1])
                for placement, block in zip(*np.nonzero(areas)):
                    block_terms[block].append(areas[placement, block] * x[placement])
        for block, terms in enumerate(block_terms):
            model.addConstr(used[block].item() == quicksum(terms))
        add_packing_bounds(model, counts, ad_widths, ad_heights, width, height, slots)

        model.optimize()
        status = STATUS_NAMES.get(model.Status, str(model.Status))
        if model.Status not in (GRB.OPTIMAL, GRB.TIME_LIMIT, GRB.INTERRUPTED):
            raise RuntimeError(f"Unexpected Gurobi status {status}.")
        solver_bound = model.ObjBound
        if not isfinite(solver_bound) or abs(solver_bound) >= GRB.INFINITY:
            # Valid even if the solver stops before producing a finite bound.
            bound = ads[:, 1].max() * (capacity.ravel() @ price_factor) * AREA_UNIT
            source = "discounted_capacity"
        else:
            bound = solver_bound * AREA_UNIT
            source = "gurobi"
        return bound, source, model.Runtime


def upper_bound(env, ads, width, height, slots, percentage, time_limit, threads, snapshot_path):
    x_edges = block_edges(width)
    y_edges = block_edges(height)
    price_factor = 1 - block_discounts(percentage, len(y_edges) - 1, len(x_edges) - 1)
    # Reserve most of the budget for the exact MIP. The relaxation normally
    # finishes well within its cap and provides a useful bound before presolve.
    initial_bound, source, initial_runtime = relaxation(
        env, ads, x_edges, y_edges, slots, price_factor, min(5, time_limit / 2), threads
    )
    bound = initial_bound
    status, exact_runtime, solver_bound, incumbent = "NOT_RUN", 0.0, None, None
    metrics = {}
    remaining = time_limit - initial_runtime
    if remaining > 0:
        status_code, exact_runtime, solver_bound, incumbent, metrics = exact_bound(
            env, ads, x_edges, y_edges, price_factor, slots, AREA_UNIT, initial_bound,
            remaining, threads, snapshot_path,
        )
        if status_code not in STATUS_NAMES:
            raise RuntimeError(f"Unexpected exact Gurobi status {status_code}.")
        status = STATUS_NAMES[status_code]
        if not isfinite(solver_bound) or abs(solver_bound) >= GRB.INFINITY * AREA_UNIT:
            solver_bound = None
        if solver_bound is not None and solver_bound < bound:
            bound, source = solver_bound, "gurobi_exact"
    if source == "gurobi":
        source = "gurobi_relaxation"
    return {
        "status": status,
        "solve_seconds": initial_runtime + exact_runtime,
        "exact_solve_seconds": exact_runtime,
        "upper_bound": bound,
        "bound_source": source,
        "initial_upper_bound": initial_bound,
        "gurobi_exact_bound": solver_bound,
        "gurobi_exact_incumbent": incumbent,
        **metrics,
    }


def positive(value):
    number = float(value)
    if not isfinite(number) or number <= 0:
        raise argparse.ArgumentTypeError("must be a finite positive number")
    return number


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--instance", type=int, action="append", choices=range(1, 21),
                        help="MATLAB cell ID, repeatable (default: all 20)")
    parser.add_argument("--time-limit", type=positive, default=60, help="Gurobi seconds per instance")
    parser.add_argument("--threads", type=int, default=4, help="Gurobi threads per instance")
    parser.add_argument("--output", type=Path, help="CSV path, defaults beside this script")
    parser.add_argument("--solver-log", action="store_true", help="show Gurobi progress")
    parser.add_argument("--seed", type=int, default=0, help="Gurobi random seed")
    parser.add_argument("--placements-dir", type=Path, help="directory for exact incumbent placements")
    args = parser.parse_args()
    if args.threads < 1:
        parser.error("--threads must be at least 1")
    default_csv = "large_instance_bounds_selected.csv" if args.instance else "large_instance_bounds.csv"
    output_path = args.output or Path(__file__).resolve().parent / default_csv
    output_path.parent.mkdir(parents=True, exist_ok=True)
    placements_dir = args.placements_dir or output_path.with_name(output_path.stem + "_placements")
    placements_dir.mkdir(parents=True, exist_ok=True)
    instances = loadmat(MATLAB / "large_instances.mat")["cellArray_Adsets"].ravel()
    percentage = loadmat(
        MATLAB / "percentage_viewing_time.mat"
    )["percentage"]
    history = loadmat(MATLAB / "results_allb_allalg.mat")["results_all_b_all_alg"]
    instance_ids = dict.fromkeys(args.instance or range(1, 21))

    with Env(empty=True) as env:
        env.setParam("OutputFlag", int(args.solver_log))
        env.setParam("Seed", args.seed)
        env.start()
        with output_path.open("w", newline="", encoding="utf-8") as output:
            writer = None
            for instance_id in instance_ids:
                banner_index, slot_index = divmod(instance_id - 1, len(TIME_SLOTS))
                name, width, height = BANNERS[banner_index]
                slots = TIME_SLOTS[slot_index]
                ads = instances[instance_id - 1]
                rows = history[(history[:, 0] == banner_index + 1) & (history[:, 1] == slots)]
                rows = rows[np.argsort(rows[:, 2])]
                if not np.array_equal(rows[:, 2], np.arange(1, len(ALGORITHMS) + 1)):
                    raise ValueError(f"Expected six saved GA results for instance {instance_id}.")
                ga_revenues = rows[:, 6]
                best_index = np.argmax(ga_revenues)
                best_revenue = ga_revenues[best_index]
                snapshot_path = placements_dir / f"instance_{instance_id:02d}.csv"
                result = upper_bound(env, ads, width, height, slots, percentage,
                                     args.time_limit, args.threads, snapshot_path)
                bound = result["upper_bound"]
                if bound <= 0 or best_revenue > bound + 1e-8 * bound:
                    raise ValueError(f"Invalid bound or mismatched GA results for instance {instance_id}.")
                # A conservative ceiling on (true optimum - GA) / true optimum.
                gaps = 100 * np.maximum(0, 1 - ga_revenues / bound)
                incumbent = result["gurobi_exact_incumbent"]
                best_feasible = max(best_revenue, incumbent) if incumbent is not None else best_revenue
                record = {
                    "instance": instance_id, "banner": name, "width_px": width,
                    "height_px": height, "slots": slots, "ads": len(ads),
                    "time_limit_seconds": args.time_limit, "threads": args.threads,
                    "seed": args.seed,
                    **result,
                    "gurobi_gap_pct": 100 * max(0, 1 - incumbent / bound)
                    if incumbent is not None else None,
                    "best_ga": ALGORITHMS[best_index], "best_ga_revenue": best_revenue,
                    "best_ga_gap_pct": gaps[best_index],
                    "best_feasible_revenue": best_feasible,
                    "best_feasible_gap_pct": 100 * max(0, 1 - best_feasible / bound),
                    **{f"ga_{name.lower()}_gap_pct": gap for name, gap in zip(ALGORITHMS, gaps)},
                }
                if writer is None:
                    writer = csv.DictWriter(output, fieldnames=record)
                    writer.writeheader()
                writer.writerow(record)
                output.flush()
                print(f"{instance_id:02} {name}, T={slots}: {result['status']} "
                      f"in {result['solve_seconds']:.2f}s, upper bound {bound:,.2f}, "
                      f"best GA gap at most {gaps[best_index]:.2f}%, "
                      f"incumbent {incumbent}, fill {result.get('gurobi_fillrate')}, "
                      f"freq {result.get('gurobi_frequency_rate')}", flush=True)


if __name__ == "__main__":
    main()
