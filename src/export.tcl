
# ==========================================
# VLSI Floorplanner - Export Module
# ==========================================

# ==========================================
# Write content to a file
# ==========================================

proc writeExportFile {filename content} {

    set fp [open $filename w]

    try {

        fconfigure $fp -encoding utf-8

        puts -nonewline $fp $content

    } finally {

        close $fp
    }
}

# ==========================================
# Export placement coordinates as CSV
# ==========================================

proc exportPlacementCSV {directory} {

    global blocks

    set content "Name,Width_um,Height_um,X_um,Y_um,Area_um2\n"

    dict for {name data} $blocks {

        set w [dict get $data width]
        set h [dict get $data height]
        set x [dict get $data x]
        set y [dict get $data y]

        set area [expr {$w*$h}]

        append content [format \
            "%s,%.6f,%.6f,%.6f,%.6f,%.6f\n" \
            $name $w $h $x $y $area]
    }

    writeExportFile \
        [file join $directory placement.csv] \
        $content
}

# ==========================================
# Export optimization convergence history
# ==========================================

proc exportConvergenceCSV {directory} {

    global optimizationHistory

    set content "Iteration,Current_HPWL_um,Best_HPWL_um\n"

    foreach point $optimizationHistory {

        lassign $point iteration current best

        append content [format \
            "%d,%.6f,%.6f\n" \
            $iteration $current $best]
    }

    writeExportFile \
        [file join $directory convergence.csv] \
        $content
}

# ==========================================
# Export chip layout as SVG image
# ==========================================

proc exportLayoutSVG {directory} {

    global blocks nets dieWidth dieHeight

    set margin 50

    set svgWidth [expr {$dieWidth+2*$margin}]
    set svgHeight [expr {$dieHeight+2*$margin}]

    set colors {
        #2563eb
        #16836a
        #7956a6
        #0e7490
        #b7791f
        #be5672
        #4f46e5
        #64748b
        #a15d36
        #258779
    }

    set content ""

    append content "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"

    append content "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1200\" viewBox=\"0 0 $svgWidth $svgHeight\">\n"

    # Background
    append content "<rect width=\"$svgWidth\" height=\"$svgHeight\" fill=\"#0b1220\"/>\n"

    # Chip title
    set titleX [expr {$svgWidth/2.0}]

    append content "<text x=\"$titleX\" y=\"30\" fill=\"white\" font-size=\"18\" text-anchor=\"middle\">VLSI Chip Layout - $dieWidth x $dieHeight um</text>\n"

    # Chip boundary
    append content "<rect x=\"$margin\" y=\"$margin\" width=\"$dieWidth\" height=\"$dieHeight\" fill=\"none\" stroke=\"#60a5fa\" stroke-width=\"3\" stroke-dasharray=\"8 4\"/>\n"

    # ======================================
    # Draw circuit components
    # ======================================

    set index 0

    dict for {name data} $blocks {

        set x [expr {
            [dict get $data x]+$margin
        }]

        set y [expr {
            [dict get $data y]+$margin
        }]

        set w [dict get $data width]
        set h [dict get $data height]

        set color [lindex $colors \
            [expr {$index % [llength $colors]}]]

        append content "<rect x=\"$x\" y=\"$y\" width=\"$w\" height=\"$h\" fill=\"$color\" stroke=\"#cbd5e1\" stroke-width=\"1.5\"/>\n"

        incr index
    }

    # ======================================
    # Draw net connections
    # ======================================

    dict for {netName connections} $nets {

        set first [lindex $connections 0]

        set firstData [dict get $blocks $first]

        set x1 [expr {
            [dict get $firstData x]+
            [dict get $firstData width]/2.0+
            $margin
        }]

        set y1 [expr {
            [dict get $firstData y]+
            [dict get $firstData height]/2.0+
            $margin
        }]

        foreach name [lrange $connections 1 end] {

            set data [dict get $blocks $name]

            set x2 [expr {
                [dict get $data x]+
                [dict get $data width]/2.0+
                $margin
            }]

            set y2 [expr {
                [dict get $data y]+
                [dict get $data height]/2.0+
                $margin
            }]

            append content "<line x1=\"$x1\" y1=\"$y1\" x2=\"$x2\" y2=\"$y2\" stroke=\"#facc15\" stroke-width=\"1.5\" stroke-dasharray=\"5 4\" opacity=\"0.7\"/>\n"
        }
    }

    # ======================================
    # Draw component labels
    # ======================================

    dict for {name data} $blocks {

        set w [dict get $data width]
        set h [dict get $data height]

        set cx [expr {
            [dict get $data x]+$w/2.0+$margin
        }]

        set cy [expr {
            [dict get $data y]+$h/2.0+$margin
        }]

        set fontSize [expr {
            min(16.0, $h/4.0,
            $w/(0.65*[string length $name]))
        }]

        append content "<text x=\"$cx\" y=\"$cy\" fill=\"white\" font-size=\"$fontSize\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-family=\"Arial\" font-weight=\"bold\">$name</text>\n"
    }

    append content "</svg>\n"

    writeExportFile \
        [file join $directory layout.svg] \
        $content
}

