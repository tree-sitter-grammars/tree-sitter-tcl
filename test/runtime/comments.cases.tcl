runtime_case {comments.txt::Comments} runtime-asserted {
    assert_equal [eval $source] ""
}

runtime_case {comments.txt::Shell launcher with a continued Tcl comment} runtime-asserted {
    eval $source
} "ready\n"

runtime_case \
    {comments.txt::Chained comment continuations stop at the first unescaped newline} \
    runtime-asserted {
    eval $source
} "visible\n"

runtime_case {comments.txt::Backslash pairs do not continue comments} runtime-asserted {
    eval $source
} "visible\nvisible\n"

runtime_case {comments.txt::Hash characters in arguments stay in words} runtime-asserted {
    eval $source
} "# text\nitem#part\n"

runtime_case {comments.txt::Comment ending with a backslash at end of file} runtime-asserted {
    assert_equal [string index $source end] \\
    assert_equal [eval $source] ""
}

runtime_case {comments.txt::Continued comment at end of file} runtime-asserted {
    assert_equal [string match "*\n" $source] 0
    assert_equal [eval $source] ""
}
