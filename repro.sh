#!/bin/sh
# Demonstrate the bug and the fix. Exit non-zero if either expectation fails.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
WORK="$HERE/work"

run_mes() {  # run_mes <mes-srcdir> ; prints "rc=<n>" to caller via return code
  d="$1"
  GUILE_LOAD_PATH="$d/mes/module:$d/module" MES_PREFIX="$d" \
    "$d/bin/mes-m2" -c '(error "boom" 42)' >/tmp/mesout 2>&1 || true
  return $?
}

echo "### stock mes-m2: an unhandled Scheme error"
set +e
GUILE_LOAD_PATH="$WORK/mes-stock/mes/module:$WORK/mes-stock/module" \
  MES_PREFIX="$WORK/mes-stock" \
  "$WORK/mes-stock/bin/mes-m2" -c '(error "boom" 42)'
STOCK=$?
set -e
echo "--> exit status $STOCK"
echo

echo "### patched mes-m2: the same unhandled error"
set +e
GUILE_LOAD_PATH="$WORK/mes-fixed/mes/module:$WORK/mes-fixed/module" \
  MES_PREFIX="$WORK/mes-fixed" \
  "$WORK/mes-fixed/bin/mes-m2" -c '(error "boom" 42)'
FIXED=$?
set -e
echo "--> exit status $FIXED"
echo

# 128+signal: SIGSEGV=139, SIGABRT=134
fail=0
if [ "$STOCK" -eq 139 ]; then
  echo "PASS: stock mes-m2 dies with SIGSEGV (139) — the bug"
else
  echo "UNEXPECTED: stock exit $STOCK (expected 139 SIGSEGV)"; fail=1
fi
if [ "$FIXED" -eq 134 ]; then
  echo "PASS: patched mes-m2 dies with SIGABRT (134) — correct abort()"
else
  echo "UNEXPECTED: patched exit $FIXED (expected 134 SIGABRT)"; fail=1
fi
exit $fail
