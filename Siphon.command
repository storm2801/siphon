#!/usr/bin/env bash
# Siphon - double-click launcher for macOS
# Download this file, right-click -> Open (first time only), follow prompts.
set -u

if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]:-}" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"
    cd "$SCRIPT_DIR" 2>/dev/null || true
else
    SCRIPT_DIR=""
fi

clear 2>/dev/null || true

printf '\n'
printf '   ============================================\n'
printf '    S I P H O N\n'
printf '    Draw the media you want, clean.\n'
printf '   ============================================\n'
printf '\n'

if [ ! -x "$HOME/bin/siphon" ]; then
    printf '   First time here. Installing Siphon...\n\n'
    if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/install.sh" ]; then
        bash "$SCRIPT_DIR/install.sh"
    else
        curl -fsSL https://raw.githubusercontent.com/storm2801/siphon/main/install.sh | bash
    fi
    printf '\n   Press Enter to continue...'
    read -r _
    clear 2>/dev/null || true
fi

# Keep the installed binary in sync when launched from a newer checkout.
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/siphon" ] && [ -x "$HOME/bin/siphon" ]; then
    REPO_VERSION="$(grep -m1 '^VERSION=' "$SCRIPT_DIR/siphon" | cut -d'"' -f2)"
    INSTALLED_VERSION="$("$HOME/bin/siphon" --version 2>/dev/null | awk '{print $2}')"
    if [ -n "$REPO_VERSION" ] && [ "$REPO_VERSION" != "$INSTALLED_VERSION" ]; then
        printf '   Updating Siphon %s -> %s...\n\n' "${INSTALLED_VERSION:-?}" "$REPO_VERSION"
        cp "$SCRIPT_DIR/siphon" "$HOME/bin/siphon" && chmod +x "$HOME/bin/siphon"
        clear 2>/dev/null || true
    fi
fi

export PATH="$HOME/bin:$PATH"
siphon

printf '\n   Press Enter to close this window...'
read -r _
