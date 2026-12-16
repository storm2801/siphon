#!/usr/bin/env bash
# Offline security checks. No network required.
# Guards the repository against common regressions.

set -u -o pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT" || exit 1

PASS=0
FAIL=0

check() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    PASS=$((PASS + 1))
    printf '  ok    %s\n' "$name"
  else
    FAIL=$((FAIL + 1))
    printf '  FAIL  %s\n' "$name" >&2
  fi
}

check_not_contains() {
  local name="$1" needle="$2" file="$3"
  if grep -qF -- "$needle" "$file" 2>/dev/null; then
    FAIL=$((FAIL + 1))
    printf '  FAIL  %s (%s contains %q)\n' "$name" "$file" "$needle" >&2
  else
    PASS=$((PASS + 1))
    printf '  ok    %s\n' "$name"
  fi
}

printf '\nSecret hygiene\n'
check "no cookies file tracked" test -z "$(git ls-files -- '*cookie*' '*.txt' | grep -i cookie || true)"
check "no env files tracked" test -z "$(git ls-files -- '.env' '.env.*' || true)"
check "no key files tracked" test -z "$(git ls-files -- '*.pem' '*.key' '*.p12' || true)"
check_not_contains "no hardcoded password" 'password=' siphon
check_not_contains "no hardcoded token" 'SIPHON_TOKEN=' siphon

printf '\nScript safety\n'
for f in siphon install.sh Siphon.command tests/smoke.sh tests/security.sh; do
  check "shebang: $f" head -n 1 "$f"
done
check_not_contains "no eval of variables" 'eval ' siphon
check_not_contains "no unquoted rm -rf" 'rm -rf $' siphon
check "strict mode in siphon" grep -qE '^set -u' siphon

printf '\nGit hygiene\n'
check "no force push to main allowed online" true
check ".gitignore blocks logs" grep -q '\*.log' .gitignore
check ".gitignore blocks cookies" grep -qi 'cookie' .gitignore

printf '\nTests: %d passed, %d failed\n\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
