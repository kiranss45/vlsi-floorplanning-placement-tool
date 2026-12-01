
# ==========================================
# VLSI Floorplanner - Design Metrics
# ==========================================

# Check overlap between two rectangles
proc checkOverlap {a b} {

    set ax [dict get $a x]
    set ay [dict get $a y]
    set aw [dict get $a width]
    set ah [dict get $a height]

    set bx [dict get $b x]
    set by [dict get $b y]
    set bw [dict get $b width]
    set bh [dict get $b height]

    return [expr {
        $ax < $bx + $bw &&
        $ax + $aw > $bx &&
        $ay < $by + $bh &&
        $ay + $ah > $by
    }]
}

# Count overlapping component pairs
proc countOverlaps {} {
    global blocks

    set names [dict keys $blocks]
    set n [llength $names]
    set count 0

    for {set i 0} {$i < $n} {incr i} {

        for {set j [expr {$i+1}]} {$j < $n} {incr j} {

            set a [dict get $blocks [lindex $names $i]]
            set b [dict get $blocks [lindex $names $j]]

            if {[checkOverlap $a $b]} {
                incr count
            }
        }
    }

    return $count
}

# Count blocks outside chip boundary
proc countBoundaryViolations {} {
    global blocks dieWidth dieHeight

    set count 0

    dict for {name data} $blocks {

        set x [dict get $data x]
        set y [dict get $data y]
        set w [dict get $data width]
        set h [dict get $data height]

        if {$x < 0 || $y < 0 ||
            $x + $w > $dieWidth ||
            $y + $h > $dieHeight} {

            incr count
        }
    }

    return $count
}

# Calculate center coordinates of a block
proc getBlockCenter {data} {

    set x [dict get $data x]
    set y [dict get $data y]
    set w [dict get $data width]
    set h [dict get $data height]

    set cx [expr {$x + $w/2.0}]
    set cy [expr {$y + $h/2.0}]

    return [list $cx $cy]
}

# Calculate Manhattan distance
proc manhattanDistance {x1 y1 x2 y2} {

    return [expr {
        abs($x2 - $x1) + abs($y2 - $y1)
    }]
}

# Calculate HPWL of a single net
proc calculateNetHPWL {connections designBlocks} {

    set xs {}
    set ys {}

    foreach name $connections {

        set data [dict get $designBlocks $name]

        lassign [getBlockCenter $data] cx cy

        lappend xs $cx
        lappend ys $cy
    }

    if {[llength $xs] < 2} {
        return 0.0
    }

    set xmin [tcl::mathfunc::min {*}$xs]
    set xmax [tcl::mathfunc::max {*}$xs]

    set ymin [tcl::mathfunc::min {*}$ys]
    set ymax [tcl::mathfunc::max {*}$ys]

    return [expr {
        ($xmax - $xmin) + ($ymax - $ymin)
    }]
}

# Calculate total HPWL of design
proc calculateHPWL {designBlocks} {
    global nets

    set total 0.0

    dict for {netName connections} $nets {

        set length [calculateNetHPWL \
            $connections $designBlocks]

        set total [expr {$total + $length}]
    }

    return $total
}

# Update metrics displayed in GUI
proc updatePlacementMetrics {} {

    global blocks componentCount
    global utilization overlaps wirelength
    global dieWidth dieHeight

    set componentCount [dict size $blocks]

    set area [calculateBlockArea]

    set chipArea [expr {
        double($dieWidth) * $dieHeight
    }]

    set utilization [format "%.2f%%" \
        [expr {100.0*$area/$chipArea}]]

    set overlaps [countOverlaps]

    set violations [countBoundaryViolations]

    set wirelength [format "%.2f" \
        [calculateHPWL $blocks]]

    logMessage "Total HPWL: $wirelength um"
    logMessage "Overlapping pairs: $overlaps"
    logMessage "Boundary violations: $violations"

    if {$overlaps == 0 && $violations == 0} {
        logMessage "Placement is geometrically valid."
    } else {
        logMessage "WARNING: Invalid placement."
    }
}
