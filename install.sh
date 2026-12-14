#!/usr/bin/env bash
# ==============================================================================
#  Siphon installer — macOS and Linux
#
#  Local:   bash install.sh [--yes]
#  Remote:  curl -fsSL https://raw.githubusercontent.com/storm2801/siphon/main/install.sh | bash
#  Uninstall: bash install.sh --uninstall
# ==============================================================================

set -u -o pipefail

VERSION="3.0.0"
RAW_BASE="https://raw.githubusercontent.com/storm2801/siphon/main"
REPO_URL="https://github.com/storm2801/siphon"
BIN_DIR="${SIPHON_INSTALL_DIR:-$HOME/bin}"
case "$BIN_DIR" in
  /*) ;;
  *) BIN_DIR="$PWD/$BIN_DIR" ;;
esac
TARGET="$BIN_DIR/siphon"
ASSUME_YES=0
UNINSTALL=0

usage() {
  cat <<EOF
siphon installer ${VERSION}

Usage:
  bash install.sh [--yes] [--dir DIR]
  bash install.sh --uninstall

Options:
  -y, --yes        Do not ask before installing dependencies
  --dir DIR        Install the siphon binary in DIR (default: ~/bin)
  --uninstall      Remove the binary and the PATH block
  -h, --help       Show this help

Environment:
  SIPHON_INSTALL_DIR   Same as --dir
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -y|--yes) ASSUME_YES=1; shift ;;
    --dir)
      [ $# -ge 2 ] || { printf 'Missing value for --dir\n' >&2; exit 2; }
      BIN_DIR="$2"
      case "$BIN_DIR" in
        /*) ;;
        *) BIN_DIR="$PWD/$BIN_DIR" ;;
      esac
      TARGET="$BIN_DIR/siphon"
      shift 2
      ;;
    --uninstall) UNINSTALL=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
done

case "$(uname -s 2>/dev/null)" in
  Darwin*) OS="macos" ;;
  Linux*)  OS="linux" ;;
  *)       OS="unknown" ;;
esac

C_RESET=$'\033[0m'
C_BOLD=$'\033[1m'
C_BLUE=$'\033[38;5;33m'
C_GREY=$'\033[38;5;245m'
C_GREEN=$'\033[32m'
C_RED=$'\033[31m'
C_YELLOW=$'\033[33m'

ok()   { printf '  %s[OK]%s   %s\n' "$C_GREEN" "$C_RESET" "$1"; }
err()  { printf '  %s[ERR]%s  %s\n' "$C_RED" "$C_RESET" "$1" >&2; }
info() { printf '  %s[..]%s   %s\n' "$C_GREY" "$C_RESET" "$1"; }
warn() { printf '  %s[!]%s    %s\n' "$C_YELLOW" "$C_RESET" "$1" >&2; }

choose_rc() {
  if [ -n "${SHELL_RC:-}" ]; then
    printf '%s' "$SHELL_RC"
    return 0
  fi
  case "${SHELL:-}" in
    */zsh) [ -f "$HOME/.zshrc" ] && { printf '%s' "$HOME/.zshrc"; return 0; } ;;
    */bash) [ -f "$HOME/.bashrc" ] && { printf '%s' "$HOME/.bashrc"; return 0; } ;;
  esac
  if [ -f "$HOME/.zshrc" ]; then
    printf '%s' "$HOME/.zshrc"
  elif [ -f "$HOME/.bashrc" ]; then
    printf '%s' "$HOME/.bashrc"
  elif [ -f "$HOME/.profile" ]; then
    printf '%s' "$HOME/.profile"
  else
    printf '%s' "$HOME/.profile"
  fi
}

SHELL_RC=$(choose_rc)

remove_path_block() {
  local rc_file="$1" tmp
  [ -f "$rc_file" ] || return 0
  tmp="$(mktemp "${TMPDIR:-/tmp}/siphon.rc.XXXXXX")" || return 1
  awk '
    /^# siphon$/ { skip = 1; next }
    skip && /^export PATH="\$HOME\/bin:\$PATH"$/ { skip = 0; next }
    skip && /^export PATH=".*:\$PATH"$/ { skip = 0; next }
    { print }
  ' "$rc_file" > "$tmp"
  if ! cmp -s "$tmp" "$rc_file"; then
    cp "$tmp" "$rc_file" 2>/dev/null || { rm -f "$tmp"; return 1; }
  fi
  rm -f "$tmp"
  return 0
}

if [ "$UNINSTALL" = "1" ]; then
  printf '\n  %s%ssiphon%s  %s— uninstaller%s\n\n' \
    "$C_BOLD" "$C_BLUE" "$C_RESET" "$C_GREY" "$C_RESET"
  if [ -f "$TARGET" ]; then
    rm -f "$TARGET" && ok "Removed $TARGET"
  else
    info "Not installed at $TARGET"
  fi
  if remove_path_block "$SHELL_RC"; then
    info "Cleaned PATH block in $SHELL_RC"
  fi
  info "Config kept at ~/.siphonrc (delete it manually if you want)."
  info "Downloads and logs were not touched."
  printf '\n'
  exit 0
fi

printf '\n  %s%ssiphon%s  %s— installer v%s%s\n\n' \
  "$C_BOLD" "$C_BLUE" "$C_RESET" "$C_GREY" "$VERSION" "$C_RESET"

info "System: $OS"
info "Binary: $TARGET"
info "Shell rc: $SHELL_RC"

