
# ==========================================
# VLSI Floorplanner - Benchmark Suite
# ==========================================

set projectDir [file dirname \
    [file dirname [file normalize [info script]]]]

# Load complete application
source [file join $projectDir main.tcl]

# ==========================================
# Benchmark configuration
# ==========================================

set benchmarkRuns 5

set benchmarkDesigns {
    {Default blocks.txt nets.txt 1000 800}
    {SoC blocks_demo.txt nets_demo.txt 1000 800}
}

# ==========================================
# Run benchmark suite
# ==========================================

proc runBenchmarks {} {

    global projectDir benchmarkRuns benchmarkDesigns
    global blocks nets placed floorplanReady
    global chipWidth chipHeight

    set outputDir [file join $projectDir outputs]

    file mkdir $outputDir

    set timestamp [clock format [clock seconds] \
        -format "%Y%m%d_%H%M%S"]

    set outputFile [file join \
        $outputDir "benchmark_$timestamp.csv"]

    set fp [open $outputFile w]

    # Prevent optimization dialogs from
    # interrupting automated benchmark runs
    rename tk_messageBox originalMessageBox

    proc tk_messageBox {args} {

        set index [lsearch -exact $args -message]

        if {$index >= 0} {

            puts [lindex $args [expr {$index+1}]]
        }

        return ok
    }

    try {

        puts $fp "Design,Run,Seed,Blocks,Nets,Initial_HPWL,Optimized_HPWL,Improvement_Percent,Time_ms,Overlaps,Boundary_Violations,Valid"

        puts "\n=========================================="
        puts "VLSI FLOORPLANNER - BENCHMARK SUITE"
        puts "=========================================="

        foreach design $benchmarkDesigns {

            lassign $design \
                name blockFile netFile width height

            set totalInitial 0.0
            set totalFinal 0.0
            set totalImprovement 0.0
            set totalTime 0.0

            set successfulRuns 0
            set validRuns 0

            puts "\nBENCHMARK: $name"
            puts "------------------------------------------"

            for {set run 1} \
                {$run <= $benchmarkRuns} \
                {incr run} {

                set seed [expr {1000+$run}]

                # Load fresh design for every run
                set loaded [loadDesignFiles \
                    [file join $projectDir inputs $blockFile] \
                    [file join $projectDir inputs $netFile]]

                if {!$loaded} {

                    puts "ERROR: Design import failed."

                    continue
                }

                set chipWidth $width
                set chipHeight $height

                generateFloorplan

                if {!$floorplanReady} {

                    puts "ERROR: Floorplan generation failed."

                    continue
                }

                autoPlace

                if {!$placed ||
                    ![isValidPlacement $blocks]} {

                    puts "ERROR: Initial placement invalid."

                    continue
                }

                # Record initial placement cost
                set before [calculateHPWL $blocks]

                # Set reproducible random seed
                expr {srand($seed)}

                # Measure optimization execution time
                set start [clock milliseconds]

                optimizePlacement

                set elapsed [expr {
                    [clock milliseconds]-$start
                }]

                # Measure final placement
                set after [calculateHPWL $blocks]

                set improvement 0.0

                if {$before > 0} {

                    set improvement [expr {
                        100.0*($before-$after)/$before
                    }]
                }

                set overlapCount [countOverlaps]

                set boundaryCount \
                    [countBoundaryViolations]

                set valid [expr {
                    [isValidPlacement $blocks] &&
                    $after <= $before+0.000001
                }]

                if {$valid} {

                    incr validRuns
                }

                incr successfulRuns

                # Accumulate performance metrics
                set totalInitial [expr {
                    $totalInitial+$before
                }]

                set totalFinal [expr {
                    $totalFinal+$after
                }]

                set totalImprovement [expr {
                    $totalImprovement+$improvement
                }]

                set totalTime [expr {
                    $totalTime+$elapsed
                }]

                # Display individual result
                puts [format \
                    "Run %d | Initial: %.2f | Final: %.2f | Improvement: %.2f%% | Time: %d ms | Valid: %d" \
                    $run $before $after \
                    $improvement $elapsed $valid]

                # Write result to CSV
                puts $fp [format \
                    "%s,%d,%d,%d,%d,%.6f,%.6f,%.6f,%d,%d,%d,%d" \
                    $name $run $seed \
                    [dict size $blocks] \
                    [dict size $nets] \
                    $before $after $improvement \
                    $elapsed $overlapCount \
                    $boundaryCount $valid]

                flush $fp
            }

            # Calculate benchmark averages
            if {$successfulRuns > 0} {

                set avgInitial [expr {
                    $totalInitial/$successfulRuns
                }]

                set avgFinal [expr {
                    $totalFinal/$successfulRuns
                }]

                set avgImprovement [expr {
                    $totalImprovement/$successfulRuns
                }]

                set avgTime [expr {
                    $totalTime/$successfulRuns
                }]

                puts "\nSUMMARY: $name"

                puts [format \
                    "Average initial HPWL: %.2f um" \
                    $avgInitial]

                puts [format \
                    "Average optimized HPWL: %.2f um" \
                    $avgFinal]

                puts [format \
                    "Average improvement: %.2f%%" \
                    $avgImprovement]

                puts [format \
                    "Average execution time: %.2f ms" \
                    $avgTime]

                puts "Completed runs: $successfulRuns/$benchmarkRuns"

                puts "Valid runs: $validRuns/$successfulRuns"
            }
        }

    } finally {

        close $fp

        rename tk_messageBox {}

        rename originalMessageBox tk_messageBox
    }

    puts "\n=========================================="
    puts "BENCHMARK COMPLETED"
    puts "Results saved to:"
    puts $outputFile
    puts "=========================================="

    logMessage "Benchmark completed."

    logMessage "Results: $outputFile"

    tk_messageBox \
        -title "Benchmark Completed" \
        -icon info \
        -message "Benchmark completed.\n\nResults saved to:\n$outputFile"
}

# Start benchmark after GUI initialization
after 500 runBenchmarks
