# setup-api-gateway

搭建多供应商 LLM API 聚合网关（New API / sub2api），统一接入 Claude Code、Cursor、VS Code 等编程工具。

## 概述

把多个 LLM API（Claude、GPT、DeepSeek、GLM 等）聚合成一个统一的 OpenAI 兼容接口。

- 一个 base_url + 一个 api_key 走天下
- 通过模型名前缀自动路由到不同供应商
- AI 自动完成下载、配置、启动、批量添加供应商

**不解决**：帮你买 key、绕过付费、100% 稳定性保证。

## 决策树

```
你的场景？
├── "我自己用"
│   └── New API（单二进制，双击运行）
├── "已在用 New API，想升级"
│   └── sub2api（一键迁移所有渠道）
└── "想对外卖服务"
    └── sub2api（Docker Compose）
```

| 维度 | New API | sub2api |
|------|---------|---------|
| 数据库 | SQLite | PostgreSQL + Redis |
| 部署 | 单二进制 | Docker Compose |
| 用户管理 | 极简 | 完整 |
| 计费 | 基础 | 套餐/订阅/余额 |
| 前端配 header | UI 直接填 | 需改数据库 |

## 快速部署

### New API（5 分钟）

```bash
# macOS
brew install new-api  # 或下载 release 二进制直接运行

# 启动后访问 http://localhost:3000
# 默认账号 root / 123456
```

### sub2api（10 分钟）

**Step 1: 检查 Docker**

```bash
docker --version
```

没装？去 [Docker Desktop 官网](https://www.docker.com/products/docker-desktop) 下载安装。

**Step 2: 准备环境**

```bash
# 复制 .env 模板
cp examples/sub2api-env.example .env
```

打开 `.env` 修改：
- `SERVER_PORT=8081`（如果被占用换一个）
- `POSTGRES_PASSWORD=你的强密码`
- `RUN_MODE=simple`（自用）或 `standard`（商用需计费）

**Step 3: 启动**

```bash
# 创建数据目录（避免 Docker 以 root 创建导致权限问题）
mkdir -p data postgres_data redis_data

# 启动
docker compose -f docker-compose.local.yml up -d
```

**Step 4: 获取 admin 密码**

```bash
docker compose logs sub2api | grep "Admin password"
```

输出示例：`Admin password: abc123xyz`。

**Step 5: 登录后台**

打开 `http://localhost:8081`，用 `admin@sub2api.local` + 日志中的密码登录。

sub2api 默认关闭用户注册，只能用 admin 账户登录。

**Step 6: 批量添加供应商**

和 New API 一样，把清单扔给 AI。格式：

```
供应商名称：AIGCDesk
Base URL：https://api.aigcdesk.com
API Key：sk-xxx
模型列表：gpt-4o, claude-sonnet-4-6, glm-5
前缀：aigc-
特殊要求：无
```

AI 自动生成 credentials JSON 并写入数据库。

**Step 7: 生成 API Key**

后台 → Tokens → 新建 → 选择分组 → 生成 key。

用户用这个 key 调用你的网关，格式和 OpenAI 完全一样。

**关键**：`.env` 中 `RUN_MODE=simple` 跳过计费检查。如果报错 "Insufficient account balance"，检查此项。

## 批量添加供应商

把清单扔给 AI，格式：

```
供应商名称：AIGCDesk
Base URL：https://api.aigcdesk.com
API Key：sk-xxx
模型列表：gpt-4o, claude-sonnet-4-6, glm-5
前缀：aigc-
特殊要求：无
```

AI 自动生成 model_mapping 并写入数据库。你刷新浏览器确认即可。

## 模型前缀方案（必做）

多个供应商都有 `glm-5` 时，必须加前缀区分：

```json
{
  "xc-glm-5": "glm-5",
  "gui-glm-5": "glm-5"
}
```

请求时用 `xc-glm-5`，网关路由到对应供应商。行业通行做法。

## 踩坑索引

详见 [PITFALLS.md](PITFALLS.md)。核心坑：

| # | 坑 | 一句话 |
|---|----|--------|
| 1 | sub2api 空 model_mapping | 空 = 支持所有模型，路由混乱 |
| 2 | 模型名特殊字符 | New API Web 表单保存失败，直接操作 SQLite |
| 3 | kimi User-Agent + 调度缓存 | 配置了 user_agent 仍 403，查 Redis 缓存过滤字段 |
| 4 | pnpm 10 构建失败 | 默认忽略 postinstall 脚本，需 `.npmrc` |
| 5 | go:embed 页面空白 | 编译前必须先 build 前端 |
| 6 | RUN_MODE=standard 余额不足 | 自用改 `simple`，商用才用 `standard` |
| 7 | 供应商侧限制 | codesome 旧 key 的 "Claude Code only" 无法通过网关绕过 |

## 故障排查模板

用户遇到问题，复制给 AI：

```
系统：（New API / sub2api）
症状：（如 403、400、网页空白）
模型名：（如 xc-glm-5）
供应商：（如星程）
```

AI 读取 PITFALLS.md 排查。

## 商业化

**最小验证**：本地跑通 → ngrok 暴露 → 朋友圈发试用 → 微信收款手动服务 → 5 个付费用户后再买服务器。

**风险**：确认上游允许二次分发；某些供应商限定"仅限编程工具使用"。

---

## 版本历史

- v0.2.0: 精简 SKILL.md，踩坑详情移入 PITFALLS.md，兼容弱模型
- v0.1.0: 初始版本
