runtime_case {expr.txt::Expr 'in'} runtime-asserted {
    set foo basic
    eval $source
    assert_equal [expr {$foo in {"basic"}}] 1
    assert_equal [expr {{foo} in {basic}}] 0
}

runtime_case {expr.txt::Expr eq and &&} runtime-asserted {
    set var sec
    set bar 1
    assert_equal [eval $source] 1
    set bar 0
    assert_equal [eval $source] 0
}
