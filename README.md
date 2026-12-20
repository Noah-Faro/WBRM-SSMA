# Web Banner Revenue Maximization for Scheduling Space-sharing of Multiple Advertisements

This repository contains the instance data, implementations, and computational results for the multiple advertisement allocation problem with a location-based pixel-price model and time slot component (MAALPS). The aim is to maximize revenue by scheduling and allocating advertisements on a Web banner over different time slots.

## Repository structure

| Folder | Contents |
| --- | --- |
| `data/` | Advertisement sets, viewing-time percentages, and computational results for the small and large instances. |
| `matlab/` | Implementations of the genetic algorithm and the six allocation heuristics (LJA, OA, GSA, RGRASP, PLJA, and BRA), together with the scripts used for the computational experiments. |
| `gurobi/` | Python implementations of the exact mathematical formulation for the small instances and the time-limited Gurobi approach for the large instances. |

## Data

The original computational experiments comprise four small instances and 20 large instances. The additional small-instance analysis comprises 18 combinations of banner size, number of time slots, and advertisement set. The advertisement characteristics are the identifier, maximum price per pixel, width, height, and requested frequency. The viewing-time percentages used to determine the location-based discount are contained in `percentage_viewing_time.mat`.

- `large_instances.mat` contains the 20 advertisement sets used for the large instances.
- `second_benchmark_results.mat` and `results_allb_allalg.mat` contain the original results of the six hybrid algorithms for the small and large instances, respectively.
- `small_expanded/` contains the data and results of the expanded small-instance analysis. Five combinations have a total requested advertisement area below the available banner area over all time slots and are identified in `instances.csv`.
- `ga_sensitivity/` contains the results of the eight GA parameter combinations evaluated on the four original small instances.
- `gurobi_large/` contains the Gurobi lower and upper bounds, computation times, and feasible incumbent placements for the 20 large instances. The manifest records the settings and file hashes of the original experiment.

## Computational experiments

The MATLAB implementations are divided into `small/`, `large/`, and `common/`. The common folder contains the six allocation heuristics and their supporting functions. The `benchmark_experiment.m` and `Batch2.m` scripts perform the original small- and large-instance experiments, respectively. The `run_expanded_small.m` function evaluates the 18 small-instance combinations, and `run_ga_sensitivity.m` performs the sensitivity analysis. The large-instance generation procedure is given in `generate_adsets.m`.

The Python file `run_expanded_gurobi.py` solves the small instances to optimality. For the large instances, `run_bounds.py` uses a compact relaxation and an exact placement formulation to obtain bounds within a time limit of 60 seconds per instance. The results are evaluated using the objective value, computation time, optimality gap or its upper bound, average fill rate, and frequency rate.

To execute the code, MATLAB and Python (3.11 or later) with the `gurobipy`, NumPy, and SciPy packages are required, together with a Gurobi licence. Run the MATLAB experiment scripts from their respective folders with the `common/` and `data/` folders on the MATLAB path. The script `Batch2.m` loads the archived advertisement sets from `large_instances.mat`. The saved results correspond to the instances used in the paper. Repeated stochastic runs may yield different solutions and computation times.
