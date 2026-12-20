"""Export and check concrete placements from an exact MAALPS incumbent."""

import csv
from math import isclose

import numpy as np


PLACEMENT_FIELDS = (
    "slot", "ad_id", "x_px", "y_px", "width_px", "height_px",
    "max_pixel_price", "requested_frequency", "actual_frequency",
    "location_adjusted_revenue", "frequency_adjusted_revenue",
)


def geometry_positions(ads, x_grid, y_grid):
    """Recreate the placement-column order of shape_columns."""
    positions = []
    for width, height in np.unique(ads[:, 2:4].astype(int), axis=0):
        x_starts = x_grid[x_grid + width <= x_grid[-1]]
        y_starts = y_grid[y_grid + height <= y_grid[-1]]
        x = np.tile(x_starts, len(y_starts))
        y = np.repeat(y_starts, len(x_starts))
        positions.append(np.column_stack((
            x, y, np.full(len(x), width), np.full(len(x), height),
        )))
    return np.concatenate(positions)


def summarize_placements(records, ads, x_edges, y_edges, price_factor, slots):
    """Verify feasibility and revenue independently on the original pixel grid."""
    width, height = int(x_edges[-1]), int(y_edges[-1])
    targets = ads[:, 4].astype(int)
    ad_indices = {int(ad_id): i for i, ad_id in enumerate(ads[:, 0])}
    counts = np.zeros(len(ads), dtype=int)
    pixel_factor = np.repeat(
        np.repeat(price_factor, np.diff(y_edges), axis=0), np.diff(x_edges), axis=1
    )
    occupied_pixels = 0
    revenues = np.zeros(len(ads))
    for t in range(1, slots + 1):
        occupied = np.zeros((height, width), dtype=bool)
        seen = set()
        for row in records:
            if row["slot"] != t:
                continue
            i = ad_indices[row["ad_id"]]
            x, y = row["x_px"], row["y_px"]
            w, h = row["width_px"], row["height_px"]
            if i in seen or (w, h) != tuple(ads[i, 2:4]):
                raise ValueError(f"Invalid campaign assignment in slot {t}")
            if not (0 <= x and x + w <= width and 0 <= y and y + h <= height):
                raise ValueError(f"Out-of-banner placement in slot {t}")
            region = occupied[y:y + h, x:x + w]
            if region.any():
                raise ValueError(f"Overlapping ads in slot {t}")
            region[:] = True
            seen.add(i)
            counts[i] += 1
            price = float(ads[i, 1] * pixel_factor[y:y + h, x:x + w].sum())
            if not isclose(price, row["location_adjusted_revenue"], rel_tol=1e-10):
                raise ValueError(f"Placement revenue mismatch in slot {t}")
            revenues[i] += price
        occupied_pixels += int(occupied.sum())
    if any(not 1 <= row["slot"] <= slots for row in records) or np.any(counts > targets):
        raise ValueError("Invalid slot or campaign frequency")
    for row in records:
        i = ad_indices[row["ad_id"]]
        if (row["actual_frequency"] != counts[i]
                or row["requested_frequency"] != targets[i]
                or row["max_pixel_price"] != ads[i, 1]):
            raise ValueError("Inconsistent campaign attributes")
        earned = row["location_adjusted_revenue"] * counts[i] / targets[i]
        if not isclose(earned, row["frequency_adjusted_revenue"], rel_tol=1e-10):
            raise ValueError("Incorrect partial-frequency revenue")

    served = counts > 0
    campaigns = int(served.sum())
    fulfilled = int((counts[served] == targets[served]).sum())
    displays = int(counts.sum())
    requested = int(targets[served].sum())
    return {
        "gurobi_reconstructed_revenue": float(revenues @ (counts / targets)),
        "gurobi_fillrate": occupied_pixels / (width * height * slots),
        "gurobi_frequency_rate": displays / requested if requested else 0.0,
        "gurobi_full_frequency_rate": fulfilled / campaigns if campaigns else 0.0,
        "gurobi_occupied_pixels": occupied_pixels,
        "gurobi_display_count": displays,
        "gurobi_requested_displays_served_campaigns": requested,
        "gurobi_campaign_count": campaigns,
        "gurobi_fully_met_campaigns": fulfilled,
    }


def export_incumbent(model, x, z, ads, x_edges, y_edges, price_factor, slots,
                     area_unit, x_grid, y_grid, geometry, profile_ids, campaign_ids,
                     prices, snapshot_path):
    """Pair each selected profile with its corresponding geometric placement."""
    records = []
    if model.SolCount:
        assigned = x.X > 0.5
        packed = z.X > 0.5
        geometry_profile = geometry.tocsc().indices
        locations = geometry_positions(ads, x_grid, y_grid)
        if len(locations) != len(geometry_profile):
            raise ValueError("Geometry column order mismatch")
        counts = np.bincount(campaign_ids, weights=assigned.sum(axis=0),
                             minlength=len(ads)).astype(int)
        for t in range(slots):
            x_ids = np.flatnonzero(assigned[t])
            z_ids = np.flatnonzero(packed[t])
            x_ids = x_ids[np.argsort(profile_ids[x_ids], kind="stable")]
            z_ids = z_ids[np.argsort(geometry_profile[z_ids], kind="stable")]
            if not np.array_equal(profile_ids[x_ids], geometry_profile[z_ids]):
                raise ValueError(f"Campaign and geometry profiles disagree in slot {t + 1}")
            for x_id, z_id in zip(x_ids, z_ids):
                i = campaign_ids[x_id]
                ad_id, mpp, _, _, requested = ads[i, :5]
                px, py, w, h = locations[z_id]
                price = float(prices[profile_ids[x_id]] * mpp * area_unit)
                records.append({
                    "slot": t + 1, "ad_id": int(ad_id),
                    "x_px": int(px), "y_px": int(py),
                    "width_px": int(w), "height_px": int(h),
                    "max_pixel_price": float(mpp),
                    "requested_frequency": int(requested),
                    "actual_frequency": int(counts[i]),
                    "location_adjusted_revenue": price,
                    "frequency_adjusted_revenue": price * counts[i] / requested,
                })

    stats = summarize_placements(records, ads, x_edges, y_edges, price_factor, slots)
    if model.SolCount and not isclose(
        stats["gurobi_reconstructed_revenue"], model.ObjVal * area_unit,
        abs_tol=1e-4, rel_tol=1e-9,
    ):
        raise ValueError("Reconstructed incumbent revenue differs from Gurobi objective")
    snapshot_path.parent.mkdir(parents=True, exist_ok=True)
    with snapshot_path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=PLACEMENT_FIELDS)
        writer.writeheader()
        writer.writerows(records)
    if not model.SolCount:
        # A header-only file is also used for a genuine empty incumbent.
        stats = {key: None for key in stats}
    return {
        "gurobi_solution_count": int(model.SolCount),
        "placement_file": snapshot_path.name,
        **stats,
    }
