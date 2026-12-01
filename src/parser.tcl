
# ==========================================
# VLSI Floorplanner - Design Parser
# Custom Design File Import
# ==========================================

set blocks [dict create]
set nets [dict create]
set placed 0

set importedBlockFile ""
set importedNetFile ""

# ==========================================
# Read valid lines from input file
# ==========================================

proc readDesignLines {filename} {

    set fp [open $filename r]

    try {
        set content [read $fp]
    } finally {
        close $fp
    }

    set result {}

    foreach line [split $content "\n"] {

        # Remove comments
        set line [lindex [split $line "#"] 0]

        set line [string trim $line]

        if {$line eq ""} {
            continue
        }

        lappend result $line
    }

    return $result
}

# ==========================================
# Validate positive dimensions
# ==========================================

proc validDimension {value} {

    if {![string is double -strict $value]} {
        return 0
    }

    if {[catch {
        expr {$value > 0 && $value < Inf}
    } result]} {
        return 0
    }

    return $result
}

# ==========================================
# Parse circuit block definitions
# ==========================================

proc readBlocks {filename} {

    set result [dict create]

    foreach line [readDesignLines $filename] {

        set fields [regexp -all -inline {\S+} $line]

        if {[llength $fields] != 3} {

            error "Invalid block definition: $line\nExpected: Name Width Height"
        }

        lassign $fields name width height

        # Validate component name
        if {![regexp {^[A-Za-z0-9_]+$} $name]} {

            error "Invalid component name: $name"
        }

        # Validate physical dimensions
        if {![validDimension $width] ||
            ![validDimension $height]} {

            error "Invalid dimensions for component $name"
        }

        # Detect duplicate components
        if {[dict exists $result $name]} {

            error "Duplicate component: $name"
        }

        # Store component information
        dict set result $name [dict create \
            width [expr {double($width)}] \
            height [expr {double($height)}] \
            x 0 \
            y 0]
    }

    if {[dict size $result] == 0} {

        error "No circuit components found."
    }

    return $result
}

# ==========================================
# Parse netlist definitions
# ==========================================

proc readNets {filename designBlocks} {

    set result [dict create]

    foreach line [readDesignLines $filename] {

        set fields [regexp -all -inline {\S+} $line]

        set netName [lindex $fields 0]

        set connections [lrange $fields 1 end]

        # Validate net name
        if {![regexp {^[A-Za-z0-9_]+$} $netName]} {

            error "Invalid net name: $netName"
        }

        # Check minimum number of connections
        if {[llength $connections] < 2} {

            error "Net $netName must connect at least two components."
        }

        # Detect duplicate connections
        if {[llength $connections] !=
            [llength [lsort -unique $connections]]} {

            error "Duplicate component connection in net $netName"
        }

        # Detect duplicate net names
        if {[dict exists $result $netName]} {

            error "Duplicate net: $netName"
        }

        # Verify connected components
        foreach component $connections {

            if {![dict exists $designBlocks $component]} {

                error "Unknown component $component in net $netName"
            }
        }

        dict set result $netName $connections
    }

    return $result
}

# ==========================================
# Import and validate selected design files
# ==========================================

