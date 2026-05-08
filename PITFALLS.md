# 踩坑详情

AI 排查时参考。按类别分组。

---

## 模型映射

### 坑 1：sub2api 空 model_mapping = 支持所有模型

**现象**：请求随机返回 400 "Model does not exist"，或被路由到错误供应商。

**根因**：sub2api 的 `IsModelSupported()` 逻辑：

```go
func (a *Account) IsModelSupported(requestedModel string) bool {
    mapping := a.GetModelMapping()
    if len(mapping) == 0 {
        return true  // 空 mapping = 支持所有模型！
    }
    _, ok := mapping[requestedModel]
    return ok
}
```

**解决**：给每个账户配置 model_mapping：

```json
{
  "model_mapping": {
    "xc-glm-5": "glm-5"
  }
}
```

### 坑 2：模型名含特殊字符导致保存失败

**现象**：New API Web 表单点击保存无反应。

**根因**：模型名含 `/` 等特殊字符，前端校验或后端解析有 bug。

**解决**：直接操作 SQLite：

```bash
docker exec new-api sqlite3 /data/one-api.db

INSERT INTO channels (name, type, key, base_url, models, model_mapping, status)
VALUES ('供应商A', 1, 'sk-xxxx', 'https://api.example.com',
        'model-a,model-b', '{"前缀-model-a": "model-a"}', 1);
```

### 坑 3：New API 与 sub2api 的 model_mapping 格式不同

| 系统 | 字段位置 |
|------|----------|
| New API | `channels.model_mapping` |
| sub2api | `accounts.credentials` 内嵌 JSON |

迁移时需转换格式，不能直接复制。

### 坑 4：忘记给模型加前缀

多个供应商都有 `glm-5`，请求时不加前缀（如 `xc-glm-5`）会导致路由混乱。前缀是必选项。

---

## 供应商特殊处理

### 坑 5：kimi User-Agent + 调度缓存

**现象**：配置了 user_agent 仍返回 403 "Coding Agents only"。

**根因**：sub2api 的 Redis 缓存使用 `filterSchedulerExtra` 精简 Account 对象，只保留白名单字段。如果 `extra` 里的 `"openai_responses_supported": false` 被过滤掉，调度器默认走 `/v1/responses` 路径，而这条路径不应用 user_agent。

**排查**：查 `ops_error_logs`：

```sql
SELECT upstream_endpoint, upstream_error_message
FROM ops_error_logs
WHERE account_id = ?
ORDER BY created_at DESC LIMIT 1;
```

如果 `upstream_endpoint` 是 `/v1/responses` 而非 `/v1/chat/completions`，说明缓存 bug。

**解决**：在 `backend/internal/repository/scheduler_cache.go` 的 `filterSchedulerExtra` 白名单中加入 `"openai_responses_supported"`。

**临时修复**：手动改 Redis：

```bash
docker exec sub2api-redis redis-cli SET 'sched:meta:7' '{..."Extra":{"openai_responses_supported":false}...}'
```

### 坑 6：codesome 旧 key 的客户端限制

**现象**：返回 403 "This group is restricted to Claude Code clients"。

**根因**：codesome 后端强制校验客户端身份，不是 User-Agent 能绕过的。这是供应商业务策略。

**解决**：购买新的 codesome key（如 `sk-e20a...`），新 key 无此限制。

### 坑 7：星程图像模型 422

**现象**：调用 glm-image 返回 422。

**根因**：New API 自动附加 `max_tokens=0`，图像模型不接受。

**New API 解决**：渠道 param_override 填 `{"max_tokens": null}`。

**sub2api**：自动处理，无需配置。

---

## 构建与部署

### 坑 8：pnpm 10 忽略 build scripts

**现象**：Docker 构建前端报错 `Ignored build scripts: esbuild@0.21.5`。

**根因**：pnpm 10 默认忽略 postinstall 脚本。

**解决**：

```bash
echo "ignore-build-scripts=false" > .npmrc
pnpm install --frozen-lockfile
```

### 坑 9：替换后端二进制后页面空白

**现象**：重新编译 sub2api 后网页空白。

**根因**：Go 的 `//go:embed` 编译时嵌入 `backend/internal/web/dist`，如果 dist 为空则前端缺失。

**解决**：先 `pnpm run build`，再编译后端。

### 坑 10：端口冲突

**现象**：`docker compose up` 报错 `Bind for 0.0.0.0:8080 failed: port is already allocated`。

**解决**：`.env` 里改 `SERVER_PORT=8081`。

### 坑 11：RUN_MODE 导致余额不足

**现象**：调用 API 返回 `Insufficient account balance`。

**根因**：`.env` 默认 `RUN_MODE=standard`，要求用户有余额。

**解决**：自用改 `RUN_MODE=simple`，跳过计费检查。

### 坑 12：sub2api 默认关闭注册

**现象**：访问页面提示"注册已禁用"。

**根因**：默认单管理员模式，只有 admin 账户。

**解决**：查看容器日志获取 admin 密码，用 `admin@sub2api.local` 登录。
