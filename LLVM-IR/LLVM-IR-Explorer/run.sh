#!/bin/bash
LLVM_BIN=${LLVM_BIN:-$HOME/llvm-project/build/bin}
if [ -x "$LLVM_BIN/clang" ]; then
    CC=$LLVM_BIN/clang; CXX=$LLVM_BIN/clang++
else
    CC=clang-17; CXX=clang++-17
fi
set -e
cd "$(dirname "$0")"

for f in language-constructs/variables language-constructs/conditionals_loops language-constructs/functions language-constructs/casts; do
    $CC -S -emit-llvm -O0 -o $f.ll $f.c
done

for f in data-structures/array data-structures/struct data-structures/union; do
    $CC -S -emit-llvm -O0 -o $f.ll $f.c
done
for f in data-structures/vector data-structures/class; do
    $CXX -S -emit-llvm -O0 -o $f.ll $f.cpp
done

$CC -S -emit-llvm -O0 -o floating-point/float.ll floating-point/float.c
echo "done"