
# ==========================================
# Automated VLSI Floorplanning and Placement Tool
# Main Application
# ==========================================

package require Tk

# Find project directory
set projectDir [file dirname \
    [file normalize [info script]]]

# ==========================================
# Load backend modules
# ==========================================

source [file join $projectDir src parser.tcl]
source [file join $projectDir src floorplan.tcl]
source [file join $projectDir src placement.tcl]
source [file join $projectDir src metrics.tcl]
source [file join $projectDir src connectivity.tcl]
source [file join $projectDir src optimizer.tcl]
source [file join $projectDir src analysis.tcl]
source [file join $projectDir src interaction.tcl]
source [file join $projectDir src export.tcl]

# Load graphical interface
source [file join $projectDir src gui.tcl]

# ==========================================
# Connect toolbar buttons
# ==========================================

.toolbar.import_design configure \
    -command importDesign

.toolbar.floorplan configure \
    -command interactiveFloorplan

.toolbar.auto_place configure \
    -command interactiveAutoPlace

.toolbar.optimize configure \
    -command interactiveOptimize

.toolbar.export configure \
    -command exportDesign

# ==========================================
# Analysis toolbar button
# ==========================================

button .toolbar.analysis \
    -text "Analysis" \
    -bg "#334155" \
    -fg "#e2e8f0" \
    -activebackground "#475569" \
    -activeforeground white \
    -font {Arial 10 bold} \
    -relief flat \
    -padx 15 \
    -pady 8 \
    -command showAnalysisDashboard

pack .toolbar.analysis \
    -side left \
    -before .toolbar.export \
    -padx 5 \
    -pady 8

# ==========================================
# File menu
# ==========================================

.menubar.file entryconfigure \
    "Import Design" \
    -command importDesign

.menubar.file insert 1 command \
    -label "Load Default Design" \
    -command importDefaultDesign

.menubar.file insert 2 command \
    -label "Import Custom Design" \
    -command importCustomDesign

.menubar.file insert 3 separator

.menubar.file insert 4 command \
    -label "Export Design" \
    -command exportDesign

# ==========================================
# Design menu
# ==========================================

.menubar.design entryconfigure \
    "Generate Floorplan" \
    -command interactiveFloorplan

.menubar.design entryconfigure \
    "Automatic Placement" \
    -command interactiveAutoPlace

.menubar.design add separator

.menubar.design add command \
    -label "Component Properties" \
    -command inspectListBlock

# ==========================================
# Optimization menu
# ==========================================

menu .menubar.optimization -tearoff 0

.menubar insert 3 cascade \
    -label "Optimization" \
    -menu .menubar.optimization

.menubar.optimization add command \
    -label "Simulated Annealing" \
    -command interactiveOptimize

.menubar.optimization add separator

.menubar.optimization add command \
    -label "Analysis Dashboard" \
    -command showAnalysisDashboard

# ==========================================
# Redraw layout when window resizes
# ==========================================

bind .workspace.canvas <Configure> {

    drawGrid
    drawFloorplan
    drawPlacement
    drawNets

    if {$placed} {

        highlightSelectedBlock
        highlightOverlappingBlocks
    }
}

# ==========================================
# Enable interactive placement
# ==========================================

setupInteraction

logMessage "Optimization analysis module loaded."
logMessage "Custom design import enabled."
logMessage "Design export module loaded."
logMessage "All placement modules initialized."
