#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Building LaTeXStudio..."
swift build -c release 2>&1

echo ""
echo "Build complete. Binary at:"
echo "  .build/release/LaTeXStudio"
