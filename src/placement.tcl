
# ==========================================
# VLSI Floorplanner - Placement Engine
# Shelf-Based Placement Algorithm
# ==========================================

# Sort blocks by decreasing height
proc compareBlockHeight {a b} {

    global blocks

    set ha [dict get $blocks $a height]
    set hb [dict get $blocks $b height]

    if {$ha > $hb} {
        return -1
    }

    if {$ha < $hb} {
        return 1
    }

    return 0
}

# ==========================================
# Automatic placement algorithm
# ==========================================

proc autoPlace {} {

    global blocks placed floorplanReady
    global dieWidth dieHeight status

    if {!$floorplanReady} {
        logMessage "ERROR: Generate floorplan first."
        return
    }

    # Spacing between components
    set gap 10

    # Initial placement coordinates
    set x $gap
    set y $gap
    set rowHeight 0

    # Temporary placement database
    set newBlocks $blocks

    # Sort components by decreasing height
    set sortedBlocks [lsort \
        -command compareBlockHeight \
        [dict keys $blocks]]

    foreach name $sortedBlocks {

        set w [dict get $blocks $name width]
        set h [dict get $blocks $name height]

        # Check horizontal boundary
        if {$w + 2*$gap > $dieWidth} {
            logMessage "ERROR: $name is too wide."
            return
        }

        # Start new row when required
        if {$x + $w + $gap > $dieWidth} {

            set x $gap
            set y [expr {$y + $rowHeight + $gap}]
            set rowHeight 0
        }

        # Check vertical boundary
        if {$y + $h + $gap > $dieHeight} {

            logMessage "ERROR: Placement failed."
            logMessage "Increase chip dimensions."
            return
        }

        # Store physical coordinates
        dict set newBlocks $name x $x
        dict set newBlocks $name y $y

        # Move to next position
        set x [expr {$x + $w + $gap}]

        # Update row height
        set rowHeight [expr {max($rowHeight, $h)}]
    }

    # Save successful placement
    set blocks $newBlocks
    set placed 1

    drawFloorplan
    drawPlacement
    drawNets

    set status "Automatic placement completed"

    logMessage "Shelf-based placement completed."
    logMessage "Placed [dict size $blocks] components."

    updatePlacementMetrics
}

# ==========================================
# Draw placed components
# ==========================================

proc drawPlacement {} {

    global blocks placed floorplanReady
    global dieWidth dieHeight

    set c .workspace.canvas

    $c delete components

    if {!$placed || !$floorplanReady} {
        return
    }

    set cw [winfo width $c]
    set ch [winfo height $c]

    set margin 40

    if {$cw <= 2*$margin || $ch <= 2*$margin} {
        return
    }

    # Physical-to-screen scaling
    set sx [expr {
        double($cw - 2*$margin) / $dieWidth
    }]

    set sy [expr {
        double($ch - 2*$margin) / $dieHeight
    }]

    set scale [expr {min($sx, $sy)}]

    # Chip origin
    set ox [expr {
        ($cw - $dieWidth*$scale)/2.0
    }]

    set oy [expr {
        ($ch - $dieHeight*$scale)/2.0
    }]

    # Component colors
    set colors {
        "#2563eb"
        "#16836a"
        "#0e7490"
        "#7956a6"
        "#b7791f"
        "#be5672"
        "#64748b"
        "#4f46e5"
        "#258779"
        "#a15d36"
    }

    set index 0

    dict for {name data} $blocks {

        set x [dict get $data x]
        set y [dict get $data y]
        set w [dict get $data width]
        set h [dict get $data height]

        # Convert physical coordinates to pixels
        set x1 [expr {$ox + $x*$scale}]
        set y1 [expr {$oy + $y*$scale}]
        set x2 [expr {$x1 + $w*$scale}]
        set y2 [expr {$y1 + $h*$scale}]

        set color [lindex $colors \
            [expr {$index % [llength $colors]}]]

        # Draw component rectangle
        $c create rectangle \
            $x1 $y1 $x2 $y2 \
            -fill $color \
            -outline "#cbd5e1" \
            -width 1 \
            -tags [list layout components "block_$name"]

        # Calculate rectangle center
        set cx [expr {($x1 + $x2)/2.0}]
        set cy [expr {($y1 + $y2)/2.0}]

        # Draw component name
        $c create text $cx $cy \
            -text $name \
            -fill white \
            -font {Arial 9 bold} \
            -tags [list layout components "block_$name"]

        # Display dimensions if sufficient space exists
        if {$w*$scale > 55 && $h*$scale > 35} {

            $c create text $cx [expr {$cy + 14}] \
                -text "${w}x${h}" \
                -fill "#e2e8f0" \
                -font {Arial 8} \
                -tags [list layout components "block_$name"]
        }

        incr index
    }
}
