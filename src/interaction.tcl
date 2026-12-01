
# ==========================================
# VLSI Floorplanner - Manual Placement
# Interactive Component Movement
# ==========================================

set selectedBlock ""
set dragActive 0

set dragStartX 0
set dragStartY 0

set originalX 0
set originalY 0

set originalPlacement {}

# ==========================================
# Calculate canvas coordinate transformation
# ==========================================

proc getCanvasTransform {} {

    global dieWidth dieHeight

    set c .workspace.canvas

    set cw [winfo width $c]
    set ch [winfo height $c]

    set margin 40

    if {$dieWidth <= 0 || $dieHeight <= 0 ||
        $cw <= 2*$margin || $ch <= 2*$margin} {

        return {}
    }

    set sx [expr {
        double($cw-2*$margin)/$dieWidth
    }]

    set sy [expr {
        double($ch-2*$margin)/$dieHeight
    }]

    set scale [expr {min($sx,$sy)}]

    set ox [expr {
        ($cw-$dieWidth*$scale)/2.0
    }]

    set oy [expr {
        ($ch-$dieHeight*$scale)/2.0
    }]

    return [list $scale $ox $oy]
}

# ==========================================
# Identify component under mouse pointer
# ==========================================

proc getBlockAtPointer {} {

    global blocks

    set c .workspace.canvas

    foreach item [$c find withtag current] {

        foreach tag [$c gettags $item] {

            if {[string match "block_*" $tag]} {

                set name [string range $tag 6 end]

                if {[dict exists $blocks $name]} {
                    return $name
                }
            }
        }
    }

    return ""
}

# ==========================================
# Highlight selected component
# ==========================================

proc highlightSelectedBlock {} {

    global selectedBlock

    if {$selectedBlock eq ""} {
        return
    }

    set c .workspace.canvas

    foreach item [$c find withtag "block_$selectedBlock"] {

        if {[$c type $item] eq "rectangle"} {

            $c itemconfigure $item \
                -outline "#facc15" \
                -width 3
        }
    }
}

# ==========================================
# Highlight overlapping components
# ==========================================

proc highlightOverlappingBlocks {} {

    global blocks

    set c .workspace.canvas

    set names [dict keys $blocks]
    set n [llength $names]

    for {set i 0} {$i < $n} {incr i} {

        for {set j [expr {$i+1}]} {$j < $n} {incr j} {

            set nameA [lindex $names $i]
            set nameB [lindex $names $j]

            set a [dict get $blocks $nameA]
            set b [dict get $blocks $nameB]

            if {[checkOverlap $a $b]} {

                foreach name [list $nameA $nameB] {

                    foreach item \
                        [$c find withtag "block_$name"] {

                        if {[$c type $item] eq "rectangle"} {

                            $c itemconfigure $item \
                                -outline "#ef4444" \
                                -width 3
                        }
                    }
                }
            }
        }
    }
}

# ==========================================
# Refresh layout during manual movement
# ==========================================

proc refreshManualPlacement {} {

    global blocks wirelength overlaps

    drawFloorplan
    drawPlacement
    drawNets

    highlightSelectedBlock
    highlightOverlappingBlocks

    # Update live metrics without console spam
    set wirelength [format "%.2f" \
        [calculateHPWL $blocks]]

    set overlaps [countOverlaps]
}

# ==========================================
# Start dragging a component
# ==========================================

proc startBlockDrag {mouseX mouseY} {

    global blocks placed floorplanReady
    global selectedBlock dragActive
    global dragStartX dragStartY
    global originalX originalY
    global originalPlacement status

    if {!$placed || !$floorplanReady} {
        return
    }

    set selectedBlock [getBlockAtPointer]

    if {$selectedBlock eq ""} {

        set dragActive 0

        drawFloorplan
        drawPlacement
        drawNets

        return
    }

    set dragActive 1

    set dragStartX $mouseX
    set dragStartY $mouseY

    set originalX \
        [dict get $blocks $selectedBlock x]

    set originalY \
        [dict get $blocks $selectedBlock y]

    # Save placement before dragging
    set originalPlacement $blocks

    set status "Moving component: $selectedBlock"

    .workspace.canvas configure \
        -cursor fleur

    highlightSelectedBlock

    # Select matching component in listbox
    set index [lsearch -exact \
        [dict keys $blocks] $selectedBlock]

    if {$index >= 0} {

        .workspace.left.list selection clear 0 end

        .workspace.left.list selection set $index

        .workspace.left.list see $index
    }
}

