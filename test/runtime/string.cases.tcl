runtime_case {string.txt::Escaped string} runtime-asserted {
    set hi HI
    proc echo {value} {set ::seen $value}
    eval $source
    assert_equal $seen {wordHI $bye word}
}

runtime_case {string.txt::Slash in string} runtime-asserted {
    set build_dir build
    eval $source
    assert_equal $dir build/subdir
}

runtime_case {string.txt::Curly in string} runtime-asserted {
    set a VALUE
    eval $source
    assert_equal $v VALUE{b}
}

runtime_case {string.txt::Substitutions after an unquoted prefix} runtime-asserted {
    set suffix S
    set prefix P
    set observed {}
    proc record {args} {lappend ::observed $::value}
    trace add variable value write record
    eval $source
    assert_equal $observed [list prefix{S} P{x}]
    assert_equal $suffix x
}

runtime_case \
    {string.txt::Literal quote and substitution characters in a braced value} runtime-asserted {
    eval $source
    assert_equal $text {"$missing[}
}

runtime_case {string.txt::Expanded set values} runtime-asserted {
    set values [list hello]
    set observed {}
    proc record {args} {lappend ::observed $::value}
    trace add variable value write record
    eval $source
    assert_equal $observed {hello hello hello}
}

runtime_case {string.txt::Standalone expansion markers stay literal} runtime-asserted {
    assert_equal [eval $source] *
    assert_equal $value *
    assert_equal [literal] *
    assert_equal [list {*} hello] {* hello}
} "done\n"

runtime_case {string.txt::Asterisks in ordinary words and expressions} expected-error {
    assert_error $source {TCL WRONGARGS} \
        {wrong # args: should be "puts ?-nonewline? ?channelId? string"}
    assert_equal [expr {2 * 3}] 6
}

runtime_case {string.txt::Nested braces in a literal value} runtime-asserted {
    eval $source
    assert_equal $text {{a} "b}
}

runtime_case {string.txt::Escaped braces in literal values} runtime-asserted {
    eval $source
    assert_equal [binary encode hex $braces] 5c7d5c7b
    assert_equal [binary encode hex $even] 5c5c
    assert_equal [binary encode hex $odd] 5c5c5c7d
}

runtime_case {string.txt::Newlines and backslash-newlines in a literal value} runtime-asserted {
    eval $source
    assert_equal $text "first; #literal\nsecond third"
}

runtime_case {string.txt::Escaped closing brace does not close a literal value} expected-error {
    assert_error $source NONE missing\ close-brace
}

runtime_case {string.txt::Unclosed nested brace in a literal value} expected-error {
    assert_error $source NONE missing\ close-brace
}

runtime_case {string.txt::Literal dollar signs and substitutions in quoted words} runtime-asserted {
    set name NAME
    set items(first) FIRST
    set observed {}
    proc record {args} {lappend ::observed $::text}
    trace add variable text write record
    eval $source
    assert_equal $observed [list {$} {value$} {$NAME} {NAMENAME$} {FIRST$} {$NAME}]
}

runtime_case {string.txt::Unclosed braced variable in a quoted word} expected-error {
    assert_error $source NONE {missing close-brace for variable name}
}
