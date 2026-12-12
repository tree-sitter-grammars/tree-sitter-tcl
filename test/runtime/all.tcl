set runtime_dir [file dirname [file normalize [info script]]]
source [file join $runtime_dir assertions.tcl]
set corpus {}
set coverage {}

foreach path [lsort [glob [file join $runtime_dir .. corpus *.txt]]] {
    set channel [open $path rb]
    try {
        set lines [split [read $channel] "\n"]
    } finally {
        close $channel
    }
    for {set i 0} {$i < [llength $lines]} {incr i} {
        if {![regexp {^={10,}$} [lindex $lines $i]]} {
            continue
        }
        set name [lindex $lines [expr {$i + 1}]]
        set header_end [expr {$i + 2}]
        if {[lindex $lines $header_end] eq ":error"} {
            incr header_end
        }
        if {![regexp {^={10,}$} [lindex $lines $header_end]]
            || [lindex $lines [expr {$header_end + 1}]] ne ""} {
            error "Unexpected corpus header: $path / $name"
        }
        set start [expr {$header_end + 2}]
        set end $start
        while {$end < [llength $lines]
            && ![regexp {^-{10,}$} [lindex $lines $end]]} {
            incr end
        }
        if {$end == [llength $lines]} {
            error "Missing corpus separator: $path / $name"
        }
        set key "[file tail $path]::$name"
        if {[dict exists $corpus $key]} {
            error "Duplicate corpus case: $key"
        }
        dict set corpus $key [join [lrange $lines $start [expr {$end - 1}]] "\n"]
        set i $end
    }
}

proc runtime_case {key status body {expected_output ""}} {
    global runtime_dir corpus coverage
    if {![dict exists $corpus $key] || [dict exists $coverage $key]} {
        error "Unknown or duplicate runtime mapping: $key"
    }
    if {$status ni {runtime-asserted expected-error}} {
        error "Invalid coverage status: $status"
    }
    set channel [file tempfile path]
    try {
        puts $channel [list source [file join $runtime_dir assertions.tcl]]
        # List quoting preserves the corpus bytes, including incomplete Tcl and EOF.
        puts $channel [list set source [dict get $corpus $key]]
        puts $channel $body
        close $channel
        set channel ""
        set output [exec -keepnewline [info nameofexecutable] $path]
        assert_equal $output $expected_output
    } finally {
        if {$channel ne ""} {
            close $channel
        }
        file delete $path
    }
    dict set coverage $key $status
    puts "PASS $status $key"
}

foreach path [lsort [glob [file join $runtime_dir *.cases.tcl]]] {
    source $path
}

set missing 0
foreach key [dict keys $corpus] {
    if {![dict exists $coverage $key]} {
        puts "NOT-COVERED $key"
        incr missing
    }
}
# The native suite tracks the original 70-case baseline independently of added
# corpus cases. Report expanded unmapped cases without lowering baseline coverage.
set accepted 0
set rejected 0
dict for {key status} $coverage {
    if {$status eq "runtime-asserted"} {
        incr accepted
    } else {
        incr rejected
    }
}
# Keep the original baseline without preventing parser PRs from adding cases.
if {$accepted < 60 || $rejected < 10} {
    error "Runtime coverage fell below the baseline: 60 runtime-asserted, 10 expected-error"
}
puts "Coverage: $accepted runtime-asserted; $rejected expected-error; $missing not-covered"