# ==========================================
# Move component with mouse
# ==========================================

proc moveBlockDrag {mouseX mouseY} {

    global blocks dragActive selectedBlock
    global dragStartX dragStartY
    global originalX originalY
    global dieWidth dieHeight status

    if {!$dragActive || $selectedBlock eq ""} {
        return
    }

    set transform [getCanvasTransform]

    if {[llength $transform] != 3} {
        return
    }

    lassign $transform scale ox oy

    # Convert pixel displacement to physical units
    set dx [expr {
        ($mouseX-$dragStartX)/$scale
    }]

    set dy [expr {
        ($mouseY-$dragStartY)/$scale
    }]

    set newX [expr {$originalX+$dx}]
    set newY [expr {$originalY+$dy}]

    set w [dict get $blocks $selectedBlock width]
    set h [dict get $blocks $selectedBlock height]

    # Restrict movement within chip boundaries
    set newX [expr {
        max(0.0,min($newX,$dieWidth-$w))
    }]

    set newY [expr {
        max(0.0,min($newY,$dieHeight-$h))
    }]

    # Update component coordinates
    dict set blocks $selectedBlock x $newX
    dict set blocks $selectedBlock y $newY

    # Refresh layout and metrics
    refreshManualPlacement

    set status "$selectedBlock | X: [format %.2f $newX] | Y: [format %.2f $newY]"
}

# ==========================================
# Finish component movement
# ==========================================

proc finishBlockDrag {} {

    global blocks dragActive selectedBlock
    global originalPlacement status

    if {!$dragActive} {
        return
    }

    set dragActive 0

    .workspace.canvas configure \
        -cursor arrow

    # Reject invalid placement
    if {![isValidPlacement $blocks]} {

        set blocks $originalPlacement

        set status "Invalid movement rejected"

        logMessage "WARNING: Movement of $selectedBlock rejected."
        logMessage "Previous valid position restored."

    } else {

        # Clear old optimization results only
        # when the physical placement changes
        if {$blocks ne $originalPlacement} {

            resetOptimizationAnalysis

            set x [dict get $blocks $selectedBlock x]
            set y [dict get $blocks $selectedBlock y]

            logMessage "Component $selectedBlock moved."

            logMessage "New position: ([format %.2f $x], [format %.2f $y]) um"

            set status "Manual placement updated"

        } else {

            set status "Component selected: $selectedBlock"
        }
    }

    refreshManualPlacement

    updatePlacementMetrics

    set originalPlacement {}
}

# ==========================================
# Cancel dragging using Escape
# ==========================================

proc cancelBlockDrag {} {

    global blocks dragActive
    global originalPlacement status

    if {!$dragActive} {
        return
    }

    set blocks $originalPlacement

    set dragActive 0

    set originalPlacement {}

    .workspace.canvas configure \
        -cursor arrow

    refreshManualPlacement

    set status "Manual movement cancelled"

    logMessage "Component movement cancelled."
}

# ==========================================
# Inspect component properties
# ==========================================

