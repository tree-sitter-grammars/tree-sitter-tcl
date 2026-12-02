# Detailed highlight tests for Tcl literals

# Test numeric literals
set num1 42
#        ^ number

set num2 007
#        ^ number

# Test boolean literals
set flag1 true
#           ^ boolean

set flag2 false
#           ^ boolean

# Test a quoted string literal
set greeting "Hello, World!"
#             ^ string

puts "a]b [list x]"
#      ^ string
#         ^ punctuation.delimiter
#                ^ punctuation.delimiter

# Test a braced string literal
set block {"This is a braced string"}
#           ^ string

regsub -all {"} $help ' help
# ^ function
#            ^ string

set value prefix{$suffix}
#                ^ variable

set a({$suffix}) 1
#       ^ variable

set value {*}$values
#         ^ operator
#             ^ variable

set value {*}
#          ^ string

puts {*}
#     ^ string

# You can add more tests as needed, for example testing command substitution or complex expressions.

if {![regexp "\s$" $string(hello)]} {
#               ^ string
#                  ^ variable
#                          ^ variable
    puts "matched"
}

foreach name "ABC DEF XYZ" {
# <- keyword
#             ^ string
    print "name"
}

set value "$"
#          ^ string

set value "$name$"
#           ^ variable
#               ^ string
