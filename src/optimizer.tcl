
# ==========================================
# VLSI Floorplanner - Optimization Engine
# Simulated Annealing Algorithm
# ==========================================

set optimizationHistory {}
set initialHPWL 0
set optimizedHPWL 0

# ==========================================
# Check whether a candidate placement is valid
# ==========================================

proc isValidPlacement {design} {

    global dieWidth dieHeight

    set names [dict keys $design]
    set n [llength $names]

    # Check chip boundaries
    dict for {name data} $design {

        set x [dict get $data x]
        set y [dict get $data y]
        set w [dict get $data width]
        set h [dict get $data height]

        if {$x < 0 || $y < 0 ||
            $x + $w > $dieWidth ||
            $y + $h > $dieHeight} {

            return 0
        }
    }

    # Check component overlaps
    for {set i 0} {$i < $n} {incr i} {

        for {set j [expr {$i+1}]} {$j < $n} {incr j} {

            set a [dict get $design [lindex $names $i]]
            set b [dict get $design [lindex $names $j]]

            if {[checkOverlap $a $b]} {
                return 0
            }
        }
    }

    return 1
}

# ==========================================
# Generate a random neighboring placement
# ==========================================

proc generateNeighbor {design temperature} {

    global dieWidth dieHeight

    set candidate $design
    set names [dict keys $design]
    set n [llength $names]

    # Select a random component
    set index [expr {int(rand()*$n)}]
    set name [lindex $names $index]

    set data [dict get $design $name]

    set x [dict get $data x]
    set y [dict get $data y]
    set w [dict get $data width]
    set h [dict get $data height]

    set moveType [expr {rand()}]

    # --------------------------------------
    # Method 1: Swap two components
    # --------------------------------------

    if {$moveType < 0.25 && $n > 1} {

        set index2 $index

        while {$index2 == $index} {
            set index2 [expr {int(rand()*$n)}]
        }

        set name2 [lindex $names $index2]

        set x2 [dict get $design $name2 x]
        set y2 [dict get $design $name2 y]

        dict set candidate $name x $x2
        dict set candidate $name y $y2

        dict set candidate $name2 x $x
        dict set candidate $name2 y $y

    # --------------------------------------
    # Method 2: Random global relocation
    # --------------------------------------

    } elseif {$moveType < 0.40} {

        set newX [expr {
            rand()*($dieWidth-$w)
        }]

        set newY [expr {
            rand()*($dieHeight-$h)
        }]

        dict set candidate $name x $newX
        dict set candidate $name y $newY

    # --------------------------------------
    # Method 3: Local component movement
    # --------------------------------------

    } else {

        set maxMove [expr {
            max(5.0, min(150.0, $temperature))
        }]

        set dx [expr {
            (2.0*rand()-1.0)*$maxMove
        }]

        set dy [expr {
            (2.0*rand()-1.0)*$maxMove
        }]

        set newX [expr {$x+$dx}]
        set newY [expr {$y+$dy}]

        # Keep component within chip boundary
        set newX [expr {
            max(0.0, min($newX, $dieWidth-$w))
        }]

        set newY [expr {
            max(0.0, min($newY, $dieHeight-$h))
        }]

        dict set candidate $name x $newX
        dict set candidate $name y $newY
    }

    return $candidate
}

# ==========================================
# Simulated Annealing Optimization
# ==========================================

