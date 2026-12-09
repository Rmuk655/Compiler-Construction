# LLVM IR Explorer

Small C/C++ programs and the LLVM IR that Clang 17.0.6 (built from source) generates for them, used to study how language constructs lower to IR.

| Dir | Covers |
|-----|--------|
| `language-constructs/` | IR study: globals/locals, conditionals and loops, functions, integer casts (`fptosi`, `sext`, `trunc`) |
| `data-structures/` | data structures: arrays, struct, class, `std::vector`, union, struct vs class |
| `floating-point/` | floating-point types, operations and casts |

Run `./run.sh` to regenerate every output. `Report.pdf` is the report.
