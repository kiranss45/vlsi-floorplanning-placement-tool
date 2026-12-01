
# Automated VLSI Floorplanning and Placement Tool

A Tcl/Tk-based educational Electronic Design Automation (EDA)
tool for automated VLSI floorplanning, component placement,
wirelength optimization, geometric validation and interactive
physical design visualization.


## Project Overview

Physical design is an important stage of VLSI design in which
circuit components are arranged within a predefined chip area.

This project implements a simplified physical design tool
that automatically places rectangular circuit components,
minimizes estimated interconnection wirelength and verifies
geometric placement constraints.

The application is developed entirely using Tcl and Tk,
without requiring Python or an external placement engine.

## Objectives

- Automate chip floorplanning and component placement.
- Minimize Half-Perimeter Wirelength (HPWL).
- Prevent component overlaps and boundary violations.
- Visualize circuit components and net connectivity.
- Support interactive manual placement.
- Analyze optimization convergence and performance.
- Export placement results and validation reports.

## Key Features

### Design Import

- Default sample circuit.
- Custom block definition files.
- Custom netlist files.
- Input validation and error handling.

### Floorplanning

- User-defined chip dimensions.
- Automatic block area calculation.
- Area utilization calculation.
- Chip boundary visualization.

### Automatic Placement

- Height-based component sorting.
- Shelf-based placement algorithm.
- Geometric placement validation.

### Placement Optimization

- Simulated annealing algorithm.
- Random component relocation.
- Component position swapping.
- Temperature-based acceptance probability.
- Best-placement tracking.
- HPWL minimization.

### Interactive Graphical Interface

- Drag-and-drop component movement.
- Real-time HPWL updates.
- Overlap highlighting.
- Boundary-restricted movement.
- Component property inspection.
- Net connectivity visualization.

### Performance Analysis

- Initial and optimized HPWL comparison.
- Optimization improvement percentage.
- Convergence graph.
- Placement validation summary.

### Export Functionality

- Placement coordinates in CSV format.
- Scalable SVG chip layout.
- Optimization convergence data.
- Design performance report.
- Placement validation report.

## Technologies Used

| Technology | Purpose |
|---|---|
| Tcl | Backend logic and algorithms |
| Tk | Graphical user interface |
| Git | Version control |
| GitHub | Project hosting |
| VS Code | Development environment |
| CSV | Placement and benchmark data |
| SVG | Scalable layout visualization |

## System Architecture

```mermaid
flowchart TD
    A[Block Definitions] --> C[Design Parser]
    B[Netlist File] --> C
    C --> D[Floorplanning Engine]
    D --> E[Shelf-Based Placement]
    E --> F[Placement Validation]
    F --> G[HPWL Calculation]
    G --> H[Simulated Annealing]
    H --> I[Optimized Placement]
    I --> J[Analysis Dashboard]
    I --> K[Interactive Layout]
    I --> L[Export Module]
    K --> F
```

## Algorithms

### 1. Shelf-Based Placement

Components are sorted according to their height and
placed sequentially in horizontal rows.

When a component cannot fit within the current row,
a new row is created.

This algorithm provides an initial placement for
subsequent optimization.

### 2. Half-Perimeter Wirelength

HPWL estimates the interconnection wirelength using
the bounding box of connected component centers.

HPWL = (Xmax - Xmin) + (Ymax - Ymin)

Total HPWL is calculated by summing the HPWL of
all nets in the circuit.

### 3. Simulated Annealing

Simulated annealing is a probabilistic optimization
algorithm inspired by the physical annealing process.

The algorithm generates neighboring placements,
evaluates their HPWL and accepts improvements.

Higher-cost solutions may also be accepted according
to the probability:

P = exp(-DeltaCost / Temperature)

The temperature is gradually reduced until the
termination condition is reached.

The best valid placement found during optimization
is retained.

### 4. Placement Validation

The placement engine verifies:

- Component overlap.
- Chip boundary violations.
- Valid rectangular component positions.

