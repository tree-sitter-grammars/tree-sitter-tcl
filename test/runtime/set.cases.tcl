runtime_case {set.txt::Set and read a braced variable name} runtime-asserted {
    assert_equal [eval $source] bar
    assert_equal [set foo] bar
}

runtime_case \
    {set.txt::Spaces, quotes and substitution characters in braced variable names} \
    runtime-asserted {
    eval $source
    assert_equal [set {foo bar}] value
    assert_equal [set {foo $bar [error nope] "}] value
}

runtime_case {set.txt::Empty, nested and escaped braced variable names} runtime-asserted {
    eval $source
    assert_equal [set {}] empty
    assert_equal [set {a{b}c}] nested
    assert_equal [set {a\}b}] escaped
}

runtime_case {set.txt::Set and read a braced array element name} runtime-asserted {
    assert_equal [eval $source] value
    assert_equal $items(first) value
}

runtime_case {set.txt::Unclosed braced variable name} expected-error {
    assert_error $source NONE missing\ close-brace
}
