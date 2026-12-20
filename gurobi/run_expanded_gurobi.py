import argparse
import csv
import json
from concurrent.futures import ProcessPoolExecutor, as_completed
from pathlib import Path

import numpy as np
from scipy.io import loadmat

folder = Path(__file__).resolve().parents[1] / "data" / "small_expanded"

from gurobipy import GRB, Model, quicksum


def solve_instance(instance_id, threads):
    result_file = folder / f"gurobi_{instance_id:02d}.json"
    if result_file.exists():
        result = json.loads(result_file.read_text())
        if result["Status"] == GRB.OPTIMAL:
            return result

    data = loadmat(folder / "inputs.mat")
    banner, W, H, T, ad_set = map(int, data["instanceData"][instance_id - 1, :5])
    ads = data["adSets"][0, ad_set - 1]
    discount = data["discounts"][0, banner - 1].T
    w, h, af = (ads[:, col].astype(int).tolist() for col in (2, 3, 4))
    mpp = ads[:, 1]
    n = len(ads)
    v_f = {}
    occupancy = {(r, s): [] for r in range(W) for s in range(H)}
    levels = {(i, f): [] for i in range(n) for f in range(1, af[i] + 1)}
    for i in range(n):
        for p in range(W - w[i] + 1):
            for q in range(H - h[i] + 1):
                base_price = float(np.sum(mpp[i] * (1 - discount[p:p+w[i], q:q+h[i]])))
                for f in range(1, af[i] + 1):
                    key = (i, f, p, q)
                    v_f[key] = (f / af[i]) * base_price
                    levels[i, f].append(key)
                    for r in range(p, p + w[i]):
                        for s in range(q, q + h[i]):
                            occupancy[r, s].append(key)

    with Model("MAALPS_small_exact") as model:
        model.Params.LogToConsole = 0
        model.Params.LogFile = str(folder / f"gurobi_{instance_id:02d}.log")
        model.Params.Threads = threads
        model.Params.Seed = 0
        model.Params.MIPGap = 0
        model.Params.MIPGapAbs = 1e-8
        x = model.addVars([(t, *key) for t in range(T) for key in v_f], vtype=GRB.BINARY, name="x")
        y = model.addVars(list(levels), vtype=GRB.BINARY, name="y")
        model.setObjective(quicksum(v_f[key] * x[t, *key] for t in range(T) for key in v_f), GRB.MAXIMIZE)

        for t in range(T):
            for covered in occupancy.values():
                model.addConstr(quicksum(x[t, *key] for key in covered) <= 1)
            for i in range(n):
                model.addConstr(quicksum(x[t, *key] for f in range(1, af[i]+1) for key in levels[i, f]) <= 1)
        for (i, f), positions in levels.items():
            model.addConstr(quicksum(x[t, *key] for t in range(T) for key in positions) == f * y[i, f])
        for i in range(n):
            model.addConstr(quicksum(y[i, f] for f in range(1, af[i]+1)) <= 1)

        model.optimize()
        if model.Status != GRB.OPTIMAL:
            raise RuntimeError(f"Instance {instance_id}: Gurobi status {model.Status}")
        schedule = np.zeros((T, W, H), dtype=int)
        actual = np.zeros(n, dtype=int)
        gross = np.zeros(n)
        placements = []
        for (t, i, f, p, q), variable in x.items():
            if variable.X > 0.5:
                region = schedule[t, p:p+w[i], q:q+h[i]]
                assert not region.any()
                region[:] = i + 1
                actual[i] += 1
                gross[i] += np.sum(mpp[i] * (1 - discount[p:p+w[i], q:q+h[i]]))
                placements.append(dict(Slot=t+1, Ad=i+1, Frequency=f, X=p, Y=q, Width=w[i], Height=h[i]))
        assert np.all(actual <= af)
        assert all(actual[p["Ad"]-1] == p["Frequency"] for p in placements)
        assert all(len({p["Ad"] for p in placements if p["Slot"] == t}) == sum(p["Slot"] == t for p in placements) for t in range(1, T+1))
        assert abs(float(np.sum(actual / af * gross)) - model.ObjVal) < 1e-7
        result = dict(InstanceID=instance_id, Algorithm="Gurobi", Status=model.Status,
                      RuntimeSeconds=model.Runtime, Objective=model.ObjVal, UpperBound=model.ObjBound,
                      SolverGap=model.MIPGap, FillRate=float(np.count_nonzero(schedule) / schedule.size),
                      FreqRate=float(actual.sum() / np.sum(np.array(af)[actual > 0])),
                      Threads=threads, Seed=0, Placements=placements)
        result_file.write_text(json.dumps(result, indent=2))
        return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--threads", type=int, default=2)
    parser.add_argument("--instances", type=int, nargs="+", default=list(range(1, 19)))
    args = parser.parse_args()
    with ProcessPoolExecutor(max_workers=args.workers) as executor:
        jobs = [executor.submit(solve_instance, i, args.threads) for i in args.instances]
        for job in as_completed(jobs):
            result = job.result()
            print(f"Instance {result['InstanceID']:02d}: {result['Objective']:.8f} in {result['RuntimeSeconds']:.3f}s", flush=True)
    results = [json.loads((folder / f"gurobi_{i:02d}.json").read_text()) for i in args.instances]
    rows = [{key: value for key, value in result.items() if key != "Placements"} for result in results]
    with (folder / "gurobi_results.csv").open("w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=rows[0].keys())
        writer.writeheader()
        writer.writerows(rows)
