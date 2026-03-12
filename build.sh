#!/bin/bash

# CS Code Editor 构建脚本
# 用于编译 Go 共享库和 Flutter 应用

set -e

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
GO_CORE_DIR="$PROJECT_ROOT/go_core"

echo "🔨 Building CS Code Editor..."
echo ""

# 1. 编译 Go 共享库
echo "📦 Building Go core library..."
cd "$GO_CORE_DIR"

# 下载依赖
go mod tidy

# 编译为共享库
go build -buildmode=c-shared -o libcore.so

echo "✅ Go core library built: libcore.so"
echo ""

# 2. 安装 Flutter 依赖
echo "📦 Installing Flutter dependencies..."
cd "$PROJECT_ROOT"
flutter pub get

echo "✅ Flutter dependencies installed"
echo ""

# 3. 构建 Flutter 应用
echo "🚀 Building Flutter application..."
flutter build linux --release

echo ""
echo "✅ Build complete!"
echo ""
echo "📍 Executable location: build/linux/x64/release/bundle/cs_code_editor"
echo ""
echo "Run with: ./build/linux/x64/release/bundle/cs_code_editor"