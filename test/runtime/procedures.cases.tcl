runtime_case {procedures.txt::Procedures} expected-error {
    set calls {}
    proc echo {value} {lappend ::calls $value}
    eval $source
    assert_equal [info args foo] {arg1 arg2}
    assert_error {foo first second} {TCL READ VARNAME} {can't read "hi": no such variable}
    assert_equal $calls hello
}
