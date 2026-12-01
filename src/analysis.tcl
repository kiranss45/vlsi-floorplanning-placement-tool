
# ==========================================
# VLSI Floorplanner - Optimization Analysis
# ==========================================

set showCurrentCurve 1

# ==========================================
# Create a metric display card
# ==========================================

proc createMetricCard {parent id title value color} {

    set f $parent.$id

    frame $f \
        -bg "#1e293b" \
        -padx 15 \
        -pady 12

    label $f.title \
        -text $title \
        -bg "#1e293b" \
        -fg "#94a3b8" \
        -font {Arial 10}

    pack $f.title -pady 4

    label $f.value \
        -text $value \
        -bg "#1e293b" \
        -fg $color \
        -font {Arial 20 bold}

    pack $f.value -pady 4

    return $f
}

# ==========================================
# Draw optimization convergence graph
# ==========================================

proc drawConvergenceGraph {} {

    global optimizationHistory showCurrentCurve

    if {![winfo exists .analysis.graph]} {
        return
    }

    set c .analysis.graph

    $c delete all

    set width [winfo width $c]
    set height [winfo height $c]

    if {$width < 150 || $height < 150} {
        return
    }

    # Graph margins
    set left 85
    set right [expr {$width-25}]
    set top 45
    set bottom [expr {$height-55}]

    set graphWidth [expr {$right-$left}]
    set graphHeight [expr {$bottom-$top}]

    if {$graphWidth <= 0 || $graphHeight <= 0} {
        return
    }

    # Find maximum iteration
    set maxIteration \
        [lindex [lindex $optimizationHistory end] 0]

    if {$maxIteration <= 0} {
        set maxIteration 1
    }

    # Find minimum and maximum HPWL
    set values {}

    foreach point $optimizationHistory {

        lassign $point iteration current best

        lappend values $current
        lappend values $best
    }

    set minCost [tcl::mathfunc::min {*}$values]
    set maxCost [tcl::mathfunc::max {*}$values]

    # Add padding around graph values
    set range [expr {$maxCost-$minCost}]

    if {$range <= 0} {
        set range 1.0
    }

    set minCost [expr {
        max(0.0, $minCost-0.05*$range)
    }]

    set maxCost [expr {
        $maxCost+0.05*$range
    }]

    set range [expr {$maxCost-$minCost}]

    # Graph title
    $c create text \
        [expr {$width/2.0}] 20 \
        -text "Simulated Annealing Convergence" \
        -fill "#e2e8f0" \
        -font {Arial 13 bold}

    # ======================================
    # Horizontal grid and HPWL labels
    # ======================================

    for {set i 0} {$i <= 5} {incr i} {

        set fraction [expr {$i/5.0}]

        set value [expr {
            $minCost+$fraction*$range
        }]

        set y [expr {
            $bottom-$fraction*$graphHeight
        }]

        $c create line \
            $left $y $right $y \
            -fill "#334155" \
            -dash {3 3}

        $c create text \
            [expr {$left-10}] $y \
            -text [format "%.0f" $value] \
            -fill "#94a3b8" \
            -anchor e \
            -font {Arial 9}
    }

    # ======================================
    # Vertical grid and iteration labels
    # ======================================

    for {set i 0} {$i <= 5} {incr i} {

        set fraction [expr {$i/5.0}]

        set value [expr {
            int($fraction*$maxIteration)
        }]

        set x [expr {
            $left+$fraction*$graphWidth
        }]

        $c create line \
            $x $top $x $bottom \
            -fill "#334155" \
            -dash {3 3}

        $c create text \
            $x [expr {$bottom+15}] \
            -text $value \
            -fill "#94a3b8" \
            -font {Arial 9}
    }

    # Draw graph axes
    $c create line \
        $left $top $left $bottom \
        -fill "#cbd5e1" \
        -width 2

    $c create line \
        $left $bottom $right $bottom \
        -fill "#cbd5e1" \
        -width 2

    # Axis labels
    $c create text \
        [expr {($left+$right)/2.0}] \
        [expr {$height-15}] \
        -text "Iterations" \
        -fill "#e2e8f0" \
        -font {Arial 10 bold}

    $c create text \
        20 [expr {($top+$bottom)/2.0}] \
        -text "HPWL (um)" \
        -angle 90 \
        -fill "#e2e8f0" \
        -font {Arial 10 bold}

    # ======================================
    # Generate curve coordinates
    # ======================================

    set currentPoints {}
    set bestPoints {}

    foreach point $optimizationHistory {

        lassign $point iteration current best

        set x [expr {
            $left+
            double($iteration)/$maxIteration*$graphWidth
        }]

        set yCurrent [expr {
            $bottom-
            ($current-$minCost)/$range*$graphHeight
        }]

        set yBest [expr {
            $bottom-
            ($best-$minCost)/$range*$graphHeight
        }]

        lappend currentPoints $x $yCurrent
        lappend bestPoints $x $yBest
    }

    # Draw current cost curve
    if {$showCurrentCurve &&
        [llength $currentPoints] >= 4} {

        $c create line \
            {*}$currentPoints \
            -fill "#60a5fa" \
            -width 2
    }

    # Draw best cost curve
    if {[llength $bestPoints] >= 4} {

        $c create line \
            {*}$bestPoints \
            -fill "#4ade80" \
            -width 3
    }
}

