runtime_case {eof.txt::Final simple word without a newline} runtime-asserted {
    assert_equal [string match "*\n" $source] 0
    eval $source
} "a\n"

runtime_case {eof.txt::Final quoted word without a newline} runtime-asserted {
    assert_equal [string match "*\n" $source] 0
    eval $source
} "a\n"

runtime_case {eof.txt::Final command substitution without a newline} runtime-asserted {
    proc a {} {return substituted}
    assert_equal [string match "*\n" $source] 0
    eval $source
} "substituted\n"

runtime_case {eof.txt::Final braced word without a newline} runtime-asserted {
    assert_equal [string match "*\n" $source] 0
    eval $source
} "a\n"

runtime_case {eof.txt::Final number without a newline} runtime-asserted {
    assert_equal [string match "*\n" $source] 0
    eval $source
    assert_equal $x 1
}

runtime_case {eof.txt::Multiple commands without a final newline} runtime-asserted {
    assert_equal [string match "*\n" $source] 0
    eval $source
    assert_equal $x 1
} "1\n"

runtime_case {eof.txt::Final comment without a newline} runtime-asserted {
    assert_equal [string match "*\n" $source] 0
    eval $source
    assert_equal $x 1
}

runtime_case {eof.txt::Unclosed quote at end of file} expected-error {
    assert_error $source NONE {missing "}
}

runtime_case {eof.txt::Unclosed brace at end of file} expected-error {
    assert_error $source NONE missing\ close-brace
}

runtime_case {eof.txt::Unclosed command substitution at end of file} expected-error {
    assert_error $source NONE missing\ close-bracket
}
