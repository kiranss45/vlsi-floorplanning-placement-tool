
# ==========================================
# VLSI Floorplanner - Design Parser
# ==========================================
global floorplanReady

set blocks [dict create]
set nets [dict create]
set placed 0
set floorplanReady 0

# Read non-empty, non-comment lines
proc readDesignLines {filename} {
    set fp [open $filename r]
    set content [read $fp]
    close $fp

    set result {}

    foreach line [split $content "\n"] {
        set line [string trim $line]

        if {$line eq "" || [string match "#*" $line]} {
            continue
        }

        lappend result $line
    }

    return $result
}

# Read circuit blocks
proc readBlocks {filename} {
    set result [dict create]

    foreach line [readDesignLines $filename] {
        set fields [regexp -all -inline {\S+} $line]

        if {[llength $fields] != 3} {
            error "Invalid block definition: $line"
        }

        lassign $fields name width height

        if {![string is double -strict $width] ||
            ![string is double -strict $height] ||
            $width <= 0 || $height <= 0} {
            error "Invalid dimensions for $name"
        }

        if {[dict exists $result $name]} {
            error "Duplicate block: $name"
        }

        dict set result $name [dict create \
            width $width \
            height $height \
            x 0 \
            y 0]
    }

    if {[dict size $result] == 0} {
        error "No circuit blocks found"
    }

    return $result
}

# Read net connections
proc readNets {filename designBlocks} {
    set result [dict create]

    foreach line [readDesignLines $filename] {
        set fields [regexp -all -inline {\S+} $line]

        set netName [lindex $fields 0]
        set connections [lrange $fields 1 end]

        if {[llength [lsort -unique $connections]] < 2} {
            error "Net $netName needs at least two distinct blocks"
        }

        if {[dict exists $result $netName]} {
            error "Duplicate net: $netName"
        }

        foreach block $connections {
            if {![dict exists $designBlocks $block]} {
                error "Unknown block $block in net $netName"
            }
        }

        dict set result $netName $connections
    }

    return $result
}

# Import design into the application
proc importDesign {} {
    global projectDir blocks nets placed
    global componentCount status utilization
    global wirelength overlaps

    if {[catch {
        set newBlocks [readBlocks \
            [file join $projectDir inputs blocks.txt]]

        set newNets [readNets \
            [file join $projectDir inputs nets.txt] \
            $newBlocks]
    } message]} {
        logMessage "ERROR: $message"
        tk_messageBox -icon error -message $message
        return
    }

    set blocks $newBlocks
    set nets $newNets
    set placed 0

    .workspace.left.list delete 0 end

    dict for {name data} $blocks {
        .workspace.left.list insert end $name
    }

    set componentCount [dict size $blocks]
    set utilization "N/A"
    set wirelength "N/A"
    set overlaps "N/A"
    set status "Design imported"

    .workspace.canvas delete layout

    logMessage "Design imported successfully."
    logMessage "Blocks: $componentCount"
    logMessage "Nets: [dict size $nets]"
}
