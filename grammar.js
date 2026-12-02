// Taken from the expr man page
const PREC = {
  unary: 150, // - + ~ !
  exp: 140, // **
  muldiv: 130, // * / %
  addsub: 120, // + -
  shift: 110, // << >>
  compare: 100, // > < >= <=
  equal_bool: 90, // == !=
  equal_string: 80, // eq ne
  contain: 70, // in ni
  and_bit: 60, // &
  xor_bit: 50, // ^
  or_bit: 40, // |
  and_logical: 30, // &&
  or_logical: 20, // ||
  ternary: 10, // x ? y : z
};

const nlTok = (op, p = 0) => alias(
  token(prec(p, seq(optional(/(?:\\\r?\n|\r?\n[ \t\r\f\v]*)+/), op))),
  op,
);
const opTok = (op, p = 0) => alias(token(prec(p, op)), op);
const nlChoice = (ops, p = 0) =>
  ops.length === 1 ? nlTok(ops[0], p) : choice(...ops.map(op => nlTok(op, p)));

const interleaved1 = (rule, delim) => seq(rule, repeat(seq(delim, rule)));

module.exports = grammar({
  name: 'tcl',

  word: $ => $.simple_word,

  externals: $ => [
    $._concat,
    $._immediate,
  ],

  inline: $ => [
    $._builtin,
    $._braced_star,
    $._terminator,
  ],

  extras: _ => [
    /[ \t\r\f\v]+/,
    token(prec(1, /\\\r?\n/)),
  ],

  rules: {
    source_file: $ => optional($._script),

    _script: $ => choice(
      seq(
        repeat1(seq(optional($._command), $._terminator)),
        optional($._command),
      ),
      $._command,
    ),

    _terminator: _ => choice(/\r?\n/, ';'),
    _nl: _ => /\r?\n([ \t\r\f\v]*\r?\n)*/,

    // An unpaired backslash continues a comment across LF or CRLF; pairs do not.
    // Allow a final backslash when the comment ends at EOF.
    comment: _ => /#([^\\\n]|\\([^\n]|\r?\n))*\\?/,

    _builtin: $ => choice(
      $._conditional,
      $.global,
      $.namespace,
      $.procedure,
      $.set,
      $.try,
      $.foreach,
      $.expr_cmd,
      $.while,
      $.catch,
      $.regexp,
      $.regsub,
    ),

    // regexp ?switches? exp string ?matchVar? ?subMatchVar subMatchVar ...?
    regexp: $ => seq(
      'regexp',
      $._word_simple, // exp
      $._concat_word, // string
      repeat($._concat_word),
    ),

    regsub: $ => seq(
      'regsub',
      repeat(seq(
        optional($.unpack),
        choice($.braced_word_simple, $._concat_word),
      )),
    ),

    while: $ => seq('while', $.expr, $._word),

    expr_cmd: $ => seq('expr', $.expr),

    foreach: $ => seq('foreach', $.arguments, $._word_simple, $._word),

    global: $ => seq('global', repeat($._concat_word)),

    namespace: $ => seq('namespace', $.word_list),

    try: $ => seq(
      'try',
      $._word,
      optional(seq(
        'on',
        'error',
        $.arguments,
        $._word,
      )),
      optional($.finally),
    ),

    finally: $=> seq('finally', $._word),

    _command: $ => choice(
      $._builtin,
      $.comment,
      $.command,
    ),

    command: $ => seq(
      field('name', $._word),
      optional(field('arguments', $.word_list)),
    ),

    word_list: $ => repeat1($._word),

    // Prefer expansion when an adjacent word follows the shared {*} token.
    unpack: $ => prec(1, seq('{*}', $._immediate)),

    _word: $ => seq(
      optional($.unpack),
      choice(
        $.braced_word,
        $._concat_word,
      ),
    ),

    // Only braces at the start of a word suppress substitutions.
    _word_simple: $ => seq(optional($.unpack), $._word_simple_content),

    _word_simple_content: $ => choice(
      $.braced_word_simple,
      seq(
        $._word_simple_part,
        repeat(seq($._concat, choice(
          $._word_simple_part,
          $._unquoted_braces,
        ))),
      ),
    ),

    _word_simple_part: $ => choice(
      $.escaped_character,
      $.command_substitution,
      $.simple_word,
      $.quoted_word,
      $.variable_substitution,
    ),

    _word_with_substitutions: $ => interleaved1(choice(
      $._word_simple_part,
      $._unquoted_braces,
    ), $._concat),

    _unquoted_braces: $ => seq('{', repeat($._word_with_substitutions), '}'),

    _concat_word: $ => interleaved1(
      choice(
        $.escaped_character,
        $.command_substitution,
        seq($.simple_word, optional($.array_index)),
        $.quoted_word,
        $.variable_substitution,
      ),
      $._concat,
    ),

    _ns_delim: _ => token.immediate('::'),

    _ident_imm: _ => token.immediate(/[a-zA-Z_][a-zA-Z0-9_]*/),
    _ident: _ => /[a-zA-Z_][a-zA-Z0-9_]*/,

    _id_immediate: $ => seq(
      optional($._ns_delim), $._ident_imm,
      repeat(seq($._ns_delim, $._ident_imm)),
    ),

    id: $ => seq(
      choice(seq('::', $._ident_imm), $._ident),
      repeat(seq($._ns_delim, $._ident_imm)),
    ),

    array_index: $ => seq(
      token.immediate('('),
      repeat(choice($._nl, $._word_with_substitutions)),
      ')',
    ),

    variable_substitution: $ => seq(
      choice(
        seq('$', alias($._id_immediate, $.id)),
        seq('$', '{', /[^}]+/, '}'),
      ),
      optional($.array_index),
    ),

    braced_word: $ => choice(
      $._braced_star,
      seq('{', optional($._script), '}'),
    ),

    // Braces nest, but quotes and substitutions are literal here.
    braced_word_simple: $ => choice(
      $._braced_star,
      seq('{', repeat(choice(
        $._braced_word_content,
        $.braced_word_simple,
      )), '}'),
    ),

    // Share the check so a following delimiter can still end a literal.
    _braced_star: $ => seq('{*}', optional($._immediate)),

    _braced_word_content: _ => token(/([^{}\\]|\\(.|\r|\n))+/),

    set: $ => seq(
      'set',
      choice(
        field('name', $.braced_word_simple),
        seq($.id, optional($.array_index)),
        seq('$', '{', /[^}]+/, '}'),
      ),
      optional($._word_simple),
    ),


    procedure: $ => seq(
      'proc',
      field('name', $._word),
      field('arguments', $.arguments),
      field('body', $._word),
    ),

    _argument_word: $ => choice($.simple_word, $.quoted_word, $.braced_word),

    argument: $ => choice(
      field('name', $.simple_word),
      seq(
        '{',
        optional($._nl),
        field('name', $.simple_word),
        optional(seq(
          optional($._nl),
          field('default', $._argument_word),
        )),
        optional($._nl),
        '}',
      ),
    ),

    arguments: $ => choice(
      seq('{', repeat(choice($.argument, $._nl)), '}'),
      $.simple_word,
    ),

    number: $ => /[+-]?[0-9]+(\.[0-9]+)?([eE][+-]?[0-9]+)?/,
    _boolean: $ => token(choice(
      '1', '0',
      /[Tt][Rr][Uu][Ee]/,
      /[Ff][Aa][Ll][Ss][Ee]/,
    )),

    _braced_expr_atom_no_brace: $ => choice(
      // As a numeric value, either integer or floating-point.
      $.number,

      // As a boolean value, using any form understood by string is boolean.
      $._boolean,

      // As a mathematical function whose arguments have any of the above
      // forms for operands, such as sin($x). See MATH FUNCTIONS below for a
      // discussion of how mathematical functions are handled.
      seq($.simple_word, '(', optional($._nl), $._expr, nlTok(')')),

      // As a Tcl command enclosed in brackets. The command will be executed
      // and its result will be used as the operand.
      $.command_substitution,

      // As a string enclosed in double-quotes. The expression parser will
      // perform backslash, variable, and command substitutions on the
      // information between the quotes, and use the resulting value as the
      // operand
      $.quoted_word,

      // As a Tcl variable, using standard $ notation. The variable's value
      // will be used as the operand.
      $.variable_substitution,
    ),

    _expr: $ => choice(
      $.unary_expr,
      $.binop_expr,
      $.ternary_expr,
      $.escaped_character,
      seq('(', optional($._nl), $._expr, nlTok(')')),
      $._braced_expr_atom_no_brace,

      // As a string enclosed in braces. The characters between the open
      // brace and matching close brace will be used as the operand without
      // any substitutions.
      $.braced_word_simple,
    ),

    expr: $ => choice(
      seq('{', optional($._nl), $._expr, optional($._nl), '}'),
      $._expr_atom_no_brace,
    ),

    _expr_atom_no_brace: $ => choice(
      $.number,
      $._boolean,
      seq($.simple_word, '(', $._single_line_expr, ')'),
      $.command_substitution,
      $.quoted_word,
      $.variable_substitution,
    ),

    _single_line_expr: $ => choice(
      $._single_line_unary_expr,
      $._single_line_binop_expr,
      $._single_line_ternary_expr,
      $.escaped_character,
      seq('(', $._single_line_expr, ')'),
      $._single_line_expr_atom_no_brace,
      $.braced_word_simple,
    ),

    _single_line_expr_atom_no_brace: $ => choice(
      $.number,
      $._boolean,
      seq($.simple_word, '(', $._single_line_expr, ')'),
      $.command_substitution,
      $.quoted_word,
      $.variable_substitution,
    ),

    _single_line_unary_expr: $ => alias(
      prec.left(PREC.unary, seq(
        choice(opTok('-'), opTok('+'), opTok('~'), opTok('!')),
        $._single_line_expr,
      )),
      $.unary_expr,
    ),

    _single_line_binop_expr: $ => alias(choice(
      prec.left(PREC.exp, seq($._single_line_expr, opTok('**'), $._single_line_expr)),
      prec.left(PREC.muldiv, seq($._single_line_expr, choice(opTok('/'), opTok('*'), opTok('%')), $._single_line_expr)),
      prec.left(PREC.addsub, seq($._single_line_expr, choice(opTok('+'), opTok('-')), $._single_line_expr)),
      prec.left(PREC.shift, seq($._single_line_expr, choice(opTok('<<'), opTok('>>')), $._single_line_expr)),
      prec.left(PREC.compare, seq($._single_line_expr, choice(opTok('>'), opTok('<'), opTok('>='), opTok('<=')), $._single_line_expr)),
      prec.left(PREC.equal_bool, seq($._single_line_expr, choice(opTok('=='), opTok('!=')), $._single_line_expr)),
      prec.left(PREC.equal_string, seq($._single_line_expr, choice(opTok('eq', 1), opTok('ne', 1)), $._single_line_expr)),
      prec.left(PREC.contain, seq($._single_line_expr, choice(opTok('in', 1), opTok('ni', 1)), $._single_line_expr)),
      prec.left(PREC.and_bit, seq($._single_line_expr, opTok('&'), $._single_line_expr)),
      prec.left(PREC.xor_bit, seq($._single_line_expr, opTok('^'), $._single_line_expr)),
      prec.left(PREC.or_bit, seq($._single_line_expr, opTok('|'), $._single_line_expr)),
      prec.left(PREC.and_logical, seq($._single_line_expr, opTok('&&'), $._single_line_expr)),
      prec.left(PREC.or_logical, seq($._single_line_expr, opTok('||'), $._single_line_expr)),
    ), $.binop_expr),

    _single_line_ternary_expr: $ => alias(
      prec.left(PREC.ternary, seq(
        $._single_line_expr,
        opTok('?'),
        $._single_line_expr,
        opTok(':'),
        $._single_line_expr,
      )),
      $.ternary_expr,
    ),

    unary_expr: $ => prec.left(PREC.unary, seq(
      choice('-', '+', '~', '!'), optional($._nl), $._expr,
    )),

    binop_expr: $ => choice(
      prec.left(PREC.exp, seq($._expr, nlTok('**'), optional($._nl), $._expr)),
      prec.left(PREC.muldiv, seq($._expr, nlChoice(['/', '*', '%']), optional($._nl), $._expr)),
      prec.left(PREC.addsub, seq($._expr, nlChoice(['+', '-']), optional($._nl), $._expr)),
      prec.left(PREC.shift, seq($._expr, nlChoice(['<<', '>>']), optional($._nl), $._expr)),
      prec.left(PREC.compare, seq($._expr, nlChoice(['>', '<', '>=', '<=']), optional($._nl), $._expr)),
      prec.left(PREC.equal_bool, seq($._expr, nlChoice(['==', '!=']), optional($._nl), $._expr)),
      prec.left(PREC.equal_string, seq($._expr, nlChoice(['eq', 'ne'], 1), optional($._nl), $._expr)),
      prec.left(PREC.contain, seq($._expr, nlChoice(['in', 'ni'], 1), optional($._nl), $._expr)),
      prec.left(PREC.and_bit, seq($._expr, nlTok('&'), optional($._nl), $._expr)),
      prec.left(PREC.xor_bit, seq($._expr, nlTok('^'), optional($._nl), $._expr)),
      prec.left(PREC.or_bit, seq($._expr, nlTok('|'), optional($._nl), $._expr)),
      prec.left(PREC.and_logical, seq($._expr, nlTok('&&'), optional($._nl), $._expr)),
      prec.left(PREC.or_logical, seq($._expr, nlTok('||'), optional($._nl), $._expr)),
    ),

    ternary_expr: $ => prec.left(PREC.ternary, seq(
      $._expr, nlTok('?'), optional($._nl), $._expr, nlTok(':'), optional($._nl), $._expr,
    )),

    elseif: $ => seq(
      'elseif',
      field('condition', $.expr),
      field('consequence', $._word),
    ),

    else: $ => seq(
      'else',
      field('consequence', $._word),
    ),

    if: $ => seq(
      'if',
      field('condition', $.expr),
      field('consequence', $._word),
      repeat(field('alternative', $.elseif)),
      optional(field('alternative', $.else)),
    ),

    _conditional: $ => choice(
      $.if,
      $.else,
      $.elseif,
    ),

    // catch script ?varName?
    catch: $ => seq(
      'catch',
      $._word,
      optional($._concat_word),
    ),

    quoted_word: $ => seq(
      '"',
      repeat(choice(
        $.variable_substitution,
        $._quoted_word_content,
        $.command_substitution,
        $.escaped_character,
        '$',
      )),
      '"',
    ),

    escaped_character: _ => /\\./,

    _quoted_word_content: _ => token(prec(-1, /[^$\\\[\]"]+/)),

    command_substitution: $ => seq('[', optional($._script), ']'),

    simple_word: _ => /[^!$\s\\\[\]{}();"]+/,
  },

});