proc optimizePlacement {} {

    global blocks placed floorplanReady
    global status
    global optimizationHistory
    global initialHPWL optimizedHPWL

    # Check whether placement exists
    if {!$floorplanReady || !$placed} {

        logMessage "ERROR: Complete automatic placement first."
        return
    }

    # Check initial placement validity
    if {![isValidPlacement $blocks]} {

        logMessage "ERROR: Initial placement is invalid."
        return
    }

    # Algorithm parameters
    set temperature 500.0
    set coolingRate 0.95
    set minimumTemperature 1.0
    set iterationsPerTemperature 100

    # Initial placement and cost
    set current $blocks
    set currentCost [calculateHPWL $current]

    set best $current
    set bestCost $currentCost

    set initialHPWL $currentCost

    set iteration 0
    set acceptedMoves 0
    set rejectedMoves 0
    set invalidMoves 0

    set optimizationHistory \
        [list [list 0 $currentCost $bestCost]]

    set status "Optimizing placement..."

    logMessage "--------------------------------"
    logMessage "Starting Simulated Annealing..."
    logMessage "Initial HPWL: [format %.2f $initialHPWL] um"
    logMessage "Initial temperature: $temperature"
    logMessage "Cooling rate: $coolingRate"

    set startTime [clock milliseconds]

    update idletasks

    # ======================================
    # Main optimization loop
    # ======================================

    while {$temperature > $minimumTemperature} {

        for {set i 0} \
            {$i < $iterationsPerTemperature} \
            {incr i} {

            incr iteration

            # Generate candidate placement
            set candidate [generateNeighbor \
                $current $temperature]

            # Reject geometrically invalid solutions
            if {![isValidPlacement $candidate]} {

                incr invalidMoves
                continue
            }

            # Calculate candidate cost
            set candidateCost \
                [calculateHPWL $candidate]

            set delta [expr {
                $candidateCost-$currentCost
            }]

            set accept 0

            # Accept better solutions
            if {$delta <= 0} {

                set accept 1

            } else {

                # Probabilistic acceptance
                set probability [expr {
                    exp(-$delta/$temperature)
                }]

                if {rand() < $probability} {
                    set accept 1
                }
            }

            # Update current solution
            if {$accept} {

                set current $candidate
                set currentCost $candidateCost

                incr acceptedMoves

                # Save best solution found
                if {$currentCost < $bestCost} {

                    set best $current
                    set bestCost $currentCost
                }

            } else {

                incr rejectedMoves
            }
        }

        # Save optimization history
        lappend optimizationHistory \
            [list $iteration $currentCost $bestCost]

        # Reduce temperature
        set temperature [expr {
            $temperature*$coolingRate
        }]

        # Update progress periodically
        if {$iteration % 1000 == 0} {

            logMessage "Iteration $iteration | Best HPWL: [format %.2f $bestCost]"

            set status "Optimizing: $iteration iterations"

            update idletasks
        }
    }

    # ======================================
    # Restore best placement found
    # ======================================

    set blocks $best
    set optimizedHPWL $bestCost

    set elapsed [expr {
        ([clock milliseconds]-$startTime)/1000.0
    }]

    # Calculate percentage improvement
    set improvement 0.0

    if {$initialHPWL > 0} {

        set improvement [expr {
            100.0*($initialHPWL-$optimizedHPWL)
            /$initialHPWL
        }]
    }

    # Redraw optimized placement
    drawFloorplan
    drawPlacement
    drawNets

    set status "Optimization completed"

    # Display final results
    logMessage "--------------------------------"
    logMessage "Optimization completed."
    logMessage "Total iterations: $iteration"
    logMessage "Accepted moves: $acceptedMoves"
    logMessage "Rejected moves: $rejectedMoves"
    logMessage "Invalid moves: $invalidMoves"

    logMessage "Initial HPWL: [format %.2f $initialHPWL] um"

    logMessage "Optimized HPWL: [format %.2f $optimizedHPWL] um"

    logMessage "Improvement: [format %.2f $improvement]%"

    logMessage "Execution time: [format %.3f $elapsed] seconds"

    updatePlacementMetrics

    # Show optimization summary
    tk_messageBox \
        -title "Optimization Results" \
        -icon info \
        -message "Simulated Annealing Completed\n\nInitial HPWL: [format %.2f $initialHPWL] um\nOptimized HPWL: [format %.2f $optimizedHPWL] um\nImprovement: [format %.2f $improvement]%\nIterations: $iteration\nOverlaps: [countOverlaps]\nBoundary Violations: [countBoundaryViolations]\nExecution Time: [format %.3f $elapsed] seconds"
}
