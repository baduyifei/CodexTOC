#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
swiftc -warnings-as-errors Sources/{Navigation,Transcript,Navigator,NativeKeys}.swift Tests/Live.swift -o .build/live-probe
echo "Switch to the Codex test thread within 8 seconds. This scrolls it and returns to the end."
sleep 8
.build/live-probe --turns "${1:?expected number of prompts}"
