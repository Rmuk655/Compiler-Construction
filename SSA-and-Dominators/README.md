# SSA, Dominators and Post Dominators

Author: Krishnan R

## Contents

| Path | What it has |
|------|-------------|
| `dominator-trees/cpp Codes/1.cpp` to `5.cpp` | five programs with branches: if / else-if / else ladder, for loop with `continue` and `break`, while loop with `&&` and an if-else, do-while with a switch, nested for loops with an early `return` |
| `dominator-trees/IR/N.ll` | unoptimised LLVM IR of each program |
| `dominator-trees/trees/N.txt` | dominator and post-dominator trees printed by `opt` |
| `dominator-trees/trees/N_cfg.pdf`, `N_dom.pdf`, `N_postdom.pdf` | CFG, dominator tree and post-dominator tree of each program |
| `dominator-trees/dominator-trees.pdf` (source `dominator-trees.tex`) | difference between dominators and post-dominators, the trees, and for every block its idom, ipdom and which blocks it dominates and post-dominates |
| `dominator-trees/run.sh` | regenerates everything in `dominator-trees/IR` and `dominator-trees/trees` |
| `notes/ssa-form.md` | what SSA is and which analyses and optimisations benefit from it |
| `notes/cytron-ssa-paper-summary.md` | 10-point summary of Cytron et al., "Efficiently Computing Static Single Assignment Form and the Control Dependence Graph" (TOPLAS 1991) |
| `notes/mem2reg.md` | what LLVM's mem2reg pass does and why it helps |
| `mem2reg-analysis/cpp Codes/1.cpp` to `5.cpp` | five programs with pointers |
| `mem2reg-analysis/IR/N_before.ll`, `N_after.ll` | IR without and with mem2reg |
| `mem2reg-analysis/mem2reg-pass-analyses.txt` | analyses requested by mem2reg (`opt -debug-pass-manager` output) |
| `mem2reg-analysis/mem2reg-report.pdf` (source `mem2reg-report.md`, `mem2reg-report.tex`) | observations: analyses mem2reg depends on, variables promoted to SSA, variables left in memory and why |

## Tools used

- Ubuntu LLVM 18.1.3 (`clang++`, `opt`)
- `c++filt` (binutils), to demangle function names in the tree output
- Graphviz `dot`, to draw the graphs as PDFs
- `pdflatex`, for `dominator-trees.pdf` and `mem2reg-report.pdf`
## Running the dominator-tree study

```bash
cd dominator-trees
./run.sh
pdflatex dominator-trees.tex
```

For each `cpp Codes/N.cpp`, `run.sh` does the following:

1. It emits IR with
   `clang++ -std=c++17 -S -emit-llvm -O0 -Xclang -disable-O0-optnone -fno-discard-value-names N.cpp -o IR/N.ll`.
   `-fno-discard-value-names` keeps block names such as `if.then` and `for.cond`, so the trees are readable.
2. It prints both trees with
   `opt -passes='print<domtree>,print<postdomtree>' -disable-output IR/N.ll`
   into `trees/N.txt`.
3. It draws the CFG and both trees with the `dot-cfg-only`, `dot-dom-only` and `dot-post-dom-only` passes and Graphviz.

## Running the mem2reg study

For each program `N.cpp` in `mem2reg-analysis/cpp Codes`:

```bash
clang++ -std=c++17 -S -emit-llvm -O0 -Xclang -disable-O0-optnone "cpp Codes/N.cpp" -o IR/N_before.ll
opt -passes=mem2reg -S IR/N_before.ll -o IR/N_after.ll
opt -passes=verify -disable-output IR/N_after.ll
opt -debug-pass-manager -passes=mem2reg -disable-output IR/N_before.ll
```

The last command lists the analyses mem2reg requests (saved in `mem2reg-pass-analyses.txt`).

## Assumptions and notes

- `-O0` alone adds the `optnone` attribute, which makes `opt` skip mem2reg. So `-Xclang -disable-O0-optnone` is used. The IR is still unoptimised.
- The dominator-tree tables list only strict relations, because every block dominates and post-dominates itself.
- LLVM adds a virtual exit node as the root of the post-dominator tree. So the last block of each function has `exit` as its immediate post-dominator.
- The dominator-tree study shows only the function with branches in each file. `main` is a single block, so its trees are trivial.
