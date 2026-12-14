#!/usr/bin/env bash
# Regenerate the parser and the typed decoder from one simplified grammar.
set -euo pipefail
cd "$(dirname "$0")"
here=$PWD
base=$here/../../cpp/tree-sitter/semgrep-cpp
export NODE_PATH=$base/fyi/semgrep-grammars/src
version=$(cat ../../../libs/ocaml-tree-sitter-core/tree-sitter-version.default)
read -r _ installed _ < <(tree-sitter --version)
[[ $installed == "$version" ]] || {
  echo "Expected tree-sitter $version" >&2
  exit 1
}
generator=$(git -C ../../../libs/ocaml-tree-sitter-core rev-parse --short=7 HEAD)
[[ $(ocamlfind query -format '%v' tree-sitter.gen) == "$generator" ]] || {
  echo "Install the OCaml generator from libs/ocaml-tree-sitter-core" >&2
  exit 1
}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp grammar.js "$work"
cd "$work"
tree-sitter generate --no-bindings
mv src/grammar.json src/original.json
ocaml-tree-sitter simplify src/original.json src/grammar.json
mkdir ocaml
ocaml-tree-sitter gen cuda src/grammar.json -d ocaml
tree-sitter generate src/grammar.json --no-bindings
mkdir -p generated/tree_sitter
cp src/parser.c ocaml/lib/{CST.ml,Boilerplate.ml,Parse.mli} generated/
# Remove the generator's final blank line for git diff --check.
sed '$ { /^$/d; }' ocaml/lib/Parse.ml >generated/Parse.ml
cp src/tree_sitter/parser.h generated/tree_sitter/
# The two grammars use the same raw string tokens and scanner implementation.
sed 's/tree_sitter_cpp/tree_sitter_cuda/g' "$base/lib/scanner.c" >generated/scanner.c
sed -e 's/tree_sitter_cpp/tree_sitter_cuda/g' -e 's/create_parser_cpp/create_parser_cuda/g' \
    -e 's/for cpp/for cuda/' "$base/lib/bindings.c" >generated/bindings.c
case ${1:-} in
  --check) diff -qr -x dune "$here/generated" generated ;;
  '') cp -R generated/. "$here/generated/" ;;
  *) echo "Usage: $0 [--check]" >&2; exit 2 ;;
esac
