"""Verify saved incumbent schedules and merge the four experiment batches."""

import argparse
import csv
import hashlib
import json
import platform
from math import isclose, isfinite
from pathlib import Path

import numpy as np
from scipy.io import loadmat

from placement_metrics import summarize_placements


ROOT = Path(__file__).resolve().parent
MATLAB = ROOT.parent / "data"
ALGORITHMS = ("LJA", "OA", "GSA", "RGRASP", "PLJA", "BRA")
INTEGER_FIELDS = {
    "slot", "ad_id", "x_px", "y_px", "width_px", "height_px",
    "requested_frequency", "actual_frequency",
}


def read_csv(path):
    with path.open(newline="", encoding="utf-8") as file:
        return list(csv.DictReader(file))


def check_close(actual, expected, name):
    if not isclose(float(actual), float(expected), abs_tol=1e-8, rel_tol=1e-9):
        raise ValueError(f"{name}: {actual} differs from {expected}")


def verify(run_dir):
    rows = []
    for batch in sorted(run_dir.glob("batch_*.csv")):
        rows.extend(read_csv(batch))
    rows.sort(key=lambda row: int(row["instance"]))
    if [int(row["instance"]) for row in rows] != list(range(1, 21)):
        raise ValueError("The four batches do not contain exactly 20 distinct instances")
    if len({(row["seed"], row["threads"], row["time_limit_seconds"]) for row in rows}) != 1:
        raise ValueError("Inconsistent experiment settings")

    ad_path = MATLAB / "large_instances.mat"
    view_path = MATLAB / "percentage_viewing_time.mat"
    ga_path = MATLAB / "results_allb_allalg.mat"
    instances = loadmat(ad_path)["cellArray_Adsets"].ravel()
    percentage = loadmat(view_path)["percentage"]
    history = loadmat(ga_path)["results_all_b_all_alg"]
    combined_placements = []
    for row in rows:
        instance = int(row["instance"])
        width, height, slots = (int(row[k]) for k in ("width_px", "height_px", "slots"))
        ads = instances[instance - 1]
        x_edges = np.array([*range(0, width, 100), width])
        y_edges = np.array([*range(0, height, 100), height])
        view = percentage[1:len(y_edges), 1:len(x_edges)]
        price_factor = 1 - 0.2 * (view.max() - view) / np.ptp(view)
        records = [
            {key: int(value) if key in INTEGER_FIELDS else float(value)
             for key, value in item.items()}
            for item in read_csv(run_dir / "placements" / row["placement_file"])
        ]
        solution_count = int(row["gurobi_solution_count"])
        if solution_count:
            stats = summarize_placements(records, ads, x_edges, y_edges, price_factor, slots)
            for key, value in stats.items():
                check_close(row[key], value, f"instance {instance} {key}")
            lb = max(0.0, float(row["gurobi_exact_incumbent"]))
            check_close(lb, stats["gurobi_reconstructed_revenue"], f"instance {instance} revenue")
            check_close(row["gurobi_gap_pct"], 100 * max(0, 1 - lb / float(row["upper_bound"])),
                        f"instance {instance} Gurobi gap")
        else:
            if records or row["gurobi_exact_incumbent"]:
                raise ValueError(f"Instance {instance} has placements without an incumbent")
            lb = 0.0
        upper = float(row["upper_bound"])
        exact_upper = float(row["gurobi_exact_bound"]) if row["gurobi_exact_bound"] else float("inf")
        if not isfinite(upper) or lb > upper + 1e-6 * upper:
            raise ValueError(f"Instance {instance} has inconsistent bounds")
        check_close(upper, min(float(row["initial_upper_bound"]), exact_upper),
                    f"instance {instance} selected bound")
        ga = history[(history[:, 0] == (instance - 1) // 4 + 1) & (history[:, 1] == slots)]
        ga = ga[np.argsort(ga[:, 2])]
        for name, result in zip(ALGORITHMS, ga):
            check_close(row[f"ga_{name.lower()}_gap_pct"], 100 * (1 - result[6] / upper),
                        f"instance {instance} GA+{name} gap")
        check_close(row["best_ga_revenue"], ga[:, 6].max(), f"instance {instance} GA best")
        check_close(row["best_feasible_revenue"], max(lb, ga[:, 6].max()),
                    f"instance {instance} strongest lower bound")
        pixels = width * height * slots
        row.update(upper_bound_pp=upper / pixels,
                   gurobi_lb_pp=lb / pixels if solution_count else "",
                   solve_seconds_pp=float(row["solve_seconds"]) / pixels)
        combined_placements.extend({"instance": instance, **record} for record in records)

    with (run_dir / "results.csv").open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    if combined_placements:
        with (run_dir / "all_placements.csv").open("w", newline="", encoding="utf-8") as file:
            writer = csv.DictWriter(file, fieldnames=list(combined_placements[0]))
            writer.writeheader()
            writer.writerows(combined_placements)
    checked_paths = [ad_path, view_path, ga_path, ROOT / "run_bounds.py",
                     ROOT / "large_packing.py", ROOT / "placement_metrics.py", Path(__file__)]
    output_paths = [run_dir / "results.csv", *sorted(run_dir.glob("batch_*.csv")),
                    *sorted((run_dir / "placements").glob("instance_*.csv"))]
    if combined_placements:
        output_paths.append(run_dir / "all_placements.csv")
    cpu = platform.processor()
    if platform.system() == "Windows":
        import winreg

        with winreg.OpenKey(
            winreg.HKEY_LOCAL_MACHINE, r"HARDWARE\DESCRIPTION\System\CentralProcessor\0"
        ) as key:
            cpu = winreg.QueryValueEx(key, "ProcessorNameString")[0].strip()
    manifest = {
        "seed": int(rows[0]["seed"]),
        "threads_per_instance": int(rows[0]["threads"]),
        "time_limit_seconds": float(rows[0]["time_limit_seconds"]),
        "gurobi_version": "13.0.1",
        "cpu": cpu,
        "parallel_batches": len(list(run_dir.glob("batch_*.csv"))),
        "mip_focus": 3,
        "mip_gap": 0,
        "relaxation_time_limit_seconds": min(5, float(rows[0]["time_limit_seconds"]) / 2),
        "pixel_coordinates": "x_px and y_px are zero-based; slot is one-based",
        "verified_instances": len(rows),
        "verified_placements": len(combined_placements),
        "sha256": {str(path.relative_to(ROOT.parent)): hashlib.sha256(path.read_bytes()).hexdigest()
                   for path in checked_paths},
        "result_sha256": {path.relative_to(run_dir).as_posix(): hashlib.sha256(path.read_bytes()).hexdigest()
                          for path in output_paths},
    }
    (run_dir / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"Verified {len(rows)} instances and {len(combined_placements)} saved placements.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("run_directory", type=Path)
    verify(parser.parse_args().run_directory.resolve())
