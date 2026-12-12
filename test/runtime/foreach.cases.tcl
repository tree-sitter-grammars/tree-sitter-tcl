runtime_case {foreach.txt::Foreach} runtime-asserted {
    set i outside
    set calls {}
    proc put {value} {lappend ::calls $value}
    eval $source
    assert_equal $a 5
    assert_equal $calls {outside outside outside outside outside}
}

runtime_case {foreach.txt::Expanded foreach input} runtime-asserted {
    set values [list [list alpha beta]]
    eval $source
    assert_equal $item beta
} "alpha\nbeta\n"
