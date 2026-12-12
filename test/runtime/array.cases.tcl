runtime_case {array.txt::Set array} runtime-asserted {
    set i first
    eval $source
    assert_equal $foo(first) 1
}

runtime_case {array.txt::Set and read an array element with a literal index} runtime-asserted {
    assert_equal [eval $source] "Hello, World!"
    assert_equal $anAry(msg) "Hello, World!"
}

runtime_case {array.txt::Substitutions inside braces in array indices} runtime-asserted {
    set suffix tag
    eval $source
    assert_equal [set {a({tag})}] 1
    assert_equal [set {a({x})}] 2
    assert_equal $suffix x
}

runtime_case {array.txt::Read array elements in command arguments} runtime-asserted {
    set items(first) first
    set key first
    eval $source
    assert_equal $value first
} "first\nprefixfirstsuffix\n"
