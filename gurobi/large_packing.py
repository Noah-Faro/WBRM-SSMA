"""Exact large-banner version of the MAALPS placement formulation."""

from functools import reduce
from math import gcd

import numpy as np
from gurobipy import GRB, Model
from scipy.sparse import csr_matrix, hstack
from placement_metrics import export_incumbent


def grid_points(block_edges, sizes):
    """Keep the possible coordinates of an optimal packing.

    Fix each pair's separating direction and bracket each start between
    consecutive price breakpoints. With the other axis fixed, revenue is
    linear within these intervals. A vertex maximizing it has each start
    anchored, through tight separation equalities, to a breakpoint.
    Breakpoints are block edges or block edges minus an ad size. All these
    shifts, and the shifts from separation, are multiples of the size GCD.
    Apply this in both axes to preserve an optimal packing.
    """
    step = reduce(gcd, sizes)
    residues = np.unique(block_edges % step)
    return np.sort(np.concatenate([np.arange(r, block_edges[-1] + 1, step) for r in residues]))


def shape_columns(ads, x_edges, y_edges, price_factor, area_unit):
    """Map placement columns to priced profiles and four occupancy corners."""
    ad_sizes = ads[:, 2:4].astype(int)
    x_grid = grid_points(x_edges, ad_sizes[:, 0])
    y_grid = grid_points(y_edges, ad_sizes[:, 1])
    row_stride = len(x_grid) - 1
    cells = (len(y_grid) - 1) * row_stride
    profiles = []
    prices = []
    corners = []
    by_shape = {}
    profile_count = 0
    for width, height in np.unique(ad_sizes, axis=0):
        x_starts = x_grid[x_grid + width <= x_grid[-1]]
        y_starts = y_grid[y_grid + height <= y_grid[-1]]

        x_coverage = (np.minimum(x_starts[:, None] + width, x_edges[1:])
                      - np.maximum(x_starts[:, None], x_edges[:-1])).clip(min=0)
        y_coverage = (np.minimum(y_starts[:, None] + height, y_edges[1:])
                      - np.maximum(y_starts[:, None], y_edges[:-1])).clip(min=0)
        values = (y_coverage @ price_factor @ x_coverage.T / area_unit).ravel()
        shape_prices, profile = np.unique(values, return_inverse=True)
        by_shape[width, height] = profile_count + np.arange(len(shape_prices))
        profiles.append(profile_count + profile)
        prices.append(shape_prices)
        profile_count += len(shape_prices)

        x0 = np.arange(len(x_starts))
        y0 = np.arange(len(y_starts))
        x1 = np.searchsorted(x_grid, x_starts + width)
        y1 = np.searchsorted(y_grid, y_starts + height)
        # A corner beyond the last grid cell has no occupancy equation.
        for rr, cc in ((y0, x0), (y0, x1), (y1, x0), (y1, x1)):
            corners.append(np.where(
                (rr[:, None] < len(y_grid) - 1) & (cc < row_stride),
                rr[:, None] * row_stride + cc, -1,
            ).ravel())

    geometry_profiles = np.concatenate(profiles)
    geometry_columns = np.arange(len(geometry_profiles))
    shape_corners = [np.concatenate(corners[k::4]) for k in range(4)]
    corner_rows = np.concatenate(shape_corners)
    valid = corner_rows >= 0
    occupancy = csr_matrix(
        (np.repeat([1.0, -1.0, -1.0, 1.0], len(geometry_columns))[valid],
         (corner_rows[valid], np.tile(geometry_columns, 4)[valid])),
        shape=(cells, len(geometry_columns)),
    )
    geometry_match = csr_matrix(
        (np.ones(len(geometry_columns)), (geometry_profiles, geometry_columns)),
        shape=(profile_count, len(geometry_columns)),
    )
    ad_profiles = [by_shape[tuple(size)] for size in ad_sizes]
    return geometry_match, occupancy, ad_profiles, np.concatenate(prices), row_stride