# ==========================================
# Generate design performance report
# ==========================================

proc exportDesignReport {directory} {

    global blocks nets
    global dieWidth dieHeight
    global importedBlockFile importedNetFile
    global optimizationHistory
    global initialHPWL optimizedHPWL

    set chipArea [expr {
        double($dieWidth)*$dieHeight
    }]

    set blockArea [calculateBlockArea]

    set areaPercent [expr {
        100.0*$blockArea/$chipArea
    }]

    set hpwl [calculateHPWL $blocks]

    set overlapCount [countOverlaps]

    set boundaryCount [countBoundaryViolations]

    set date [clock format [clock seconds] \
        -format "%Y-%m-%d %H:%M:%S"]

    set content ""

    append content "==========================================\n"
    append content "AUTOMATED VLSI FLOORPLANNING AND PLACEMENT\n"
    append content "DESIGN PERFORMANCE REPORT\n"
    append content "==========================================\n\n"

    append content "Generated: $date\n"
    append content "Technology: Tcl/Tk\n\n"

    append content "1. DESIGN INFORMATION\n"
    append content "------------------------------------------\n"

    append content "Block file: [file tail $importedBlockFile]\n"

    append content "Netlist file: [file tail $importedNetFile]\n"

    append content "Components: [dict size $blocks]\n"

    append content "Nets: [dict size $nets]\n\n"

    append content "2. FLOORPLAN INFORMATION\n"
    append content "------------------------------------------\n"

    append content "Chip width: $dieWidth um\n"
    append content "Chip height: $dieHeight um\n"

    append content "Chip area: [format %.2f $chipArea] um^2\n"

    append content "Block area: [format %.2f $blockArea] um^2\n"

    append content "Area utilization: [format %.2f $areaPercent]%\n\n"

    append content "3. PLACEMENT METRICS\n"
    append content "------------------------------------------\n"

    append content "Total HPWL: [format %.2f $hpwl] um\n"

    append content "Overlapping pairs: $overlapCount\n"

    append content "Boundary violations: $boundaryCount\n\n"

    append content "4. OPTIMIZATION RESULTS\n"
    append content "------------------------------------------\n"

    if {[llength $optimizationHistory] >= 2} {

        set improvement 0.0

        if {$initialHPWL > 0} {

            set improvement [expr {
                100.0*($initialHPWL-$optimizedHPWL)
                /$initialHPWL
            }]
        }

        set iterations [lindex \
            [lindex $optimizationHistory end] 0]

        append content "Algorithm: Simulated Annealing\n"

        append content "Initial HPWL: [format %.2f $initialHPWL] um\n"

        append content "Optimized HPWL: [format %.2f $optimizedHPWL] um\n"

        append content "Improvement: [format %.2f $improvement]%\n"

        append content "Iterations: $iterations\n"

    } else {

        append content "No current optimization history available.\n"
    }

    append content "\n5. FINAL VALIDATION\n"
    append content "------------------------------------------\n"

    if {[isValidPlacement $blocks]} {

        append content "Placement status: VALID\n"

    } else {

        append content "Placement status: INVALID\n"
    }

    append content "\n6. MODEL LIMITATIONS\n"
    append content "------------------------------------------\n"

    append content "HPWL is estimated using component centers.\n"

    append content "Net connections are not physically routed wires.\n"

    append content "The tool uses simplified rectangular circuit blocks.\n"

    append content "Timing, power and manufacturing rules are not evaluated.\n"

    append content "\n==========================================\n"

    append content "END OF REPORT\n"

    append content "==========================================\n"

    writeExportFile \
        [file join $directory design_report.txt] \
        $content
}

# ==========================================
# Generate placement validation report
# ==========================================

