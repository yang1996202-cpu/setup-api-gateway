#!/bin/bash
# sub2api 一键安装脚本
# 用法：./sub2api-one-click-install.sh

set -e

if ! command -v docker &> /dev/null; then
  echo "错误：Docker 未安装"
  echo "请先安装 Docker Desktop："
  echo "  macOS: https://docs.docker.com/desktop/install/mac-install/"
  echo "  Windows: https://docs.docker.com/desktop/install/windows-install/"
  echo "  Linux: https://docs.docker.com/engine/install/"
  exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
  echo "错误：Docker Compose 未安装"
  exit 1
fi

echo "创建数据目录..."
mkdir -p data postgres_data redis_data

echo "生成 .env 配置..."
cat > .env << 'EOF'
POSTGRES_PASSWORD=sub2api_local_dev_2025
SERVER_PORT=8081
TZ=Asia/Shanghai
ADMIN_EMAIL=admin@sub2api.local
ADMIN_PASSWORD=
RUN_MODE=simple
EOF

echo "启动服务..."
docker compose -f docker-compose.local.yml up -d

echo "等待服务启动..."
sleep 5

echo "获取 admin 密码..."
ADMIN_PASSWORD=$(docker compose logs sub2api | grep "Admin password" | tail -1 | sed 's/.*Admin password: //')

echo ""
echo "======================================="
echo "sub2api 部署完成！"
echo "======================================="
echo "访问地址: http://localhost:8081"
echo "管理员邮箱: admin@sub2api.local"
echo "管理员密码: $ADMIN_PASSWORD"
echo ""
echo "下一步："
echo "1. 打开 http://localhost:8081"
echo "2. 用 admin 账户登录"
echo "3. 去 Tokens 页面生成 API key"
echo "======================================="
