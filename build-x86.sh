#!/bin/bash
# Builds AXe (cameroncooke/AXe) for x86_64 (Intel Macs).
#
# The official Homebrew formula ships an arm64-only binary, which doesn't run
# on Intel Macs. This script clones the repo, builds from source, and installs
# an x86_64 binary into the Homebrew Cellar.
#
# Prerequisites:
#   - Homebrew with `brew install cameroncooke/axe/axe` (for frameworks)
#   - Xcode with command-line tools
#
# Usage:
#   chmod +x build-x86.sh
#   ./build-x86.sh

set -euo pipefail

AXE_VERSION="${AXE_VERSION:-1.4.0}"
AXE_REPO="https://github.com/cameroncooke/AXe.git"
BUILD_DIR="$(mktemp -d)"
CELLAR_DIR="/usr/local/Cellar/axe/${AXE_VERSION}/libexec"

# Verify we're on Intel
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
  echo "This script is for Intel (x86_64) Macs. Detected: $ARCH"
  echo "If you're on Apple Silicon, the official Homebrew formula should work."
  exit 1
fi

# Verify axe is installed via Homebrew (we need the universal frameworks)
if [ ! -d "$CELLAR_DIR" ]; then
  echo "AXe not found in Homebrew Cellar at $CELLAR_DIR"
  echo "Install it first: brew install cameroncooke/axe/axe"
  exit 1
fi

echo "==> Cloning AXe v${AXE_VERSION}..."
git clone --depth 1 --branch "v${AXE_VERSION}" "$AXE_REPO" "$BUILD_DIR/axe" 2>&1 || \
  git clone --depth 1 "$AXE_REPO" "$BUILD_DIR/axe" 2>&1

cd "$BUILD_DIR/axe"

echo "==> Building IDB frameworks..."
AXE_CODESIGN_IDENTITY="-" bash scripts/build.sh 2>&1 | tail -5

echo "==> Building AXe executable for x86_64..."
# The build.sh already ran swift build, but it fails to copy because it
# hardcodes arm64 in the output path. The binary is at x86_64 path instead.
BINARY=".build/x86_64-apple-macosx/release/axe"

if [ ! -f "$BINARY" ]; then
  echo "Binary not found at $BINARY — running swift build directly..."
  swift build --configuration release
fi

echo "==> Installing to Homebrew Cellar..."
cp "$BINARY" "$CELLAR_DIR/axe"

# Add rpaths so the binary finds the frameworks in the Cellar layout
install_name_tool -add_rpath "@executable_path/Frameworks" "$CELLAR_DIR/axe" 2>/dev/null || true
install_name_tool -add_rpath "@loader_path/Frameworks" "$CELLAR_DIR/axe" 2>/dev/null || true

# Ad-hoc sign
codesign --force --sign - "$CELLAR_DIR/axe"

echo "==> Verifying..."
file "$CELLAR_DIR/axe"
axe --version

echo ""
echo "==> Done! AXe is now running on x86_64."
echo ""
echo "NOTE: Running 'brew upgrade axe' will overwrite this with the arm64"
echo "binary again. Re-run this script after upgrading."

# Cleanup
rm -rf "$BUILD_DIR"
