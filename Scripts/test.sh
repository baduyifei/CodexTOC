#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
swiftc -warnings-as-errors Sources/Navigation.swift Tests/Rules.swift -o .build/rules
.build/rules
