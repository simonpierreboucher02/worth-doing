#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Cleaning build artifacts..."
swift package clean
rm -rf .build

echo "Clean complete."
