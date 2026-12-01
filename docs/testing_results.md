
# Testing and Benchmark Results

## 1. Testing Objective

The objective of testing is to evaluate the correctness,
geometric validity and optimization performance of the
Automated VLSI Floorplanning and Placement Tool.

The benchmark suite evaluates the simulated annealing
algorithm using two synthetic circuit designs.

## 2. Benchmark Configuration

| Parameter | Default Design | SoC Design |
|---|---:|---:|
| Components | 10 | 15 |
| Nets | 12 | 20 |
| Chip width (um) | 1000 | 1000 |
| Chip height (um) | 800 | 800 |
| Area utilization | 27.20% | 31.04% |
| Benchmark runs | 5 | 5 |
| Iterations per run | 12200 | 12200 |

Random seeds from 1001 to 1005 were used for
reproducible benchmark evaluation.

## 3. Default Design Results

| Run | Seed | Initial HPWL | Optimized HPWL | Improvement | Time (ms) |
|---:|---:|---:|---:|---:|---:|
| 1 | 1001 | 4550.00 | 2305.02 | 49.34% | 1192 |
| 2 | 1002 | 4550.00 | 2518.07 | 44.66% | 1095 |
| 3 | 1003 | 4550.00 | 2343.25 | 48.50% | 1173 |
| 4 | 1004 | 4550.00 | 2517.75 | 44.66% | 1148 |
| 5 | 1005 | 4550.00 | 2458.39 | 45.97% | 1116 |

Average optimized HPWL: 2428.50 um

Average improvement: 46.63%

Best improvement: 49.34%

Average execution time: 1144.80 ms

## 4. SoC Design Results

| Run | Seed | Initial HPWL | Optimized HPWL | Improvement | Time (ms) |
|---:|---:|---:|---:|---:|---:|
| 1 | 1001 | 9050.00 | 4768.72 | 47.31% | 1810 |
| 2 | 1002 | 9050.00 | 5044.87 | 44.26% | 1758 |
| 3 | 1003 | 9050.00 | 4859.93 | 46.30% | 1707 |
| 4 | 1004 | 9050.00 | 4923.04 | 45.60% | 1712 |
| 5 | 1005 | 9050.00 | 4878.05 | 46.10% | 1718 |

Average optimized HPWL: 4894.92 um

Average improvement: 45.91%

Best improvement: 47.31%

Average execution time: 1741.00 ms

## 5. Comparative Performance

| Metric | Default Design | SoC Design |
|---|---:|---:|
| Initial HPWL (um) | 4550.00 | 9050.00 |
| Average optimized HPWL (um) | 2428.50 | 4894.92 |
| Best optimized HPWL (um) | 2305.02 | 4768.72 |
| Average improvement | 46.63% | 45.91% |
| Best improvement | 49.34% | 47.31% |
| Average runtime (ms) | 1144.80 | 1741.00 |
| Valid runs | 5/5 | 5/5 |


## 6. Placement Validation

| Validation metric | Default Design | SoC Design |
|---|---:|---:|
| Overlapping pairs in final placements | 0 | 0 |
| Boundary violations in final placements | 0 | 0 |
| Successful benchmark runs | 5 | 5 |
| Failed benchmark runs | 0 | 0 |
| Validation success rate | 100% | 100% |

All ten benchmark runs produced geometrically valid
placements and reduced the initial HPWL.

## 7. Overall Performance

- Total benchmark runs: 10
- Successful benchmark runs: 10
- Mean HPWL improvement across runs: 46.27%
- Maximum HPWL improvement: 49.34%
- Geometric validation success rate: 100%

![Benchmark Summary](../screenshots/07_benchmark_results.png)

## 8. Automated Core Testing

The automated core test suite covers:

- Block parser validation
- Netlist parser validation
- Dimension validation
- Overlap detection
- HPWL calculation
- Boundary validation
- Complete placement validation
- Custom design parsing

The core test suite contains 25 test cases.

Run the core tests to obtain the current pass/fail
summary.

## 9. Observations

The simulated annealing algorithm consistently reduced
HPWL across all benchmark runs.

The SoC design required more optimization time than
the default design because it contains more components
and net connections.

Different random seeds produced different optimized
placements, demonstrating the stochastic nature of
simulated annealing.

The optimizer maintained geometric placement validity
for every measured benchmark run.

## 10. Experimental Limitations

- Only two synthetic circuit designs were evaluated.
- Five optimization runs were performed per design.
- Execution time depends on the host computer.
- Execution time includes optimizer-related GUI updates.
- HPWL is an estimated wirelength metric.
- Timing, routing congestion and power were not evaluated.
- Geometric validity does not imply manufacturing-level
  physical design validity.

## 11. Conclusion

The developed Tcl/Tk-based placement tool achieved
an average HPWL reduction of 46.27% across ten
benchmark runs.

The best observed improvement was 49.34%.

All ten runs completed with zero component overlaps
and zero boundary violations.

These results demonstrate the effectiveness of simulated
annealing for the evaluated simplified VLSI placement
problems.
