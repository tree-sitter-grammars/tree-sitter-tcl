runtime_case {namespace.txt::Comment in namespace} runtime-asserted {
    eval $source
    assert_equal [namespace exists ::ns] 1
    assert_equal [info procs ::ns::*] ""
}

runtime_case {namespace.txt::Namespace id} runtime-asserted {
    set ::var root
    namespace eval ::var {variable sub nested}
    eval $source
    assert_equal $a nested
    assert_equal $::var root
}