# ==========================================
# Draw before-versus-after comparison
# ==========================================

proc drawComparisonGraph {} {

    global initialHPWL optimizedHPWL

    if {![winfo exists .analysis.comparison]} {
        return
    }

    set c .analysis.comparison

    $c delete all

    set width [winfo width $c]

    if {$width < 300} {
        return
    }

    set left 110
    set available [expr {$width-230}]

    set maximum [expr {
        max($initialHPWL, $optimizedHPWL, 1.0)
    }]

    set initialWidth [expr {
        $initialHPWL/$maximum*$available
    }]

    set optimizedWidth [expr {
        $optimizedHPWL/$maximum*$available
    }]

    $c create text \
        [expr {$width/2.0}] 18 \
        -text "Initial vs Optimized HPWL" \
        -fill "#e2e8f0" \
        -font {Arial 12 bold}

    # Initial HPWL bar
    $c create text 15 52 \
        -text "Initial" \
        -anchor w \
        -fill "#e2e8f0" \
        -font {Arial 10}

    $c create rectangle \
        $left 40 \
        [expr {$left+$available}] 65 \
        -fill "#334155" \
        -outline ""

    $c create rectangle \
        $left 40 \
        [expr {$left+$initialWidth}] 65 \
        -fill "#60a5fa" \
        -outline ""

    $c create text \
        [expr {$left+$available+10}] 52 \
        -text [format "%.2f" $initialHPWL] \
        -anchor w \
        -fill "#e2e8f0" \
        -font {Arial 10 bold}

    # Optimized HPWL bar
    $c create text 15 92 \
        -text "Optimized" \
        -anchor w \
        -fill "#e2e8f0" \
        -font {Arial 10}

    $c create rectangle \
        $left 80 \
        [expr {$left+$available}] 105 \
        -fill "#334155" \
        -outline ""

    $c create rectangle \
        $left 80 \
        [expr {$left+$optimizedWidth}] 105 \
        -fill "#4ade80" \
        -outline ""

    $c create text \
        [expr {$left+$available+10}] 92 \
        -text [format "%.2f" $optimizedHPWL] \
        -anchor w \
        -fill "#e2e8f0" \
        -font {Arial 10 bold}
}

# ==========================================
# Open optimization analysis dashboard
# ==========================================

