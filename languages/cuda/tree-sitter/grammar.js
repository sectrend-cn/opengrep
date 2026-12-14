// Extend the same C++ and pattern grammar that produces the C++ parser.
// Both parsers feed one typed CST decoder, so keep every C++ production.
const cpp = require('semgrep-cpp/grammar');
const { PREC } = require('tree-sitter-c/grammar');

const variableDeclarator = $ => seq(
  field('declarator', $._declarator),
  repeat($.attribute_specifier),
);

const dimensions = $ => seq(
  $._expression,
  optional(seq(',', $._expression, optional(seq(',', $._expression)))),
);

module.exports = grammar(cpp, {
  name: 'cuda',
  rules: {
    // Keep conditional directives in extras even when #endif is the last
    // token at EOF. The generic preproc_call production requires a newline.
    preproc_conditional: (_, original) => token(prec(1, original.content)),

    // The C++ base accepts _Atomic as a qualifier only.
    _type_specifier: ($, original) => choice(...original.members, $.atomic_type_specifier),
    atomic_type_specifier: $ => prec(1, seq('_Atomic', '(', $.type_descriptor, ')')),

    _expression_not_binary: ($, original) => choice(
      ...original.members,
      $.statement_expression,
    ),
    statement_expression: $ => seq('(', $.compound_statement, ')'),

    // Use the C++ condition declaration from if and while in classic for loops.
    _for_statement_body: ($, original) => {
      const [init, , separator, update] = original.content.members;
      return prec(1, seq(
        init,
        field('condition', optional(choice(
          $._expression, $.comma_expression, $.condition_declaration,
        ))),
        separator,
        update,
      ));
    },

    // Suffix attributes attach to one declarator in a comma-separated list.
    _declaration_declarator: $ => {
      const item = choice(
        seq(variableDeclarator($), optional($.gnu_asm_expression)),
        $.init_declarator,
      );
      return seq(item, repeat(seq(',', item)));
    },
    init_declarator: ($, original) => choice(...original.members.map(
      branch => seq(variableDeclarator($), ...branch.members.slice(1)),
    )),

    _declaration_modifiers: ($, original) => choice(
      ...original.members,
      $.cuda_specifier,
      $.cuda_launch_bounds,
      $.cuda_cluster_dims,
      $.cuda_max_registers,
      $.cuda_alignment_specifier,
    ),

    cuda_execution_space: _ => choice('__host__', '__device__'),

    cuda_specifier: $ => choice(
      '__global__',
      $.cuda_execution_space,
      '__shared__',
      '__constant__',
      '__managed__',
      '__local__',
      '__grid_constant__',
      '__forceinline__',
      '__noinline__',
      '__inline_hint__',
    ),

    cuda_launch_bounds: $ => seq('__launch_bounds__', '(', dimensions($), ')'),
    cuda_cluster_dims: $ => seq('__cluster_dims__', '(', optional(dimensions($)), ')'),
    cuda_max_registers: $ => seq('__maxnreg__', '(', $._expression, ')'),
    cuda_alignment_specifier: $ => seq('__align__', '(', $._expression, ')'),

    // A type alignment follows the class key, before the class identifier.
    _class_declaration: ($, original) => seq(
      repeat(choice($.attribute_specifier, $.alignas_specifier, $.cuda_alignment_specifier)),
      ...original.members.slice(1),
    ),

    lambda_expression: ($, original) => seq(
      original.members[0],
      repeat($.cuda_execution_space),
      ...original.members.slice(1),
    ),

    call_expression: ($, original) => choice(
      ...original.members,
      prec.left(PREC.CALL, seq(
        field('function', $._expression),
        field('launch_configuration', $.cuda_launch_configuration),
        field('arguments', $.argument_list),
      )),
    ),

    cuda_launch_configuration: $ => seq('<<<', choice(
      // Only a pattern can replace the whole configuration with one slot.
      $.semgrep_ellipsis,
      $.semgrep_named_ellipsis,
      $.cuda_launch_dimensions,
    ), '>>>'),

    cuda_launch_dimensions: $ => {
      const item = choice($._expression, $.initializer_list);
      return seq(
        field('grid', item), ',', field('block', item),
        optional(seq(',', field('shared_memory', item), optional(seq(',', field('stream', item))))),
      );
    },
  },
});
