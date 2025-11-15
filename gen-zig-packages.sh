#!/usr/bin/env bash

set -xeo pipefail
TARGET_VERSION="${1:-tip}"
set -u

LOCK_FILE_DIR="$(mktemp -d)"
trap 'rm -r "$LOCK_FILE_DIR"' EXIT

curl -s -L "https://github.com/ghostty-org/ghostty/archive/refs/tags/$TARGET_VERSION.tar.gz" | tar xzf - -C "$LOCK_FILE_DIR"

python3 ./convert.py "${LOCK_FILE_DIR}/ghostty-${TARGET_VERSION}/build.zig.zon.json" > zig-packages.json

GTK4_LAYER_SHELL_ARCHIVE_URL="$(cat "${LOCK_FILE_DIR}/ghostty-${TARGET_VERSION}/pkg/gtk4-layer-shell/build.zig.zon" | grep "gtk4-layer-shell" | grep -Po "\".*\"" | tr -d '\"')"
GTK4_LAYER_SHELL_ARCHIVE_HASH="$(curl -fsSLo - "${GTK4_LAYER_SHELL_ARCHIVE_URL}" | sha256sum | cut -f1 -d" " )"

tee gtk4-layer-shell.yaml <<EOF
name: gtk4-layer-shell
buildsystem: meson
sources:
  - type: archive
    url: ${GTK4_LAYER_SHELL_ARCHIVE_URL}
    sha256: ${GTK4_LAYER_SHELL_ARCHIVE_HASH}
EOF