proc loadDesignFiles {blockFile netFile} {

    global blocks nets placed
    global floorplanReady dieWidth dieHeight
    global componentCount utilization
    global wirelength overlaps status
    global importedBlockFile importedNetFile

    # Parse files before modifying current design
    if {[catch {

        set newBlocks [readBlocks $blockFile]

        set newNets [readNets $netFile $newBlocks]

    } message]} {

        logMessage "IMPORT ERROR: $message"

        tk_messageBox \
            -title "Import Failed" \
            -icon error \
            -message $message

        return 0
    }

    # Clear previous interaction and analysis
    clearInteractionState

    resetOptimizationAnalysis

    # Store validated design
    set blocks $newBlocks
    set nets $newNets

    set importedBlockFile $blockFile
    set importedNetFile $netFile

    # Reset placement state
    set placed 0
    set floorplanReady 0

    set dieWidth 0
    set dieHeight 0

    # Update component list
    .workspace.left.list delete 0 end

    dict for {name data} $blocks {

        .workspace.left.list insert end $name
    }

    # Reset design metrics
    set componentCount [dict size $blocks]

    set utilization "N/A"
    set wirelength "N/A"
    set overlaps "N/A"

    set status "Design imported successfully"

    # Clear old canvas objects
    .workspace.canvas delete all

    drawGrid

    # Display import information
    logMessage "--------------------------------"
    logMessage "Design imported successfully."

    logMessage "Block file: [file tail $blockFile]"
    logMessage "Netlist file: [file tail $netFile]"

    logMessage "Components: $componentCount"

    logMessage "Nets: [dict size $nets]"

    logMessage "Total block area: [format %.2f [calculateBlockArea]] um^2"

    logMessage "Generate floorplan to continue."

    return 1
}

# ==========================================
# Load default sample design
# ==========================================

proc importDefaultDesign {} {

    global projectDir

    set blockFile [file join \
        $projectDir inputs blocks.txt]

    set netFile [file join \
        $projectDir inputs nets.txt]

    loadDesignFiles $blockFile $netFile
}

# ==========================================
# Import custom design using file dialogs
# ==========================================

proc importCustomDesign {} {

    global projectDir

    # Select component definition file
    set blockFile [tk_getOpenFile \
        -title "Select Component Definition File" \
        -initialdir [file join $projectDir inputs] \
        -filetypes {
            {"Text Files" {.txt}}
            {"Block Files" {.blocks}}
            {"All Files" {*}}
        }]

    if {$blockFile eq ""} {

        logMessage "Design import cancelled."

        return
    }

    # Select netlist file
    set netFile [tk_getOpenFile \
        -title "Select Netlist File" \
        -initialdir [file dirname $blockFile] \
        -filetypes {
            {"Text Files" {.txt}}
            {"Netlist Files" {.nets .net}}
            {"All Files" {*}}
        }]

    if {$netFile eq ""} {

        logMessage "Design import cancelled."

        return
    }

    # Import selected files
    loadDesignFiles $blockFile $netFile
}

# ==========================================
# Main import selection dialog
# ==========================================

proc importDesign {} {

    if {[winfo exists .importdialog]} {

        raise .importdialog

        return
    }

    toplevel .importdialog

    wm title .importdialog "Import Circuit Design"

    wm geometry .importdialog 480x300

    wm resizable .importdialog 0 0

    wm transient .importdialog .

    .importdialog configure -bg "#101722"

    label .importdialog.title \
        -text "IMPORT CIRCUIT DESIGN" \
        -bg "#101722" \
        -fg "#60a5fa" \
        -font {Arial 17 bold}

    pack .importdialog.title -pady 20

    label .importdialog.description \
        -text "Choose a sample design or import your own circuit files." \
        -bg "#101722" \
        -fg "#94a3b8" \
        -wraplength 420 \
        -font {Arial 10}

    pack .importdialog.description -pady 5

    # Default design button
    button .importdialog.default \
        -text "Load Default Sample Design" \
        -bg "#2563eb" \
        -fg white \
        -font {Arial 11 bold} \
        -width 32 \
        -pady 10 \
        -command {

            destroy .importdialog

            importDefaultDesign
        }

    pack .importdialog.default -pady 12

    # Custom design button
    button .importdialog.custom \
        -text "Browse Custom Design Files" \
        -bg "#334155" \
        -fg white \
        -font {Arial 11 bold} \
        -width 32 \
        -pady 10 \
        -command {

            destroy .importdialog

            importCustomDesign
        }

    pack .importdialog.custom -pady 5

    # Cancel button
    button .importdialog.cancel \
        -text "Cancel" \
        -bg "#1e293b" \
        -fg white \
        -width 12 \
        -command {destroy .importdialog}

    pack .importdialog.cancel -pady 10

    grab set .importdialog
}
