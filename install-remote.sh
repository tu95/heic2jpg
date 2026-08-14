#!/bin/bash
# One-shot remote installer: clone the repo from GitHub and install the
# HEIC→JPG right-click service on this Mac.
#
#   curl -fsSL https://raw.githubusercontent.com/tu95/heic2jpg/main/install-remote.sh | bash
#
# Requires: git + Xcode Command Line Tools (swiftc) on the target machine.
set -euo pipefail

REPO_URL="${1:-https://github.com/tu95/heic2jpg.git}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> Cloning $REPO_URL"
git clone --depth 1 "$REPO_URL" "$TMP/heic2jpg"

echo "==> Building & installing"
cd "$TMP/heic2jpg"
./install.sh
