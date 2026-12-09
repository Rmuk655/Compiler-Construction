#!/usr/bin/env bash
# Checks for the flex and bison warning examples:
#   flex warns "rule cannot be matched" for the shadowed rule in flex-unmatched-rules/example1.l
#       and flex-unmatched-rules/example2.l, and does not warn for the clean transpiler lexer.
#   bison reports exactly one shift/reduce conflict for bison-conflicts/sr_conflict.y,
#       exactly one reduce/reduce conflict for bison-conflicts/rr_conflict.y, and no
#       conflicts for the transpiler parser.
# (The transpiler itself is tested by transpiler/runtests.sh.)
# Usage: ./runtests.sh
set -u
root=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

pass=0
fail=0
expect() { # name condition-exit-status
    if [ "$2" -eq 0 ]; then echo "PASS $1"; pass=$((pass + 1)); else echo "FAIL $1"; fail=$((fail + 1)); fi
}

flex_out() { flex -o "$work/lex.c" "$1" 2>&1; }
bison_out() { bison -y -v -o "$work/y.c" "$1" 2>&1; }

for f in example1 example2; do
    out=$(flex_out "$root/flex-unmatched-rules/$f.l")
    [ "$(grep -c 'rule cannot be matched' <<< "$out")" -eq 1 ]
    expect "flex-unmatched-rules/$f.l warns 'rule cannot be matched' once" $?
done
out=$(flex_out "$root/transpiler/src/lexer.l")
! grep -q 'rule cannot be matched' <<< "$out"
expect "transpiler lexer has no unmatched rule" $?

out=$(bison_out "$root/bison-conflicts/sr_conflict.y")
grep -q '1 shift/reduce conflict' <<< "$out" && ! grep -q 'reduce/reduce' <<< "$out"
expect "bison-conflicts/sr_conflict.y has exactly 1 shift/reduce conflict" $?

out=$(bison_out "$root/bison-conflicts/rr_conflict.y")
grep -q '1 reduce/reduce conflict' <<< "$out" && ! grep -q 'shift/reduce' <<< "$out"
expect "bison-conflicts/rr_conflict.y has exactly 1 reduce/reduce conflict" $?

out=$(bison_out "$root/transpiler/src/parser.y")
! grep -q 'conflict' <<< "$out"
expect "transpiler parser has no conflicts" $?

echo "passed $pass, failed $fail"
[ "$fail" -eq 0 ]
