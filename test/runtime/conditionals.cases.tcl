runtime_case {conditionals.txt::Conditionals} runtime-asserted {
    set calls {}
    proc echo {value} {lappend ::calls $value}
    set hello 1
    eval $source
    set hello 0
    eval $source
    set reads 0
    proc condition {args} {
        incr ::reads
        set ::hello [expr {$::reads > 1}]
    }
    trace add variable hello read condition
    eval $source
    assert_equal $calls {hi bye hi}
    assert_equal $reads 2
}

runtime_case {conditionals.txt::Empty statement block} runtime-asserted {
    assert_equal [eval $source] ""
}
