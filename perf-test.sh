#!/usr/bin/env bash
C=${1:-10}
ITERS=${2:-100}
USERNAME=${USERNAME:-alice}
PW=${USER_PW:-password}

echo "Running Kerberos performance test with $C threads and $ITERS total requests..."

run_one() {
  local start=$(date +%s%3N)
  printf "%s\n" "$PW" | kinit ${USERNAME} >/dev/null 2>&1
  local rc=$?
  kdestroy >/dev/null 2>&1
  local end=$(date +%s%3N)
  echo "$((end - start)),$rc"
}

seq 1 $ITERS | xargs -n1 -P${C} -I{} bash -c 'run_one' 2>/dev/null

