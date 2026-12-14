# CUDA search rules

Use `languages: [cuda]` for structural searches in `.cu` and `.cuh` files.
Opengrep selects CUDA independently of C and C++. Rules with `[generic]` or
`[regex]` can still search the same source text. Scans read source files
directly and require no CUDA toolkit or GPU.

Use `languages: [cpp, cuda]` for a rule that covers both languages. Either
order selects the CUDA grammar for the pattern and the file's own parser
for each target. A plain C++ rule never scans a `.cu` or `.cuh` file, even
with `--scan-unknown-extensions`. CUDA rules ignore `.cpp` and `.scpp`. An
explicit `-l cuda` also works with standard input. A pattern supplied with
`-e` needs an explicit language to select CUDA.

## Run a rule

From the repository root, after `make core`, run the
[explicit stream example](../../tests/rules/cuda/explicit_stream.yaml).

```sh
bin/opengrep scan --config tests/rules/cuda/explicit_stream.yaml tests/rules/cuda/explicit_stream.cu
```

```yaml
rules:
  - id: cuda-explicit-stream
    languages: [cuda]
    severity: INFO
    message: Kernel $K uses the explicit stream argument $STREAM.
    patterns:
      - pattern: $K<<<$GRID, $BLOCK, $BYTES, $STREAM>>>(...)
      - focus-metavariable: $STREAM
```

The two findings point to `stream` and the explicit `0`. A launch without a
fourth configuration argument stays clean, even when the kernel receives
`stream` as a function argument. To apply the rule to a project, replace
the last path in the command with its source directory.

## Match a launch

The configuration between `<<<` and `>>>` contains grid dimensions, block
dimensions, optional dynamic shared memory in bytes and an optional stream.
The arguments in parentheses form a separate list.

| Pattern | Matches |
| --- | --- |
| `$K<<<...>>>(...)` | Any launch, including a launch with no kernel arguments |
| `$K<<<$G, $B>>>(...)` | Exactly two configuration arguments |
| `$K<<<$G, $B, ...>>>(...)` | Two to four configuration arguments, binding the grid and block |
| `$K<<<$...CFG>>>($...ARGS)` | A launch with separate captures for both lists |
| `$K<<<$G, $B, 0, $S>>>(...)` | An explicit zero for dynamic shared memory and a fourth argument |
| `$K(...)` | An ordinary call, including a call nested in either list |

Templates, `dim3(...)` and braced dimensions can appear in launches.
The [implicit stream rule](../../tests/rules/cuda/implicit_stream.yaml)
uses `pattern-not` to exclude every launch with a fourth argument.

To constrain an expression in either list, use its own metavariable. A
`metavariable-comparison` can check a numeric bound, and `focus-metavariable`
can move the finding to the selected expression. The
[configuration examples](../../tests/rules/cuda/configuration.yaml)
show how exact arity differs from trailing ellipses. Ellipses may stand
for entire lists in patterns. A source launch requires two to four
configuration items.

## Match declarations and function bodies

Write the qualifier on the entity to which it applies. A function
attribute, a parameter qualifier and a local variable declaration select
different parts of the tree. For example, this rule searches the bodies
of kernels for block barriers, excluding calls inside ordinary device
functions.

```yaml
rules:
  - id: cuda-kernel-sync
    languages: [cuda]
    severity: INFO
    message: Kernel $K contains a block barrier.
    patterns:
      - pattern-inside: |
          __global__ void $K(...) { ... }
      - pattern: __syncthreads()
```

The [launch bounds rule](../../tests/rules/cuda/launch_bounds.yaml) binds
`$THREADS` in `__launch_bounds__($THREADS, ...)` on the kernel. The
[restricted pointer rule](../../tests/rules/cuda/restrict.yaml) requires
`__restrict__` on the parameter pointer. The [lambda rule](../../tests/rules/cuda/lambda.yaml)
checks the execution space following the capture list.

The CUDA grammar also accepts C11 atomic type specifiers and GNU
extensions used by device code. These patterns have positive and negative
fixtures in [the pattern tests](../../tests/patterns/cuda).

