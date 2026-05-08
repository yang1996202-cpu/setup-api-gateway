#!/bin/bash
# 从 New API 迁移到 sub2api
# 用法：./migrate-newapi-to-sub2api.sh /path/to/new-api/one-api.db

set -e

NEWAPI_DB="${1:-./one-api.db}"
SUB2API_DB="${2:-postgres://sub2api:sub2api_local_dev_2025@localhost:5432/sub2api}"

if [ ! -f "$NEWAPI_DB" ]; then
  echo "错误：找不到 New API 数据库文件: $NEWAPI_DB"
  exit 1
fi

echo "读取 New API 渠道配置..."

sqlite3 "$NEWAPI_DB" "SELECT id, name, type, key, base_url, models, model_mapping, status FROM channels WHERE status = 1;" | while IFS='|' read -r id name type key base_url models model_mapping status; do

  # 提取前缀（从 model_mapping 或 models 推断）
  PREFIX=$(echo "$models" | cut -d'-' -f1 | cut -d',' -f1)

  # 生成 credentials JSON
  CREDENTIALS=$(cat <<EOF
{
  "base_url": "$base_url",
  "api_key": "$key",
  "model_mapping": $model_mapping
}
EOF
)

  echo "迁移渠道: $name"
  echo "  前缀: $PREFIX"
  echo "  模型: $models"
  echo "  credentials: $CREDENTIALS"
  echo ""

  # 这里可以输出 SQL 插入语句，或直接执行
  # psql "$SUB2API_DB" -c "INSERT INTO accounts (...) VALUES (...)"

done

echo "迁移完成！请检查生成的配置是否正确。"
