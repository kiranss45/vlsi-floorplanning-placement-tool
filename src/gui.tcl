
# ==========================================
# VLSI Floorplanner - Graphical Interface
# ==========================================

# Application settings
wm title . "Automated VLSI Floorplanning and Placement Tool"
wm geometry . 1250x800
wm minsize . 1000 650

# Application colors
set bg "#101722"
set panel "#1e293b"
set fg "#e2e8f0"
set accent "#60a5fa"

. configure -bg $bg

# Default design parameters
set chipWidth 1000
set chipHeight 800
set componentCount 0
set utilization "0%"
set wirelength "N/A"
set overlaps "N/A"
set status "Ready"

# ==========================================
# Output console function
# ==========================================

proc logMessage {message} {

    .console.text configure -state normal
    .console.text insert end "$message\n"
    .console.text see end
    .console.text configure -state disabled
}

# ==========================================
# Menu bar
# ==========================================

menu .menubar
. configure -menu .menubar

# File menu
menu .menubar.file -tearoff 0

.menubar add cascade \
    -label "File" \
    -menu .menubar.file

.menubar.file add command \
    -label "Import Design" \
    -command importDesign

.menubar.file add separator

.menubar.file add command \
    -label "Exit" \
    -command exit

# Design menu
menu .menubar.design -tearoff 0

.menubar add cascade \
    -label "Design" \
    -menu .menubar.design

.menubar.design add command \
    -label "Generate Floorplan" \
    -command generateFloorplan

.menubar.design add command \
    -label "Automatic Placement" \
    -command autoPlace

# View menu
menu .menubar.view -tearoff 0

.menubar add cascade \
    -label "View" \
    -menu .menubar.view

.menubar.view add checkbutton \
    -label "Show Nets" \
    -variable showNets \
    -command toggleNets

# Help menu
menu .menubar.help -tearoff 0

.menubar add cascade \
    -label "Help" \
    -menu .menubar.help

.menubar.help add command \
    -label "About" \
    -command {
        tk_messageBox \
            -title "About" \
            -message "Automated VLSI Floorplanning and Placement Tool\nDeveloped using Tcl/Tk"
    }

# ==========================================
# Toolbar
# ==========================================

frame .toolbar -bg $panel

pack .toolbar -side top -fill x

foreach name {
    "Import Design"
    "Floorplan"
    "Auto Place"
    "Optimize"
    "Export"
} {

    set id [string map {" " "_"} \
        [string tolower $name]]

    button .toolbar.$id \
        -text $name \
        -bg "#334155" \
        -fg $fg \
        -activebackground "#475569" \
        -activeforeground white \
        -font {Arial 10 bold} \
        -relief flat \
        -padx 15 \
        -pady 8 \
        -command [list logMessage "$name: Not implemented yet"]

    pack .toolbar.$id \
        -side left \
        -padx 5 \
        -pady 8
}

# Show Nets checkbox
checkbutton .toolbar.shownets \
    -text "Show Nets" \
    -variable showNets \
    -command toggleNets \
    -bg $panel \
    -fg $fg \
    -activebackground $panel \
    -activeforeground white \
    -selectcolor "#0b1220" \
    -font {Arial 10}

pack .toolbar.shownets \
    -side right \
    -padx 15 \
    -pady 8

# ==========================================
# Status bar
# ==========================================

label .statusbar \
    -textvariable status \
    -bg $panel \
    -fg $fg \
    -anchor w \
    -padx 10

pack .statusbar \
    -side bottom \
    -fill x

# ==========================================
# Output console
# ==========================================

frame .console -bg $panel

pack .console \
    -side bottom \
    -fill x \
    -padx 5 \
    -pady 5

label .console.title \
    -text "OUTPUT CONSOLE" \
    -bg $panel \
    -fg $accent \
    -font {Arial 10 bold}

pack .console.title \
    -anchor w \
    -padx 8 \
    -pady 5