| Pattern | What the rule selects |
| --- | --- |
| `__global__ void $K(_Atomic(int) *$P) { ... }` | A kernel with a pointer to an atomic integer |
| `int *$P __attribute__((cleanup(drop))) = $A;` | A pointer declaration with a specific cleanup function |
| `({ load($P); })` | A GNU statement expression containing a call |
| `for (...; bool $KEEP = $TEST; ...) { ... }` | A loop that declares a Boolean in the condition |

The JSON AST retains the declared variable in a loop condition. In a
constructor initializer list, the export records each member as a
`Name` followed by its arguments.

## Write and test a rule

Start with a [rule and its adjacent source file](../../tests/rules/cuda).
Give both files the same stem. Put `// ruleid: your-rule-id` above an
expected finding and `// ok: your-rule-id` above a negative control. For a
focused match, annotate the line of the captured expression.

| Example | Technique |
| --- | --- |
| [Block barriers in kernels](../../tests/rules/cuda/kernel_barrier.yaml) | Combine `pattern-inside` with `pattern-either` to restrict calls to a kernel body. |
| [Launch bounds](../../tests/rules/cuda/launch_bounds.yaml) | Compare the first argument against a project threshold with `metavariable-comparison`. |
| [Cluster dimensions](../../tests/rules/cuda/cluster_dims.yaml) | Distinguish `__cluster_dims__()` from declarations with explicit dimensions. |
| [Alignment](../../tests/rules/cuda/alignment.yaml) | Match a struct or a pointer field and constrain an alignment value with `metavariable-regex`. |
| [Execution space](../../tests/rules/cuda/lambda.yaml) | Require a device annotation on the lambda itself. |
| [Memory spaces](../../tests/rules/cuda/memory_spaces.yaml) | Match dynamic shared arrays, constant tables and managed variables. |

Inspect the target and pattern trees, then check all annotated examples.

```sh
bin/opengrep show dump-cst cuda tests/rules/cuda/launch_arguments.cu
bin/opengrep show dump-ast --json cuda tests/rules/cuda/launch_arguments.cu
bin/opengrep show dump-pattern cuda '$K<<<$...CFG>>>($...ARGS)'
bin/opengrep --core -lang cuda -show_ast_json tests/rules/cuda/launch_arguments.cu
bin/opengrep test tests/rules/cuda
```

The generic AST represents a launch as `CudaLaunch` with a callee, a
configuration record and an argument list. The record has `grid`,
`block`, optional `shared_memory` and optional `stream` fields. The core
JSON export includes the original delimiter tokens and their byte and
line positions. In this export, an omitted field is absent. The value
`0` is an integer node. Type qualifiers appear in `TyAttributed` and
lambda annotations in `fattrs`.

The strict AST dump reports missing and skipped tokens. In particular,
macro invocations that supply their own semicolon during preprocessing
may cause missing tokens. A scan can continue past such a diagnostic.
A repaired launch does not produce a launch finding.

These rules check source structure. A barrier match identifies a call site.
It gives no evidence about which threads reach the barrier. The front end
does not expand macros, check CUDA types, or analyze taint or calls across
functions.

## Update the grammar

The CUDA grammar extends the pinned C++ grammar with CUDA productions.
Ordinary builds use the checked-in parser. To change the grammar, edit
[`tree-sitter/grammar.js`](tree-sitter/grammar.js), use the tree-sitter
version in `libs/ocaml-tree-sitter-core/tree-sitter-version.default` and
install the OCaml generator from that submodule. The script checks the
CLI version and the generator's package version against the pinned
submodule. It needs Bash, Node.js, Git, OCamlFind, `tree-sitter` and
`ocaml-tree-sitter` on `PATH`. The pinned C++ submodule already contains
its base grammars and the Opengrep extensions. Regenerate the parser
and typed decoder together, then verify the generated files.

```sh
bash languages/cuda/tree-sitter/generate.sh
bash languages/cuda/tree-sitter/generate.sh --check
```

The C++ parser retains its own lexer, grammar and external scanner. Its
raw tree and the CUDA parser's raw tree share the generated CUDA CST
decoder and the C++ converter. Keep the inherited node shapes compatible
when extending the grammar. Only the CUDA entry point interprets repaired
launches or enables CUDA source qualifiers. The scanner and binding sources
are generated from the C++ submodule with separate CUDA symbols.

After a grammar change, run `make core`, `make build-core-test`,
`./test -j 8 -s cuda` and `make core-test`. Include both CUDA and C++
controls for any change to the shared converter.
