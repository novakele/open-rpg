#!/usr/bin/env bash
# Steam Deck playtest loop: pull the latest code, make sure it still parses,
# then launch the game. Run this from Desktop Mode (Konsole) on the Deck.
#
#   ./tools/playtest.sh
#
# If `godot` isn't on your PATH, point this at it once:
#   GODOT=~/Applications/godot ./tools/playtest.sh
set -euo pipefail

GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."                 # repo root, wherever the script lives
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT

# Godot 4.3 Linux build we install to if none is found (matches the version the
# project targets). SteamOS system dirs are read-only, so it lives in $HOME.
GODOT_VERSION="4.3-stable"
GODOT_ZIP="Godot_v${GODOT_VERSION}_linux.x86_64.zip"
GODOT_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${GODOT_ZIP}"
GODOT_HOME="$HOME/Applications/godot"

if ! command -v "$GODOT" >/dev/null 2>&1; then
    # Already installed to the default home spot by a previous run? Just use it.
    if [ -x "$GODOT_HOME" ]; then
        GODOT="$GODOT_HOME"
    else
        echo "!! Godot not found as '$GODOT'."
        # Prompt only when we have a terminal. Launched from Steam (Gaming Mode)
        # there's no stdin, so just auto-install.
        if [ -t 0 ]; then
            read -r -p "   Download Godot ${GODOT_VERSION} to ${GODOT_HOME}? [Y/n] " reply
            case "$reply" in
                [nN]*) echo "   Skipped. Install it (see docs/steam-deck.md) or run: GODOT=/path/to/godot $0"
                       exit 1 ;;
            esac
        fi
        command -v unzip >/dev/null 2>&1 || { echo "!! 'unzip' is required to install Godot. Install it, then retry."; exit 1; }
        dl="$(command -v curl >/dev/null 2>&1 && echo curl || echo wget)"
        mkdir -p "$HOME/Applications"
        tmp="$(mktemp -d)"; trap 'rm -f "$LOG"; rm -rf "$tmp"' EXIT
        echo "==> Downloading Godot ${GODOT_VERSION}..."
        if [ "$dl" = curl ]; then curl -fL "$GODOT_URL" -o "$tmp/$GODOT_ZIP"
        else wget -O "$tmp/$GODOT_ZIP" "$GODOT_URL"; fi
        unzip -q "$tmp/$GODOT_ZIP" -d "$tmp"
        mv "$tmp/Godot_v${GODOT_VERSION}_linux.x86_64" "$GODOT_HOME"
        chmod +x "$GODOT_HOME"
        GODOT="$GODOT_HOME"
        echo "    Installed to $GODOT_HOME"
    fi
fi

# Git LFS: large/binary art (see .gitattributes) lives in LFS. Without git-lfs,
# those files pull as tiny pointer stubs and textures break.
#
# We fetch a static binary to ~/.local/bin, NOT via pacman: SteamOS's root is
# read-only and reimaged on every OS update, so a distro package needs sudo + a
# keyring refresh and is wiped by the next update — same reason Godot installs to
# $HOME above.
LFS_VERSION="3.6.1"
export PATH="$HOME/.local/bin:$PATH"

install_lfs() {
    local a tgz url tmp
    case "$(uname -m)" in
        x86_64) a=amd64 ;; aarch64|arm64) a=arm64 ;;
        *) echo "!! No prebuilt git-lfs for $(uname -m) — install it manually."; return 1 ;;
    esac
    tgz="git-lfs-linux-${a}-v${LFS_VERSION}.tar.gz"
    url="https://github.com/git-lfs/git-lfs/releases/download/v${LFS_VERSION}/${tgz}"
    tmp="$(mktemp -d)"
    echo "==> Downloading git-lfs ${LFS_VERSION}..."
    if command -v curl >/dev/null 2>&1; then curl -fL "$url" -o "$tmp/$tgz"
    else wget -O "$tmp/$tgz" "$url"; fi || { rm -rf "$tmp"; echo "!! Download failed."; return 1; }
    mkdir -p "$HOME/.local/bin"
    tar -xzf "$tmp/$tgz" -C "$tmp" && cp "$tmp"/git-lfs-*/git-lfs "$HOME/.local/bin/git-lfs" \
        && chmod +x "$HOME/.local/bin/git-lfs" && echo "    Installed to ~/.local/bin/git-lfs" \
        || echo "!! git-lfs install failed."
    rm -rf "$tmp"
}

if ! command -v git-lfs >/dev/null 2>&1; then
    echo "!! git-lfs not found."
    if [ -t 0 ]; then
        read -r -p "   Download git-lfs ${LFS_VERSION} to ~/.local/bin? [Y/n] " reply
        case "$reply" in [nN]*) echo "   Skipped — LFS art may be missing." ;; *) install_lfs || true ;; esac
    else
        install_lfs || true                 # Gaming Mode: no stdin, auto-install
    fi
fi

if command -v git-lfs >/dev/null 2>&1; then
    git lfs install --local >/dev/null 2>&1 || true
else
    echo "!! git-lfs unavailable — LFS-tracked art would pull as broken stubs."
    [ -t 1 ] && { echo "   Install it from https://git-lfs.com into ~/.local/bin, then retry."; exit 1; }
    echo "   Launching anyway (Gaming Mode); re-run with git-lfs if art is missing."
fi

echo "==> Pulling latest..."
git pull --ff-only || {
    # In a terminal, a failed pull is worth stopping for (broken/edited clone).
    # Launched from Steam, don't block play just because the Deck is offline —
    # warn and run the version already on disk.
    if [ -t 1 ]; then
        echo "!! git pull failed. The Deck should be a clean checkout you only"
        echo "   ever pull into — don't edit here. Resolve the above and retry."
        exit 1
    fi
    echo "!! git pull failed (offline?) — launching the version already on disk."
}

# Backfill LFS content for any file that came down as a pointer (e.g. a clone
# made before git-lfs was set up). No-op when there's nothing in LFS yet.
command -v git-lfs >/dev/null 2>&1 && git lfs pull 2>/dev/null || true

# --import rebuilds the class_name cache (gitignored .godot/) AND surfaces parse
# errors. Needed on a fresh pull: skipping it gives phantom "not declared" errors.
echo "==> Checking it parses..."
"$GODOT" --headless --path . --import >"$LOG" 2>&1 || true
if grep -qE "SCRIPT ERROR|Failed to load" "$LOG"; then
    echo "!! Parse errors — NOT launching. Someone pushed broken code:"
    grep -E "SCRIPT ERROR|Failed to load" "$LOG"
    exit 1
fi
echo "    OK."

echo "==> Launching. Close the window (or Steam > Exit) to end."
exec "$GODOT" --path .
