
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

# Load graphical interface
source [file join $projectDir src gui.tcl]

# ==========================================
# Connect toolbar buttons
# ==========================================

.toolbar.import_design configure \
    -command importWithAnalysisReset

.toolbar.floorplan configure \
    -command floorplanWithAnalysisReset

.toolbar.auto_place configure \
    -command placeWithAnalysisReset

.toolbar.optimize configure \
    -command optimizeWithAnalysis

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
# Update existing menu commands
# ==========================================

.menubar.file entryconfigure \
    "Import Design" \
    -command importWithAnalysisReset

.menubar.design entryconfigure \
    "Generate Floorplan" \
    -command floorplanWithAnalysisReset

.menubar.design entryconfigure \
    "Automatic Placement" \
    -command placeWithAnalysisReset

# ==========================================
# Optimization menu
# ==========================================

menu .menubar.optimization -tearoff 0

.menubar insert 3 cascade \
    -label "Optimization" \
    -menu .menubar.optimization

.menubar.optimization add command \
    -label "Simulated Annealing" \
    -command optimizeWithAnalysis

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
}

logMessage "Optimization analysis module loaded."
