#!/usr/bin/env bash
set -e
echo "  Building fledge-plugin-loc (Swift)..."
swift build -c release --quiet 2>/dev/null || swift build -c release
echo "  Build complete."