proc showBlockProperties {name} {

    global blocks nets placed

    if {!$placed || ![dict exists $blocks $name]} {
        return
    }

    set data [dict get $blocks $name]

    set x [dict get $data x]
    set y [dict get $data y]
    set w [dict get $data width]
    set h [dict get $data height]

    set area [expr {$w*$h}]

    lassign [getBlockCenter $data] cx cy

    # Identify connected nets and components
    set connectedNets {}
    set connectedBlocks {}

    dict for {netName connections} $nets {

        if {[lsearch -exact $connections $name] >= 0} {

            lappend connectedNets $netName

            foreach component $connections {

                if {$component ne $name} {

                    lappend connectedBlocks $component
                }
            }
        }
    }

    set connectedBlocks \
        [lsort -unique $connectedBlocks]

    # Close existing property window
    if {[winfo exists .properties]} {
        destroy .properties
    }

    toplevel .properties

    wm title .properties \
        "Component Properties - $name"

    wm geometry .properties 460x520

    wm resizable .properties 0 0

    .properties configure \
        -bg "#101722"

    # Window heading
    label .properties.title \
        -text $name \
        -bg "#101722" \
        -fg "#60a5fa" \
        -font {Arial 22 bold}

    pack .properties.title \
        -pady 15

    # Property table
    frame .properties.info \
        -bg "#1e293b"

    pack .properties.info \
        -fill x \
        -padx 15 \
        -pady 5

    set properties [list \
        "Width" "$w um" \
        "Height" "$h um" \
        "Area" "$area um^2" \
        "X Position" "[format %.2f $x] um" \
        "Y Position" "[format %.2f $y] um" \
        "Center X" "[format %.2f $cx] um" \
        "Center Y" "[format %.2f $cy] um" \
        "Connected Nets" [llength $connectedNets]]

    set row 0

    foreach {key value} $properties {

        label .properties.info.key$row \
            -text $key \
            -bg "#1e293b" \
            -fg "#94a3b8" \
            -font {Arial 10}

        label .properties.info.value$row \
            -text $value \
            -bg "#1e293b" \
            -fg "#e2e8f0" \
            -font {Arial 10 bold}

        grid .properties.info.key$row \
            -row $row \
            -column 0 \
            -sticky w \
            -padx 12 \
            -pady 5

        grid .properties.info.value$row \
            -row $row \
            -column 1 \
            -sticky e \
            -padx 12 \
            -pady 5

        incr row
    }

    grid columnconfigure \
        .properties.info 1 -weight 1

    # Connected net information
    label .properties.nets \
        -text "Nets: [join $connectedNets {, }]" \
        -bg "#101722" \
        -fg "#facc15" \
        -wraplength 420 \
        -font {Arial 10}

    pack .properties.nets \
        -pady 10

    # Connected components
    label .properties.connections \
        -text "Connected Components:\n[join $connectedBlocks {, }]" \
        -bg "#101722" \
        -fg "#e2e8f0" \
        -wraplength 420 \
        -font {Arial 10}

    pack .properties.connections \
        -pady 10

    button .properties.close \
        -text "Close" \
        -command {destroy .properties} \
        -bg "#334155" \
        -fg white \
        -padx 20 \
        -pady 5

    pack .properties.close \
        -side bottom \
        -pady 12
}

# ==========================================
# Inspect component from canvas
# ==========================================

proc inspectCanvasBlock {} {

    set name [getBlockAtPointer]

    if {$name ne ""} {
        showBlockProperties $name
    }
}

# ==========================================
# Inspect component from listbox
# ==========================================

proc inspectListBlock {} {

    set selection \
        [.workspace.left.list curselection]

    if {[llength $selection] == 0} {
        return
    }

    set name [.workspace.left.list get \
        [lindex $selection 0]]

    showBlockProperties $name
}

# ==========================================
# Clear old interaction state
# ==========================================

proc clearInteractionState {} {

    global selectedBlock dragActive
    global originalPlacement

    set selectedBlock ""
    set dragActive 0
    set originalPlacement {}

    .workspace.canvas configure \
        -cursor arrow

    if {[winfo exists .properties]} {
        destroy .properties
    }
}

# ==========================================
# Design operation wrappers
# ==========================================

proc interactiveImport {} {

    clearInteractionState
    importWithAnalysisReset
}

proc interactiveFloorplan {} {

    clearInteractionState
    floorplanWithAnalysisReset
}

proc interactiveAutoPlace {} {

    clearInteractionState
    placeWithAnalysisReset
}

proc interactiveOptimize {} {

    clearInteractionState
    optimizeWithAnalysis
}

# ==========================================
# Configure mouse and keyboard events
# ==========================================

proc setupInteraction {} {

    set c .workspace.canvas

    # Left mouse button selects component
    bind $c <ButtonPress-1> {
        startBlockDrag %x %y
    }

    # Move component while button is held
    bind $c <B1-Motion> {
        moveBlockDrag %x %y
    }

    # Finish movement on mouse release
    bind $c <ButtonRelease-1> {
        finishBlockDrag
    }

    # Right click opens component properties
    bind $c <Button-3> {
        inspectCanvasBlock
    }

    # Double-click component in listbox
    bind .workspace.left.list <Double-Button-1> {
        inspectListBlock
    }

    # Escape cancels active movement
    bind . <Escape> {
        cancelBlockDrag
    }

    logMessage "Interactive placement enabled."
    logMessage "Drag components to move them."
    logMessage "Right-click a component to inspect properties."
}
