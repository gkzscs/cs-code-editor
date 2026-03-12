#!/bin/bash

# 开发模式运行脚本

set -e

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
GO_CORE_DIR="$PROJECT_ROOT/go_core"

echo "🔧 Development mode - Building Go core..."
cd "$GO_CORE_DIR"
go build -buildmode=c-shared -o libcore.so

echo "🚀 Running Flutter app..."
cd "$PROJECT_ROOT"
flutter run -d linux