text .console.text \
    -height 6 \
    -bg "#0b1220" \
    -fg "#4ade80" \
    -font {Consolas 10} \
    -state disabled \
    -yscrollcommand {.console.scroll set}

scrollbar .console.scroll \
    -orient vertical \
    -command {.console.text yview}

pack .console.scroll \
    -side right \
    -fill y \
    -pady 5

pack .console.text \
    -side left \
    -fill both \
    -expand 1 \
    -padx 5 \
    -pady 5

# ==========================================
# Main workspace
# ==========================================

frame .workspace -bg $bg

pack .workspace \
    -fill both \
    -expand 1

# ==========================================
# Left panel - Design inputs
# ==========================================

frame .workspace.left \
    -bg $panel \
    -width 220

pack .workspace.left \
    -side left \
    -fill y \
    -padx 5 \
    -pady 5

label .workspace.left.title \
    -text "DESIGN INPUT" \
    -bg $panel \
    -fg $accent \
    -font {Arial 12 bold}

pack .workspace.left.title -pady 15

# Chip dimension input fields
foreach {name variable} {
    "Chip Width" chipWidth
    "Chip Height" chipHeight
} {

    label .workspace.left.l$variable \
        -text $name \
        -bg $panel \
        -fg $fg

    pack .workspace.left.l$variable \
        -anchor w \
        -padx 15 \
        -pady 5

    entry .workspace.left.e$variable \
        -textvariable $variable \
        -bg "#0b1220" \
        -fg white \
        -insertbackground white \
        -width 20

    pack .workspace.left.e$variable \
        -padx 15 \
        -pady 5
}

# Component list
label .workspace.left.components \
    -text "COMPONENTS" \
    -bg $panel \
    -fg $accent \
    -font {Arial 10 bold}

pack .workspace.left.components -pady 15

listbox .workspace.left.list \
    -bg "#0b1220" \
    -fg $fg \
    -width 23 \
    -height 15

pack .workspace.left.list \
    -padx 10 \
    -pady 5

# ==========================================
# Right panel - Performance metrics
# ==========================================

frame .workspace.right \
    -bg $panel \
    -width 200

pack .workspace.right \
    -side right \
    -fill y \
    -padx 5 \
    -pady 5

label .workspace.right.title \
    -text "DESIGN METRICS" \
    -bg $panel \
    -fg $accent \
    -font {Arial 12 bold}

pack .workspace.right.title \
    -padx 15 \
    -pady 15

foreach {name variable} {
    "Components" componentCount
    "Area Utilization" utilization
    "HPWL (um)" wirelength
    "Overlaps" overlaps
} {

    label .workspace.right.l$variable \
        -text $name \
        -bg $panel \
        -fg $fg \
        -font {Arial 10}

    pack .workspace.right.l$variable \
        -pady 5

    label .workspace.right.v$variable \
        -textvariable $variable \
        -bg $panel \
        -fg "#4ade80" \
        -font {Arial 20 bold}

    pack .workspace.right.v$variable \
        -pady 8
}

# ==========================================
# Central chip visualization canvas
# ==========================================

canvas .workspace.canvas \
    -bg "#0b1220" \
    -highlightthickness 0

pack .workspace.canvas \
    -side left \
    -fill both \
    -expand 1 \
    -padx 5 \
    -pady 5

# ==========================================
# Draw responsive background grid
# ==========================================

proc drawGrid {} {

    set c .workspace.canvas

    $c delete grid

    set w [winfo width $c]
    set h [winfo height $c]

    for {set x 0} {$x < $w} {incr x 25} {

        $c create line $x 0 $x $h \
            -fill "#263449" \
            -tags grid
    }

    for {set y 0} {$y < $h} {incr y 25} {

        $c create line 0 $y $w $y \
            -fill "#263449" \
            -tags grid
    }

    $c lower grid
}

# ==========================================
# Application startup
# ==========================================

logMessage "VLSI Floorplanning Tool initialized."
logMessage "Graphical interface loaded successfully."
logMessage "Waiting for design input..."
