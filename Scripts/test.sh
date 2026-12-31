#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
swiftc -warnings-as-errors Sources/Navigation.swift Tests/Rules.swift -o .build/rules
.build/rules
swiftc -warnings-as-errors Sources/Navigation.swift Sources/NativeKeys.swift Tests/Native.swift -o .build/native-checks
.build/native-checks