proc exportValidationReport {directory} {

    global blocks dieWidth dieHeight

    set content ""

    append content "PLACEMENT VALIDATION REPORT\n"
    append content "==========================================\n\n"

    append content "1. BOUNDARY VALIDATION\n"
    append content "------------------------------------------\n"

    set boundaryCount 0

    dict for {name data} $blocks {

        set x [dict get $data x]
        set y [dict get $data y]
        set w [dict get $data width]
        set h [dict get $data height]

        if {$x < 0 || $y < 0 ||
            $x+$w > $dieWidth ||
            $y+$h > $dieHeight} {

            append content "$name : OUTSIDE CHIP BOUNDARY\n"

            incr boundaryCount

        } else {

            append content "$name : PASS\n"
        }
    }

    append content "\n2. OVERLAP VALIDATION\n"
    append content "------------------------------------------\n"

    set names [dict keys $blocks]

    set n [llength $names]

    set overlapCount 0

    for {set i 0} {$i < $n} {incr i} {

        for {set j [expr {$i+1}]} \
            {$j < $n} {incr j} {

            set nameA [lindex $names $i]
            set nameB [lindex $names $j]

            set a [dict get $blocks $nameA]
            set b [dict get $blocks $nameB]

            if {[checkOverlap $a $b]} {

                append content "OVERLAP: $nameA and $nameB\n"

                incr overlapCount
            }
        }
    }

    if {$overlapCount == 0} {

        append content "No overlapping components detected.\n"
    }

    append content "\n3. VALIDATION SUMMARY\n"
    append content "------------------------------------------\n"

    append content "Total components: $n\n"

    append content "Boundary violations: $boundaryCount\n"

    append content "Overlapping pairs: $overlapCount\n"

    if {$boundaryCount == 0 &&
        $overlapCount == 0} {

        append content "Final result: PASS\n"

    } else {

        append content "Final result: FAIL\n"
    }

    writeExportFile \
        [file join $directory validation_report.txt] \
        $content
}

# ==========================================
# Main export operation
# ==========================================

proc exportDesign {} {

    global projectDir blocks placed
    global floorplanReady status

    if {!$placed || !$floorplanReady} {

        tk_messageBox \
            -title "Export Design" \
            -icon warning \
            -message "Complete automatic placement before exporting."

        return
    }

    if {![isValidPlacement $blocks]} {

        tk_messageBox \
            -title "Export Design" \
            -icon error \
            -message "The current placement is invalid."

        return
    }

    set outputDir [file join $projectDir outputs]

    if {[catch {
        file mkdir $outputDir
    } message]} {

        tk_messageBox \
            -icon error \
            -message $message

        return
    }

    # Select export destination
    set destination [tk_chooseDirectory \
        -title "Select Export Destination" \
        -initialdir $outputDir \
        -mustexist 1]

    if {$destination eq ""} {

        logMessage "Export cancelled."

        return
    }

    # Create a unique timestamped folder
    set timestamp [clock format [clock seconds] \
        -format "%Y%m%d_%H%M%S"]

    set baseName "design_$timestamp"

    set directory [file join \
        $destination $baseName]

    set suffix 1

    while {[file exists $directory]} {

        set directory [file join \
            $destination "${baseName}_$suffix"]

        incr suffix
    }

    set status "Exporting design..."

    if {[catch {

        file mkdir $directory

        exportPlacementCSV $directory

        exportLayoutSVG $directory

        exportConvergenceCSV $directory

        exportDesignReport $directory

        exportValidationReport $directory

    } message]} {

        set status "Export failed"

        logMessage "EXPORT ERROR: $message"

        tk_messageBox \
            -title "Export Failed" \
            -icon error \
            -message "Export failed:\n$message\n\nSome files may have been created."

        return
    }

    set status "Design exported successfully"

    logMessage "--------------------------------"
    logMessage "Design export completed."
    logMessage "Output directory: $directory"
    logMessage "Generated placement.csv"
    logMessage "Generated layout.svg"
    logMessage "Generated convergence.csv"
    logMessage "Generated design_report.txt"
    logMessage "Generated validation_report.txt"

    set answer [tk_messageBox \
        -title "Export Successful" \
        -icon info \
        -type yesno \
        -message "Design exported successfully.\n\n5 files generated.\n\nLocation:\n$directory\n\nOpen output folder?"]

    if {$answer eq "yes"} {

        if {[catch {

            exec explorer.exe \
                [file nativename $directory] &

        } message]} {

            logMessage "Unable to open Explorer: $message"
        }
    }
}
