# Lexer and hand-written LLVM IR

Compiler learning work: a Flex lexer and hand-written LLVM IR for small C and C++ programs. These were previously the separate `compiler-construction-practice` repository; its commit history is part of this repository.

| Folder | Contents | Tools |
|---|---|---|
| [`Lexer-Project/`](Lexer-Project) | Lexer for a small "pp" language (labels, keywords, data types, identifiers, numbers, strings with escapes, operators, scope brackets), with 12 test inputs and expected token streams | Flex, GCC |
| [`LLVM-IR-Project/`](LLVM-IR-Project) | C and C++ programs with the LLVM IR Clang generates for them | Clang / LLVM |

## Lexer

Build and run (`lex.yy.c` and the `lexer` binary are generated and not committed):

```bash
cd Lexer-Project
flex lexer.l && gcc lex.yy.c -o lexer
./lexer < test_cases/I1.txt
```

Run all test cases. A case passes when the lexer output equals `<name>.expected` (or `<name>_alternate.expected`), ignoring trailing blank lines:

```bash
for t in test_cases/*.txt; do
  n=$(basename "$t" .txt); out=$(./lexer < "$t")
  if [ "$out" = "$(cat test_cases/$n.expected)" ] || { [ -f test_cases/${n}_alternate.expected ] && [ "$out" = "$(cat test_cases/${n}_alternate.expected)" ]; }; then echo "PASS $n"; else echo "FAIL $n"; fi
done
```

All 12 cases pass with Flex and GCC on Ubuntu; `I3` matches its alternate expected output (the specification allows the brackets either way). The token classes are listed in [`Lexer-Project/README.txt`](Lexer-Project/README.txt).
## Hand-written LLVM IR

Generate the IR for a source file:

```bash
cd LLVM-IR-Project/language-constructs
clang -S -emit-llvm -O0 globals_locals.c -o globals_locals.ll
```

| Folder | Contents |
|---|---|
| `language-constructs/` | `globals_locals` global and local integers, `if_else` if/else, switch and loops, `function_call` function call, `int_casts` narrowing and widening casts |
| `data-structures/` | `arrays` static and `malloc`-allocated arrays, `struct` struct, `class` C++ class (source is `class.cpp`) |
| `ternary-optimization/` | `input.c` with a ternary expression; `ternary_O0.ll` and `ternary_O1.ll` are its IR at `-O0` and `-O1` |


Notes on the committed files:

- The `.ll` files were generated with Clang 17.0.6 (`globals_locals`, `if_else`, `data-structures/`) and Clang 18.1.3 (`function_call`, `int_casts`, `ternary-optimization/`), so a regeneration with another Clang differs in metadata and data layout.
- All committed `.ll` files pass `opt -passes=verify`.
- `int_casts.c` defines `uint64` as `long` and `uint32` as `int` at the top of the file; with those definitions its `main` compiles to exactly the IR in the committed `int_casts.ll` (the typedef widening is a sign extension).
- `ternary-optimization/sample.c` is a small copy-propagation and dead-code example (no IR is committed for it); it compiles with Clang.
- Every `.c` file in the project compiles with `clang -S -emit-llvm -O0`.
