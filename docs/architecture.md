
# System Architecture

## 1. Introduction

The Automated VLSI Floorplanning and Placement Tool is
a modular Electronic Design Automation (EDA) application
developed entirely using Tcl and Tk.

The system separates graphical visualization, input
processing, placement algorithms, optimization, validation
and reporting into independent software modules.

## 2. Architecture Diagram

```mermaid
flowchart TD
    A[Block Definition File] --> C[Design Parser]
    B[Netlist File] --> C
    C --> D[Floorplanning Engine]
    D --> E[Shelf-Based Placement]
    E --> F[Placement Validation]
    F --> G[HPWL Calculation]
    G --> H[Simulated Annealing]
    H --> I[Optimized Placement]
    I --> J[Analysis Dashboard]
    I --> K[Interactive GUI]
    I --> L[Export Module]
    K --> F
```

## 3. Software Modules

| Module | Responsibility |
|---|---|
| main.tcl | Application initialization and module integration |
| gui.tcl | Graphical interface and application controls |
| parser.tcl | Block and netlist parsing |
| floorplan.tcl | Chip dimensions and area calculation |
| placement.tcl | Shelf-based automatic placement |
| metrics.tcl | HPWL, overlap and boundary calculations |
| connectivity.tcl | Net connectivity visualization |
| optimizer.tcl | Simulated annealing optimization |
| analysis.tcl | Performance dashboard and convergence graphs |
| interaction.tcl | Manual placement and component inspection |
| export.tcl | CSV, SVG and report generation |

## 4. Data Representation

Circuit components are represented using Tcl dictionaries.

Each component contains:

- Component name
- Width
- Height
- X coordinate
- Y coordinate

Example:

```tcl
set blocks [dict create \
    CPU [dict create \
        width 250 height 200 x 10 y 10]]
```

Netlists are represented using dictionaries containing
net names and their connected components.

```tcl
set nets [dict create \
    N1 {CPU ALU} \
    N2 {CPU SRAM1 SRAM2}]
```

## 5. Data Flow

1. Block definitions and netlists are imported.
2. Input data is validated and stored in dictionaries.
3. Chip dimensions and area utilization are calculated.
4. Initial component placement is generated.
5. Placement constraints and HPWL are evaluated.
6. Simulated annealing improves placement quality.
7. Optimized coordinates are displayed on the Tk canvas.
8. Performance metrics and reports are generated.

## 6. Graphical Interface

The application contains:

- Toolbar for design operations.
- Design input panel.
- Interactive chip visualization canvas.
- Design metrics panel.
- Output console.
- Optimization analysis dashboard.
- Component property inspection window.

## 7. Design Constraints

The system enforces two primary geometric constraints:

- Components must remain inside the chip boundary.
- Components must not overlap.

Invalid neighboring placements are rejected during
simulated annealing.

## 8. Architectural Advantages

- Modular and maintainable source code.
- Separation of algorithms and graphical operations.
- Reusable placement validation procedures.
- Support for multiple circuit designs.
- Extensible optimization and reporting functionality.
- No external placement engine required.

## 9. Scope

This application demonstrates fundamental VLSI physical
design concepts using simplified rectangular circuit blocks.

It does not implement detailed routing, transistor-level
layout, timing closure or manufacturing-level design
rule verification.