Invalid neighboring placements are rejected during
optimization.

## Project Structure

```text
vlsi-floorplanning-placement-tool/
|
|-- main.tcl
|-- README.md
|
|-- src/
|   |-- gui.tcl
|   |-- parser.tcl
|   |-- floorplan.tcl
|   |-- placement.tcl
|   |-- metrics.tcl
|   |-- connectivity.tcl
|   |-- optimizer.tcl
|   |-- analysis.tcl
|   |-- interaction.tcl
|   |-- export.tcl
|
|-- inputs/
|   |-- blocks.txt
|   |-- nets.txt
|   |-- blocks_demo.txt
|   |-- nets_demo.txt
|
|-- tests/
|   |-- test_core.tcl
|   |-- benchmark.tcl
|
|-- outputs/
|-- screenshots/
|-- docs/
```

## Installation and Execution

### Requirements

- Tcl 8.6 or later
- Tk
- Git (optional)
- Windows operating system

### Clone the Repository

```bash
git clone YOUR_REPOSITORY_URL
cd vlsi-floorplanning-placement-tool
```

### Run the Application

```bash
wish main.tcl
```

## Application Workflow

1. Import the default or a custom circuit design.
2. Enter the chip width and height.
3. Generate the floorplan.
4. Perform automatic placement.
5. Run simulated annealing optimization.
6. Inspect the optimization analysis.
7. Manually adjust components if required.
8. Export the final placement and reports.

## Input File Format

### Block Definition File

```text
# Name Width Height
CPU 250 200
ALU 150 120
SRAM1 200 180
```

All dimensions are expressed in micrometres.

### Netlist File

```text
# NetName ConnectedBlocks
N1 CPU ALU
N2 CPU SRAM1
```

Each net must connect at least two distinct components.

## Benchmark Designs

| Parameter | Default Design | SoC Design |
|---|---:|---:|
| Components | 10 | 15 |
| Nets | 12 | 20 |
| Chip Width | 1000 um | 1000 um |
| Chip Height | 800 um | 800 um |
| Block Area | 217600 um2 | 248300 um2 |
| Area Utilization | 27.20% | 31.04% |

## Performance Evaluation

The benchmark suite evaluates five optimization runs
for each circuit design using reproducible random seeds.

Evaluation metrics include:

- Initial HPWL.
- Optimized HPWL.
- Percentage improvement.
- Optimization execution time.
- Overlapping component pairs.
- Boundary violations.

Measured benchmark results can be found in the
outputs directory after running the benchmark suite.

## Automated Testing

The test suite covers:

- Block and netlist parsing.
- Dimension validation.
- Component overlap detection.
- HPWL calculation.
- Boundary validation.
- Placement validity.
- Custom circuit design parsing.

Run the core tests from PowerShell:

```powershell
'source src/optimizer.tcl; source tests/test_core.tcl' | tclsh
```

Run the benchmark suite:

```bash
wish tests/benchmark.tcl
```

## Exported Files

| File | Description |
|---|---|
| placement.csv | Component dimensions and coordinates |
| layout.svg | Scalable chip layout visualization |
| convergence.csv | Optimization history |
| design_report.txt | Design performance metrics |
| validation_report.txt | Geometric validation results |

## Limitations

- Simplified rectangular circuit block model.
- Center-based wirelength estimation.
- No transistor-level physical design.
- No detailed routing or timing analysis.
- No power analysis or manufacturing-level DRC.
- No native LEF, DEF or GDSII support.
- Evaluated using small synthetic benchmark circuits.

## Future Enhancements

- Component rotation.
- Industry-standard LEF and DEF support.
- Routing congestion estimation.
- Timing-driven placement.
- Multi-objective optimization.
- Larger benchmark circuit support.
- Integration with existing EDA workflows.

## Academic Context

Developed as an academic project for the Tcl-Tk Shell
Scripting course, combining scripting, graphical interface
development, VLSI physical design concepts and
optimization algorithms.

## Author

Developed as an academic VLSI and EDA software project.
