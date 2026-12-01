
# ==========================================
# VLSI Floorplanner - Net Visualization
# ==========================================

set showNets 1

# Draw connections between circuit blocks
proc drawNets {} {

    global blocks nets placed floorplanReady
    global dieWidth dieHeight showNets

    set c .workspace.canvas

    $c delete netlines

    if {!$placed || !$floorplanReady || !$showNets} {
        return
    }

    set cw [winfo width $c]
    set ch [winfo height $c]

    set margin 40

    if {$cw <= 2*$margin || $ch <= 2*$margin} {
        return
    }

    # Calculate physical-to-screen scale
    set sx [expr {
        double($cw - 2*$margin) / $dieWidth
    }]

    set sy [expr {
        double($ch - 2*$margin) / $dieHeight
    }]

    set scale [expr {min($sx, $sy)}]

    set ox [expr {
        ($cw - $dieWidth*$scale)/2.0
    }]

    set oy [expr {
        ($ch - $dieHeight*$scale)/2.0
    }]

    # Draw each net
    dict for {netName connections} $nets {

        set first [lindex $connections 0]

        lassign [getBlockCenter \
            [dict get $blocks $first]] cx1 cy1

        set x1 [expr {$ox + $cx1*$scale}]
        set y1 [expr {$oy + $cy1*$scale}]

        foreach name [lrange $connections 1 end] {

            lassign [getBlockCenter \
                [dict get $blocks $name]] cx2 cy2

            set x2 [expr {$ox + $cx2*$scale}]
            set y2 [expr {$oy + $cy2*$scale}]

            $c create line \
                $x1 $y1 $x2 $y2 \
                -fill "#eab308" \
                -width 1 \
                -dash {4 3} \
                -tags [list layout netlines "net_$netName"]
        }
    }

    # Keep connections behind components
    if {[llength [$c find withtag components]] > 0} {
        $c lower netlines components
    }
}

# Enable or disable net visualization
proc toggleNets {} {

    global showNets

    drawNets

    if {$showNets} {
        logMessage "Net connectivity enabled."
    } else {
        logMessage "Net connectivity hidden."
    }
}
