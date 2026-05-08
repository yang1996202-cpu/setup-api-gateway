#!/bin/bash
# New API 一键启动脚本（macOS/Linux）
# 用法：./new-api-binary-start.sh

set -e

OS=$(uname -s)
ARCH=$(uname -m)

case "$OS" in
  Darwin)
    case "$ARCH" in
      x86_64) BINARY="new-api-darwin-amd64" ;;
      arm64)  BINARY="new-api-darwin-arm64" ;;
      *) echo "不支持的架构: $ARCH"; exit 1 ;;
    esac
    ;;
  Linux)
    case "$ARCH" in
      x86_64) BINARY="new-api-linux-amd64" ;;
      arm64)  BINARY="new-api-linux-arm64" ;;
      *) echo "不支持的架构: $ARCH"; exit 1 ;;
    esac
    ;;
  *)
    echo "不支持的操作系统: $OS"
    exit 1
    ;;
esac

REPO="Calcium-Ion/new-api"
LATEST_URL="https://api.github.com/repos/$REPO/releases/latest"

echo "正在获取最新版本..."
DOWNLOAD_URL=$(curl -s "$LATEST_URL" | grep -o '"browser_download_url": "[^"]*'$BINARY'[^"]*"' | cut -d'"' -f4)

if [ -z "$DOWNLOAD_URL" ]; then
  echo "错误：无法获取下载地址"
  exit 1
fi

echo "下载 $BINARY..."
curl -L -o new-api "$DOWNLOAD_URL"
chmod +x new-api

echo "启动 New API..."
./new-api
