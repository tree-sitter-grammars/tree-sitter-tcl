runtime_case {commands.txt::Commands} runtime-asserted {
    proc echo {value} {set ::seen $value}
    eval $source
    assert_equal $seen hello
    assert_equal $hi heelo
}

runtime_case {commands.txt::Command substitution} runtime-asserted {
    set calls {}
    proc echo {value} {
        lappend ::calls $value
        return $value
    }
    assert_equal [eval $source] hello
    assert_equal $calls {hello hello}
}

runtime_case {commands.txt::Command with no terminator} runtime-asserted {
    set calls {}
    proc foo {} {lappend ::calls foo}
    proc baz {body} {uplevel 1 $body}
    eval $source
    assert_equal $calls {foo foo foo}
}

runtime_case {commands.txt::Command with trailing terminator} runtime-asserted {
    set calls {}
    proc aa {} {lappend ::calls aa}
    proc baz {body} {uplevel 1 $body}
    eval $source
    assert_equal $calls aa
}

runtime_case {commands.txt::Command with middle terminator} runtime-asserted {
    set calls {}
    proc aa {} {lappend ::calls aa}
    proc baz {body} {uplevel 1 $body}
    eval $source
    assert_equal $calls {aa aa}
}

runtime_case {commands.txt::Semicolon immediately after a word} runtime-asserted {
    proc foo {value} {set ::seen $value}
    eval $source
    assert_equal $seen bar
}

runtime_case {commands.txt::Semicolon immediately after a number} runtime-asserted {
    eval $source
    assert_equal [package provide hw] 1.0
}

runtime_case {commands.txt::Semicolon immediately after a command substitution} runtime-asserted {
    proc foo {value} {set ::seen $value}
    set expected [info script]
    eval $source
    assert_equal $seen $expected
}

runtime_case {commands.txt::Two commands separated by a semicolon without spaces} runtime-asserted {
    eval $source
    assert_equal [list $a $b] {1 2}
}

runtime_case \
    {commands.txt::Semicolon immediately after a quoted word or variable substitution} \
    runtime-asserted {
    set calls {}
    set bar substituted
    proc foo {value} {lappend ::calls $value}
    eval $source
    assert_equal $calls {bar substituted}
}

runtime_case {commands.txt::Semicolons in quoted and escaped words} runtime-asserted {
    set calls {}
    proc foo {value} {lappend ::calls $value}
    eval $source
    assert_equal $calls [list {bar;baz} {bar;baz}]
}