proc showAnalysisDashboard {} {

    global optimizationHistory
    global initialHPWL optimizedHPWL
    global blocks placed showCurrentCurve

    # Ensure optimization has been performed
    if {!$placed ||
        [llength $optimizationHistory] < 2} {

        tk_messageBox \
            -title "Analysis" \
            -icon warning \
            -message "Complete placement optimization first."

        return
    }

    # Close previous dashboard if present
    if {[winfo exists .analysis]} {
        destroy .analysis
    }

    # Calculate improvement percentage
    set improvement 0.0

    if {$initialHPWL > 0} {

        set improvement [expr {
            100.0*($initialHPWL-$optimizedHPWL)
            /$initialHPWL
        }]
    }

    set iterations \
        [lindex [lindex $optimizationHistory end] 0]

    # Create dashboard window
    toplevel .analysis

    wm title .analysis \
        "VLSI Optimization Analysis Dashboard"

    wm geometry .analysis 1000x780
    wm minsize .analysis 750 650

    .analysis configure -bg "#101722"

    # Dashboard heading
    label .analysis.title \
        -text "OPTIMIZATION ANALYSIS DASHBOARD" \
        -bg "#101722" \
        -fg "#60a5fa" \
        -font {Arial 17 bold}

    pack .analysis.title -pady 12

    # ======================================
    # Summary metric cards
    # ======================================

    frame .analysis.metrics \
        -bg "#101722"

    pack .analysis.metrics \
        -fill x \
        -padx 10 \
        -pady 5

    set cards [list \
        [createMetricCard \
            .analysis.metrics initial \
            "Initial HPWL (um)" \
            [format "%.2f" $initialHPWL] \
            "#60a5fa"] \
        [createMetricCard \
            .analysis.metrics optimized \
            "Optimized HPWL (um)" \
            [format "%.2f" $optimizedHPWL] \
            "#4ade80"] \
        [createMetricCard \
            .analysis.metrics improvement \
            "Improvement" \
            [format "%.2f%%" $improvement] \
            "#4ade80"] \
        [createMetricCard \
            .analysis.metrics iterations \
            "Iterations" \
            $iterations \
            "#e2e8f0"]]

    foreach card $cards {

        pack $card \
            -side left \
            -fill both \
            -expand 1 \
            -padx 4
    }

    # ======================================
    # Bottom controls
    # ======================================

    button .analysis.close \
        -text "Close Dashboard" \
        -command {destroy .analysis} \
        -bg "#334155" \
        -fg white \
        -font {Arial 10 bold} \
        -padx 15 \
        -pady 6

    pack .analysis.close \
        -side bottom \
        -pady 8

    # Placement validation statistics
    frame .analysis.validation \
        -bg "#1e293b"

    pack .analysis.validation \
        -side bottom \
        -fill x \
        -padx 10 \
        -pady 5

    set summary "Components: [dict size $blocks]     |     Overlaps: [countOverlaps]     |     Boundary Violations: [countBoundaryViolations]"

    label .analysis.validation.text \
        -text $summary \
        -bg "#1e293b" \
        -fg "#4ade80" \
        -font {Arial 11 bold}

    pack .analysis.validation.text \
        -pady 10

    # HPWL comparison chart
    canvas .analysis.comparison \
        -height 125 \
        -bg "#0b1220" \
        -highlightthickness 0

    pack .analysis.comparison \
        -side bottom \
        -fill x \
        -padx 10 \
        -pady 5

    # ======================================
    # Graph legend
    # ======================================

    frame .analysis.legend \
        -bg "#101722"

    pack .analysis.legend \
        -side bottom \
        -fill x \
        -padx 10 \
        -pady 4

    checkbutton .analysis.legend.current \
        -text "Current HPWL" \
        -variable showCurrentCurve \
        -command drawConvergenceGraph \
        -bg "#101722" \
        -fg "#60a5fa" \
        -activebackground "#101722" \
        -activeforeground "#60a5fa" \
        -selectcolor "#0b1220"

    pack .analysis.legend.current \
        -side left \
        -padx 15

    label .analysis.legend.best \
        -text "Best HPWL" \
        -bg "#101722" \
        -fg "#4ade80" \
        -font {Arial 10 bold}

    pack .analysis.legend.best \
        -side left \
        -padx 15

    # ======================================
    # Convergence graph canvas
    # ======================================

    canvas .analysis.graph \
        -height 320 \
        -bg "#0b1220" \
        -highlightthickness 0

    pack .analysis.graph \
        -fill both \
        -expand 1 \
        -padx 10 \
        -pady 5

    # Redraw graphs when window resizes
    bind .analysis.graph <Configure> {
        drawConvergenceGraph
    }

    bind .analysis.comparison <Configure> {
        drawComparisonGraph
    }

    update idletasks

    drawConvergenceGraph
    drawComparisonGraph

    logMessage "Optimization analysis dashboard opened."
}

# ==========================================
# Reset old optimization results
# ==========================================

proc resetOptimizationAnalysis {} {

    global optimizationHistory
    global initialHPWL optimizedHPWL

    set optimizationHistory {}
    set initialHPWL 0
    set optimizedHPWL 0

    if {[winfo exists .analysis]} {
        destroy .analysis
    }
}

# ==========================================
# Design operation wrappers
# ==========================================

proc importWithAnalysisReset {} {
    resetOptimizationAnalysis
    importDesign
}

proc floorplanWithAnalysisReset {} {
    resetOptimizationAnalysis
    generateFloorplan
}

proc placeWithAnalysisReset {} {
    resetOptimizationAnalysis
    autoPlace
}

proc optimizeWithAnalysis {} {

    global placed floorplanReady

    if {!$placed || !$floorplanReady} {
        logMessage "ERROR: Complete automatic placement first."
        return
    }

    if {![isValidPlacement $::blocks]} {
        logMessage "ERROR: Initial placement is invalid."
        return
    }

    resetOptimizationAnalysis

    optimizePlacement

    showAnalysisDashboard
}
