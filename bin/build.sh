#!/usr/bin/env bash
set -e

if command -v swift &>/dev/null; then
    echo "  Building fledge-plugin-loc (Swift)..."
    swift build -c release --quiet 2>/dev/null || swift build -c release
    cp .build/release/fledge-plugin-loc bin/fledge-loc
    echo "  Build complete."
else
    echo "  Swift not found — using pre-built binary."
fi
