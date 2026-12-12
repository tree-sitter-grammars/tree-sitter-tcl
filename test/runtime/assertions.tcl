proc assert_equal {actual expected} {
    if {$actual ne $expected} {
        error "Expected [list $expected], got [list $actual]"
    }
}

proc assert_error {script expected_code expected_message} {
    set status [catch {uplevel 1 $script} message options]
    assert_equal $status 1
    assert_equal [dict get $options -errorcode] $expected_code
    assert_equal $message $expected_message
}
