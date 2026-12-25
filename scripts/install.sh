#!/bin/sh
set -eu

REPO_URL="${REPO_URL:-https://github.com/mahin273/dux-shell.git}"
BRANCH="${BRANCH:-master}"
INSTALL_DIR="${INSTALL_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/dux-shell}"
PREFIX="${PREFIX:-/usr/local}"
SKIP_INSTALL="${SKIP_INSTALL:-0}"

need_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "Missing required command: $1" >&2
        exit 1
    fi
}

has_runtime() {
    command -v ldconfig >/dev/null 2>&1 && ldconfig -p 2>/dev/null | grep -qE 'libdux-qt-(runtime|base)\.so\.0'
}

need_cmd git
need_cmd make
need_cmd go

if [ "${QTRUNTIME:-}" = "1" ] || { [ -z "${QTRUNTIME:-}" ] && ! has_runtime; }; then
    need_cmd cmake
    need_cmd ninja
fi

if [ -d "$INSTALL_DIR/.git" ]; then
    echo "Updating existing checkout in $INSTALL_DIR..."
    git -C "$INSTALL_DIR" fetch origin "$BRANCH"
    git -C "$INSTALL_DIR" checkout "$BRANCH"
    git -C "$INSTALL_DIR" pull --ff-only origin "$BRANCH"
    git -C "$INSTALL_DIR" submodule update --init --recursive
else
    if [ -e "$INSTALL_DIR" ]; then
        echo "Refusing to overwrite non-git path: $INSTALL_DIR" >&2
        echo "Set INSTALL_DIR to a different path and retry." >&2
        exit 1
    fi
    echo "Cloning $REPO_URL ($BRANCH) into $INSTALL_DIR..."
    mkdir -p "$(dirname "$INSTALL_DIR")"
    git clone --branch "$BRANCH" --recurse-submodules "$REPO_URL" "$INSTALL_DIR"
fi

echo "Building dms..."
make -C "$INSTALL_DIR"

if [ "$SKIP_INSTALL" = "1" ]; then
    echo "Build complete. Binary: $INSTALL_DIR/core/bin/dms"
    exit 0
fi

echo "Installing to $PREFIX..."
polkit_dir="/etc/polkit-1/rules.d"
if [ "$PREFIX" = "/usr" ]; then
    polkit_dir="/usr/share/polkit-1/rules.d"
fi
if [ "$(id -u)" -eq 0 ] || { [ -w "$PREFIX" ] && [ -w "$polkit_dir" ]; }; then
    make -C "$INSTALL_DIR" PREFIX="$PREFIX" install
elif command -v sudo >/dev/null 2>&1; then
    sudo make -C "$INSTALL_DIR" PREFIX="$PREFIX" install
else
    echo "Cannot write to $PREFIX or $polkit_dir and sudo is not installed." >&2
    exit 1
fi

echo "Done! Start the shell with: dms run"
