# 故障排查

## 场景：某个模型调用失败

我调用模型 `___` 时返回错误：`___`

我的网关是（New API / sub2api），供应商是 ___。

请帮我排查：
1. 检查数据库里的渠道/账户配置是否正确
2. 检查 model_mapping 是否包含该模型
3. 用 curl 直接测试上游供应商是否正常
4. 通过网关测试是否正常
5. 给出修复方案

---

## 场景：kimi 返回 403 "Coding Agents only"

kimi 配置了 user_agent 但仍然返回 403。

请帮我排查：
1. 检查数据库里的 credentials 是否正确包含 user_agent
2. 检查是否走了 /v1/responses 路径（而不是 /v1/chat/completions 直转）
3. 如果是 sub2api，检查调度缓存是否过滤了 openai_responses_supported 字段
4. 给出修复方案

---

## 场景：sub2api 返回 "Insufficient account balance"

调用 API 返回余额不足，但我并没有启用计费。

请帮我：
1. 检查 .env 中的 RUN_MODE 是否为 simple
2. 检查是否需要重启容器生效
3. 如果 RUN_MODE 已经是 simple，检查是否有其他账户级别的余额限制

---

## 场景：网页打不开或空白

部署后打开网页是空白的。

请帮我排查：
1. 检查服务是否正常运行
2. 如果是 sub2api，检查后端二进制是否嵌入了前端文件
3. 检查端口是否被占用
4. 给出修复方案
