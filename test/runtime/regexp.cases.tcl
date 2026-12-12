runtime_case {regexp.txt::Regexp} runtime-asserted {
    set var a7b
    assert_equal [eval $source] 1
    assert_equal $m 7
    assert_equal $b ""
}

runtime_case {regexp.txt::Regsub with a literal quote} runtime-asserted {
    set help {a"b"}
    assert_equal [eval $source] 2
    assert_equal $help {a'b'}
}

runtime_case {regexp.txt::Expanded regexp pattern} runtime-asserted {
    set text x
    assert_equal [eval $source] 1
}

runtime_case \
    {regexp.txt::Literal expansion marker before another regsub argument} runtime-asserted {
    set replacements {}
    proc record_replacement {name index operation} {lappend ::replacements $::result}
    trace add variable result write record_replacement
    assert_equal [eval $source] 1
    trace remove variable result write record_replacement
    assert_equal $replacements {* * *}
}

runtime_case {regexp.txt::Regexp with a literal quote} runtime-asserted {
    set help {a"b}
    assert_equal [eval $source] 1
    set help abc
    assert_equal [eval $source] 0
}

runtime_case {regexp.txt::Regsub with literal replacement text in a procedure} runtime-asserted {
    eval $source
    assert_equal [replace x] {[$missing";#]}
}

runtime_case {regexp.txt::Unclosed regsub braced argument} expected-error {
    assert_error $source NONE missing\ close-brace
}

runtime_case {regexp.txt::Multiline regsub with a braced pattern} runtime-asserted {
    set text "first\nsecond"
    assert_equal [eval $source] replacement
}

runtime_case {regexp.txt::Regexp with an array argument and an end anchor} runtime-asserted {
    set string(hello) hello
    set calls {}
    proc print {value} {lappend ::calls $value}
    eval $source
    assert_equal $calls {name name name}
    assert_equal $name XYZ
} "matched\n"
