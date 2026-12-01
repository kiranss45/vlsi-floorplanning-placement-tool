
# ==========================================
# VLSI Floorplanner - Automated Core Tests
# ==========================================

set projectDir [file dirname \
    [file dirname [file normalize [info script]]]]

# Load backend modules
source [file join $projectDir src parser.tcl]
source [file join $projectDir src floorplan.tcl]
source [file join $projectDir src placement.tcl]
source [file join $projectDir src metrics.tcl]

set passed 0
set failed 0

# ==========================================
# Test execution procedure
# ==========================================

proc runTest {name condition} {

    global passed failed

    if {[catch {
        uplevel 1 [list expr $condition]
    } result]} {

        puts "FAIL: $name"
        puts "      Error: $result"

        incr failed

    } elseif {$result} {

        puts "PASS: $name"

        incr passed

    } else {

        puts "FAIL: $name"

        incr failed
    }
}

puts "=========================================="
puts "VLSI FLOORPLANNER - AUTOMATED TESTS"
puts "=========================================="

# ==========================================
# TEST 1: Block parser
# ==========================================

puts "\n1. BLOCK PARSER TESTS"

set blocks [readBlocks \
    [file join $projectDir inputs blocks.txt]]

runTest "Default design contains 10 blocks" {
    [dict size $blocks] == 10
}

runTest "CPU block exists" {
    [dict exists $blocks CPU]
}

runTest "CPU width is correct" {
    [dict get $blocks CPU width] == 250
}

runTest "CPU height is correct" {
    [dict get $blocks CPU height] == 200
}

runTest "Total block area is correct" {
    abs([calculateBlockArea] - 217600.0) < 0.001
}

# ==========================================
# TEST 2: Netlist parser
# ==========================================

puts "\n2. NETLIST PARSER TESTS"

set nets [readNets \
    [file join $projectDir inputs nets.txt] \
    $blocks]

runTest "Default design contains 12 nets" {
    [dict size $nets] == 12
}

runTest "Net N1 connects CPU and ALU" {
    [dict get $nets N1] eq {CPU ALU}
}

# ==========================================
# TEST 3: Dimension validation
# ==========================================

puts "\n3. DIMENSION VALIDATION TESTS"

runTest "Positive dimension accepted" {
    [validDimension 100]
}

runTest "Negative dimension rejected" {
    ![validDimension -100]
}

runTest "Zero dimension rejected" {
    ![validDimension 0]
}

runTest "Text dimension rejected" {
    ![validDimension abc]
}

# ==========================================
# TEST 4: Overlap detection
# ==========================================

puts "\n4. OVERLAP DETECTION TESTS"

set blockA [dict create \
    x 0 y 0 width 100 height 100]

set blockB [dict create \
    x 50 y 50 width 100 height 100]

set blockC [dict create \
    x 200 y 200 width 100 height 100]

set blockD [dict create \
    x 100 y 0 width 100 height 100]

runTest "Overlapping blocks detected" {
    [checkOverlap $blockA $blockB]
}

runTest "Separated blocks do not overlap" {
    ![checkOverlap $blockA $blockC]
}

runTest "Touching edges are not overlaps" {
    ![checkOverlap $blockA $blockD]
}

# ==========================================
# TEST 5: HPWL calculation
# ==========================================

puts "\n5. HPWL CALCULATION TESTS"

set blocks [dict create \
    A [dict create \
        x 0 y 0 width 100 height 100] \
    B [dict create \
        x 200 y 100 width 100 height 100]]

set nets [dict create N1 {A B}]

set placed 1
set floorplanReady 1

runTest "Two-block HPWL equals 300 um" {
    abs([calculateHPWL $blocks] - 300.0) < 0.001
}

# Add third component
dict set blocks C [dict create \
    x 400 y 200 width 100 height 100]

set nets [dict create N1 {A B C}]

runTest "Three-block HPWL equals 600 um" {
    abs([calculateHPWL $blocks] - 600.0) < 0.001
}

# ==========================================
# TEST 6: Boundary validation
# ==========================================

puts "\n6. BOUNDARY VALIDATION TESTS"

set dieWidth 1000
set dieHeight 800

runTest "Valid blocks remain inside chip" {
    [countBoundaryViolations] == 0
}

dict set blocks A x -20

runTest "Negative X position detected" {
    [countBoundaryViolations] == 1
}

dict set blocks A x 0
dict set blocks B x 950

runTest "Block exceeding chip width detected" {
    [countBoundaryViolations] == 1
}

dict set blocks B x 200

# ==========================================
# TEST 7: Complete placement validation
# ==========================================

puts "\n7. PLACEMENT VALIDATION TESTS"

runTest "Legal placement accepted" {
    [isValidPlacement $blocks]
}

dict set blocks B x 50
dict set blocks B y 50

runTest "Overlapping placement rejected" {
    ![isValidPlacement $blocks]
}

dict set blocks B x 200
dict set blocks B y 100

dict set blocks C y 790

runTest "Out-of-bound placement rejected" {
    ![isValidPlacement $blocks]
}

# ==========================================
# TEST 8: Custom benchmark design
# ==========================================

puts "\n8. CUSTOM DESIGN TESTS"

set blocks [readBlocks \
    [file join $projectDir inputs blocks_demo.txt]]

set nets [readNets \
    [file join $projectDir inputs nets_demo.txt] \
    $blocks]

runTest "SoC design contains 15 blocks" {
    [dict size $blocks] == 15
}

runTest "SoC design contains 20 nets" {
    [dict size $nets] == 20
}

runTest "SoC total block area is correct" {
    abs([calculateBlockArea] - 248300.0) < 0.001
}

# ==========================================
# Final test summary
# ==========================================

set total [expr {$passed+$failed}]

puts "\n=========================================="
puts "TEST SUMMARY"
puts "=========================================="

puts "Total tests : $total"
puts "Passed      : $passed"
puts "Failed      : $failed"

if {$failed == 0} {

    puts "RESULT      : ALL TESTS PASSED"

} else {

    puts "RESULT      : SOME TESTS FAILED"
}

puts "=========================================="

exit [expr {$failed > 0}]