# ---------------------------------------------------------------- dependencies --
printf '\n  Checking dependencies…\n'
MISSING=0
for dep in yt-dlp ffmpeg; do
  if command -v "$dep" >/dev/null 2>&1; then
    ok "$dep"
  else
    warn "$dep is not installed"
    MISSING=1
  fi
done

install_deps() {
  local answer
  if [ "$ASSUME_YES" != "1" ]; then
    if [ -t 0 ]; then
      printf '\n  Install missing dependencies now? [Y/n] '
      read -r answer || answer="n"
    elif [ -r /dev/tty ]; then
      printf '\n  Install missing dependencies now? [Y/n] ' > /dev/tty
      read -r answer < /dev/tty || answer="n"
    else
      err "Missing dependencies and no terminal for confirmation."
      printf '  Re-run with --yes or install them manually.\n'
      return 1
    fi
    case "$answer" in
      [nN]*) return 1 ;;
    esac
  fi

  case "$OS" in
    macos)
      if ! command -v brew >/dev/null 2>&1; then
        err "Homebrew is not installed."
        printf '\n  Install Homebrew first:\n'
        printf '    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"\n\n'
        return 1
      fi
      brew install yt-dlp ffmpeg
      ;;
    linux)
      if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y yt-dlp ffmpeg
      elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y yt-dlp ffmpeg
      elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --noconfirm yt-dlp ffmpeg
      elif command -v zypper >/dev/null 2>&1; then
        sudo zypper install -y yt-dlp ffmpeg
      else
        err "No supported package manager found."
        printf '  Install yt-dlp and ffmpeg manually, then re-run this installer.\n'
        return 1
      fi
      ;;
    *)
      err "Unsupported operating system."
      return 1
      ;;
  esac
}

if [ "$MISSING" = "1" ]; then
  if ! install_deps; then
    printf '\n  Install yt-dlp and ffmpeg, then run this installer again.\n\n'
    exit 1
  fi
fi

for dep in yt-dlp ffmpeg; do
  command -v "$dep" >/dev/null 2>&1 || { err "$dep still not available in PATH"; exit 1; }
done

# ---------------------------------------------------------------------- source --
SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]:-}" ]; then
  SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)
fi

SOURCE=""
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/siphon" ]; then
  SOURCE="$SCRIPT_DIR/siphon"
fi

printf '\n  Installing siphon…\n'
mkdir -p "$BIN_DIR" 2>/dev/null || { err "Cannot create $BIN_DIR"; exit 1; }
[ -w "$BIN_DIR" ] || { err "No write permission on $BIN_DIR"; exit 1; }

TMP_BIN="$(mktemp "$BIN_DIR/.siphon.XXXXXX")" || { err "Cannot create temporary file"; exit 1; }
cleanup() { rm -f "$TMP_BIN" 2>/dev/null || true; }
trap cleanup EXIT INT TERM

if [ -n "$SOURCE" ]; then
  cp "$SOURCE" "$TMP_BIN" || { err "Cannot copy $SOURCE"; exit 1; }
  info "Source: local repository"
else
  command -v curl >/dev/null 2>&1 || { err "curl is required for remote install"; exit 1; }
  if ! curl -fsSL --retry 3 --retry-delay 2 --max-time 60 "$RAW_BASE/siphon" -o "$TMP_BIN"; then
    err "Download failed: $RAW_BASE/siphon"
    exit 1
  fi
  info "Source: $REPO_URL"
fi

if ! bash -n "$TMP_BIN" 2>/dev/null; then
  err "Downloaded file is not a valid bash script. Aborting."
  exit 1
fi
if ! grep -q '^#!.*bash' < <(head -n 1 "$TMP_BIN"); then
  err "Downloaded file has an invalid shebang. Aborting."
  exit 1
fi

chmod 755 "$TMP_BIN"
mv -f "$TMP_BIN" "$TARGET" || { err "Cannot install to $TARGET"; exit 1; }
if ! "$TARGET" --version >/dev/null 2>&1; then
  err "Installed binary failed its self-check. Removing it."
  rm -f "$TARGET"
  exit 1
fi
ok "$TARGET ($("$TARGET" --version 2>/dev/null))"

# ------------------------------------------------------------------------ PATH --
printf '\n  Configuring PATH in %s…\n' "$SHELL_RC"
touch "$SHELL_RC" 2>/dev/null || { err "Cannot write $SHELL_RC"; exit 1; }

case ":$PATH:" in
  *":$BIN_DIR:"*) ok "$BIN_DIR is already in PATH" ;;
  *)
    if grep -qF '# siphon' "$SHELL_RC" 2>/dev/null; then
      info "PATH block already present"
    else
      {
        printf '\n# siphon\n'
        printf 'export PATH="%s:$PATH"\n' "$BIN_DIR"
      } >> "$SHELL_RC"
      ok "Added $BIN_DIR to PATH in $SHELL_RC"
    fi
    ;;
esac

printf '\n  %sDone.%s\n\n' "$C_GREEN" "$C_RESET"
printf '  Open a new terminal, or run:\n'
printf '    source %s\n\n' "$SHELL_RC"
printf '  Then start downloading:\n'
printf '    siphon\n'
printf '    siphon --doctor\n\n'
printf '  Heavy playlists (resume + retries):\n'
printf '    siphon --batch urls.txt -y --quality 1080\n\n'
