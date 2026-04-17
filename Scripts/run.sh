#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Building LaTeXStudio..."
swift build 2>&1

echo "Launching LaTeXStudio..."
.build/debug/LaTeXStudio