def exact_bound(env, ads, x_edges, y_edges, price_factor, slots, area_unit,
                relaxation_bound, time_limit, threads, snapshot_path):
    geometry, corners, ad_profiles, prices, row_stride = shape_columns(
        ads, x_edges, y_edges, price_factor, area_unit
    )
    profile_ids = np.concatenate(ad_profiles)
    campaign_ids = np.repeat(np.arange(len(ads)), [len(p) for p in ad_profiles])
    placements = np.arange(len(profile_ids))
    matches = csr_matrix(
        (np.ones(len(placements)), (profile_ids, placements)),
        shape=(geometry.shape[0], len(placements)),
    )
    campaign = csr_matrix(
        (np.ones(len(placements)), (campaign_ids, placements)),
        shape=(len(ads), len(placements)),
    )
    baselines = np.array([prices[p].min() for p in ad_profiles]) * ads[:, 1]
    premium = prices[profile_ids] * ads[campaign_ids, 1] - baselines[campaign_ids]
    premiums = csr_matrix((premium, (campaign_ids, placements)), shape=campaign.shape)
    premiums.eliminate_zeros()
    all_slots_campaign = hstack([campaign] * slots, format="csr")
    all_slots_premiums = hstack([premiums] * slots, format="csr")

    targets = ads[:, 4].astype(int)
    level = np.concatenate([np.arange(1, target + 1) for target in targets])
    level_columns = np.arange(len(level))
    owners = np.repeat(np.arange(len(ads)), targets)
    choose = csr_matrix((np.ones(len(level)), (owners, level_columns)),
                        shape=(len(ads), len(level)))
    frequency = csr_matrix((level, (owners, level_columns)), shape=choose.shape)
    fraction = level / targets[owners]
    # Each active frequency level earns the base price f times. Its premium
    # is the sum of the above-base prices on the f selected positions.
    max_premiums = np.array([np.ptp(prices[p]) for p in ad_profiles]) * ads[:, 1]

    cells, position_count = corners.shape
    cell_ids = np.arange(cells)
    left = cell_ids % row_stride != 0
    above = cell_ids >= row_stride
    diagonal = left & above
    differences = csr_matrix(
        (np.concatenate([np.ones(cells), -np.ones(left.sum()),
                         -np.ones(above.sum()), np.ones(diagonal.sum())]),
         (np.concatenate([cell_ids, cell_ids[left], cell_ids[above], cell_ids[diagonal]]),
          np.concatenate([cell_ids, cell_ids[left] - 1, cell_ids[above] - row_stride,
                          cell_ids[diagonal] - row_stride - 1]))),
        shape=(cells, cells),
    )

    with Model("MAALPS_large_exact", env=env) as model:
        model.Params.TimeLimit = time_limit
        model.Params.Threads = threads
        model.Params.MIPFocus = 3
        model.Params.MIPGap = 0
        model.Params.MIPGapAbs = 0
        # x assigns campaigns to price profiles and z supplies those profiles
        # from a concrete placement. Both are indexed by time slot.
        x = model.addMVar((slots, len(placements)), vtype=GRB.BINARY, name="x")
        z = model.addMVar((slots, position_count), vtype=GRB.BINARY, name="z")
        used = model.addMVar((slots, cells), ub=1, name="used")
        y = model.addMVar(len(level), vtype=GRB.BINARY, name="y")
        level_premium = model.addMVar(len(level), name="level_premium")

        for t in range(slots):
            # The differences recover occupancy from four corners per
            # rectangle. used <= 1 is the original pixel non-overlap.
            model.addConstr(differences @ used[t] == corners @ z[t])
            model.addConstr(matches @ x[t] == geometry @ z[t])
            model.addConstr(campaign @ x[t] <= 1)

        model.addConstr(choose @ y <= 1)
        all_placements = x.reshape(slots * len(placements))
        model.addConstr(all_slots_campaign @ all_placements == frequency @ y)
        model.addConstr(choose @ level_premium == all_slots_premiums @ all_placements)
        model.addConstr(level_premium <= (level * max_premiums[owners]) * y)
        objective = (fraction * level * baselines[owners]) @ y + fraction @ level_premium
        model.setObjective(objective, GRB.MAXIMIZE)
        # The relaxation is independently valid. A small allowance covers
        # floating-point differences between the two representations.
        bound_in_units = relaxation_bound / area_unit
        model.addConstr(objective <= bound_in_units + 1e-8 * abs(bound_in_units))
        model.optimize()
        metrics = export_incumbent(
            model, x, z, ads, x_edges, y_edges, price_factor, slots, area_unit,
            grid_points(x_edges, ads[:, 2].astype(int)),
            grid_points(y_edges, ads[:, 3].astype(int)),
            geometry, profile_ids, campaign_ids, prices, snapshot_path,
        )
        return (
            model.Status, model.Runtime, model.ObjBound * area_unit,
            model.ObjVal * area_unit if model.SolCount else None,
            metrics,
        )
