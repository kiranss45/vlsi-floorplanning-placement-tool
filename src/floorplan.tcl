
# ==========================================
# VLSI Floorplanner - Floorplanning Engine
# ==========================================

set floorplanReady 0
set dieWidth 0
set dieHeight 0

# Calculate total area of circuit blocks
proc calculateBlockArea {} {
    global blocks

    set totalArea 0.0

    dict for {name data} $blocks {
        set w [dict get $data width]
        set h [dict get $data height]

        set totalArea [expr {$totalArea + $w * $h}]
    }

    return $totalArea
}

# Draw chip boundary with correct aspect ratio
proc drawFloorplan {} {
    global dieWidth dieHeight floorplanReady

    if {!$floorplanReady} {
        return
    }

    set c .workspace.canvas

    $c delete layout

    set cw [winfo width $c]
    set ch [winfo height $c]

    set margin 40

    if {$cw <= 2*$margin || $ch <= 2*$margin} {
        return
    }

    # Convert physical dimensions to screen pixels
    set sx [expr {double($cw - 2*$margin) / $dieWidth}]
    set sy [expr {double($ch - 2*$margin) / $dieHeight}]

    set scale [expr {min($sx, $sy)}]

    set w [expr {$dieWidth * $scale}]
    set h [expr {$dieHeight * $scale}]

    # Center the chip inside the canvas
    set x [expr {($cw - $w) / 2.0}]
    set y [expr {($ch - $h) / 2.0}]

    $c create rectangle \
        $x $y \
        [expr {$x + $w}] \
        [expr {$y + $h}] \
        -outline "#60a5fa" \
        -width 2 \
        -dash {6 3} \
        -tags layout

    $c create text \
        [expr {$cw / 2.0}] \
        [expr {$y - 15}] \
        -text "Chip: $dieWidth x $dieHeight um" \
        -fill white \
        -font {Arial 10 bold} \
        -tags layout
}

# Generate the initial floorplan
proc generateFloorplan {} {
    global blocks chipWidth chipHeight
    global dieWidth dieHeight floorplanReady
    global utilization status placed wirelength overlaps

    if {[dict size $blocks] == 0} {
        logMessage "ERROR: Import a design first."
        return
    }

    if {![string is double -strict $chipWidth] ||
        ![string is double -strict $chipHeight] ||
        $chipWidth <= 0 || $chipHeight <= 0} {

        logMessage "ERROR: Invalid chip dimensions."
        return
    }

    set blockArea [calculateBlockArea]
    set chipArea [expr {double($chipWidth) * $chipHeight}]

    if {$blockArea > $chipArea} {
        logMessage "ERROR: Insufficient chip area."
        return
    }

    dict for {name data} $blocks {
        if {[dict get $data width] > $chipWidth ||
            [dict get $data height] > $chipHeight} {
            logMessage "ERROR: Block $name cannot fit inside chip."
            return
        }
    }

    set dieWidth $chipWidth
    set dieHeight $chipHeight

    set percent [expr {100.0 * $blockArea / $chipArea}]
    set utilization [format "%.2f%%" $percent]

    set floorplanReady 1
    set placed 0
    set wirelength "N/A"
    set overlaps "N/A"

    drawFloorplan

    set status "Floorplan initialized"

    logMessage "Floorplan initialized successfully."
    logMessage "Chip area: $chipArea um^2"
    logMessage "Total block area: $blockArea um^2"
    logMessage "Required utilization: $utilization"
}
