
# User Guide

## 1. System Requirements

- Windows operating system
- Tcl 8.6 or later
- Tk graphical toolkit
- Git (optional)
- Visual Studio Code (optional)

No Python installation or external EDA software
is required.

## 2. Launching the Application

Open a terminal inside the project directory.

Execute:

```bash
wish main.tcl
```

The main graphical interface will appear.

![Main Interface](../screenshots/01_main_interface.png)

## 3. Importing a Circuit Design

Click Import Design.

Choose one of the following options:

- Load Default Sample Design
- Browse Custom Design Files

For custom designs, select the block definition
file followed by the corresponding netlist file.

## 4. Generating the Floorplan

Enter the required chip width and height.

Recommended dimensions for the included sample designs:

- Width: 1000 um
- Height: 800 um

Click Floorplan.

The application calculates the chip area and required
area utilization.

![Floorplan](../screenshots/02_floorplan.png)

## 5. Automatic Placement

Click Auto Place.

The application arranges the components using the
shelf-based placement algorithm.

The design metrics panel displays:

- Number of components
- Area utilization
- Total HPWL
- Overlapping component pairs

![Initial Placement](../screenshots/03_initial_placement.png)

## 6. Placement Optimization

Click Optimize.

The simulated annealing algorithm generates and
evaluates neighboring placements.

The best valid placement found is displayed after
optimization.

![Optimized Placement](../screenshots/04_optimized_placement.png)

## 7. Optimization Analysis

Click Analysis to view:

- Initial HPWL
- Optimized HPWL
- Percentage improvement
- Optimization iterations
- Convergence graph
- Placement validation summary

![Analysis Dashboard](../screenshots/05_analysis_dashboard.png)

## 8. Manual Placement

Components can be moved using the mouse.

1. Click and hold a component.
2. Drag it to the desired location.
3. Release the mouse button.

The HPWL and overlap metrics are updated during movement.

Invalid overlapping placements are rejected when
the component is released.

Press Escape to cancel an active movement.

## 9. Component Inspection

Right-click a component or double-click its name
in the component list.

The property window displays:

- Component dimensions
- Component area
- Placement coordinates
- Center coordinates
- Connected nets
- Connected components

![Component Properties](../screenshots/06_component_properties.png)

## 10. Net Visualization

Use the Show Nets option to enable or disable
logical connectivity lines.

These lines represent net connectivity and are
not actual routed interconnections.

## 11. Exporting the Design

Click Export and select an output directory.

The application creates a timestamped folder containing:

| File | Description |
|---|---|
| placement.csv | Placement coordinates |
| layout.svg | Scalable chip layout |
| convergence.csv | Optimization history |
| design_report.txt | Design performance report |
| validation_report.txt | Geometric validation report |

## 12. Running Benchmarks

Execute:

```bash
wish tests/benchmark.tcl
```

The benchmark suite performs five optimization runs
for each of the two included circuit designs.

The results are saved as a CSV file inside outputs/.

![Benchmark Results](../screenshots/07_benchmark_results.png)

## 13. Troubleshooting

| Problem | Solution |
|---|---|
| wish command not recognized | Verify Tcl/Tk installation and PATH |
| Invalid block file | Verify block names and positive dimensions |
| Invalid netlist | Verify connected component names |
| Floorplan generation fails | Increase chip dimensions |
| Automatic placement fails | Increase available chip area |
| Optimization unavailable | Generate a valid initial placement |
| Analysis unavailable | Perform optimization first |
| Export unavailable | Complete a valid placement |
| Benchmark CSV missing | Run the benchmark script and wait for completion |

## 14. Recommended Workflow

Import Design -> Floorplan -> Auto Place -> Optimize
-> Analysis -> Export
