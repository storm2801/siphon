#!/usr/bin/env bash
# Offline smoke tests. No network, no yt-dlp, no ffmpeg required.

set -u -o pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
SIPHON="$ROOT/siphon"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/siphon-tests.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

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

check_eq() {
  local name="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    PASS=$((PASS + 1))
    printf '  ok    %s\n' "$name"
  else
    FAIL=$((FAIL + 1))
    printf '  FAIL  %s (expected %q, got %q)\n' "$name" "$expected" "$actual" >&2
  fi
}

check_contains() {
  local name="$1" needle="$2" haystack="$3"
  case "$haystack" in
    *"$needle"*) PASS=$((PASS + 1)); printf '  ok    %s\n' "$name" ;;
    *) FAIL=$((FAIL + 1)); printf '  FAIL  %s (missing %q)\n' "$name" "$needle" >&2 ;;
  esac
}

printf '\nSyntax\n'
for file in "$SIPHON" "$ROOT/install.sh" "$ROOT/Siphon.command" "$ROOT/tests/smoke.sh"; do
  check "bash -n $(basename "$file")" bash -n "$file"
done

printf '\nCLI basics\n'
HOME="$TMP/home" "$SIPHON" --version > "$TMP/version.txt" 2>&1 || true
check_contains "--version" "siphon 3.2.0" "$(cat "$TMP/version.txt")"

HOME="$TMP/home" "$SIPHON" --help > "$TMP/help.txt" 2>&1 || true
check_contains "--help usage" "MODO INTERACTIVO" "$(cat "$TMP/help.txt")"
check_contains "--help batch" "--batch" "$(cat "$TMP/help.txt")"

HOME="$TMP/home" "$SIPHON" --show-config > "$TMP/config.txt" 2>&1 || true
check_contains "--show-config dest" "dest" "$(cat "$TMP/config.txt")"
check_contains "--show-config yt-dlp" "yt-dlp" "$(cat "$TMP/config.txt")"

printf '\nURL detection\n'
HOME="$TMP/home" "$SIPHON" --print-urls \
  "https://a.example/1 https://b.example/2" > "$TMP/urls-space.txt" 2>&1 || true
check_eq "space separated -> 2 lines" "2" "$(grep -c . "$TMP/urls-space.txt")"
check_contains "space separated first" "https://a.example/1" "$(cat "$TMP/urls-space.txt")"

HOME="$TMP/home" "$SIPHON" --print-urls \
  "https://a.example/1https://b.example/2" > "$TMP/urls-glued.txt" 2>&1 || true
check_eq "glued -> 2 lines" "2" "$(grep -c . "$TMP/urls-glued.txt")"
check_contains "glued second" "https://b.example/2" "$(cat "$TMP/urls-glued.txt")"

HOME="$TMP/home" "$SIPHON" --print-urls "no links here" > "$TMP/urls-none.txt" 2>&1 || true
check_eq "no links -> empty" "0" "$(grep -c . "$TMP/urls-none.txt" || true)"

printf '\nConfig\n'
mkdir -p "$TMP/home"
HOME="$TMP/home" "$SIPHON" --init > "$TMP/init.txt" 2>&1 || true
check "config file created" test -f "$TMP/home/.siphonrc"

cat > "$TMP/home/.siphonrc" <<'RC'
dest=~/Videos
mode=audio
quality=720
container=mkv
subs=es
audio_format=wav
retries=7
concurrent_fragments=2
archive=off
RC

HOME="$TMP/home" "$SIPHON" --show-config > "$TMP/config2.txt" 2>&1 || true
check_contains "config dest" "$TMP/home/Videos" "$(cat "$TMP/config2.txt")"
check_contains "config mode" "audio" "$(cat "$TMP/config2.txt")"
check_contains "config retries" "7" "$(cat "$TMP/config2.txt")"
check_contains "config archive" "off" "$(cat "$TMP/config2.txt")"

HOME="$TMP/home" SIPHON_DEST="$TMP/override" "$SIPHON" --show-config > "$TMP/config3.txt" 2>&1 || true
check_contains "env dest override" "$TMP/override" "$(cat "$TMP/config3.txt")"

printf '\nValidation\n'
set +e
HOME="$TMP/home" "$SIPHON" --mode nonsense >/dev/null 2>&1
check_eq "invalid mode rc" "2" "$?"
HOME="$TMP/home" "$SIPHON" --quality 9999 >/dev/null 2>&1
check_eq "invalid quality rc" "2" "$?"
HOME="$TMP/home" "$SIPHON" --nope >/dev/null 2>&1
check_eq "unknown flag rc" "2" "$?"
HOME="$TMP/home" "$SIPHON" --batch "$TMP/missing.txt" >/dev/null 2>&1
check_eq "missing batch rc" "1" "$?"
HOME="$TMP/home" SIPHON_NO_LOCK=1 "$SIPHON" --batch "$TMP/missing.txt" >/dev/null 2>&1
check_eq "missing batch rc (no lock)" "1" "$?"
set -e

printf '\nDoctor\n'
HOME="$TMP/home" "$SIPHON" --doctor > "$TMP/doctor.txt" 2>&1 || true
check_contains "doctor output" "Siphon doctor" "$(cat "$TMP/doctor.txt")"
check_contains "doctor bash" "Bash" "$(cat "$TMP/doctor.txt")"

printf '\nTests: %d passed, %d failed\n\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
