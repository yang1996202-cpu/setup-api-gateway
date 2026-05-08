# setup-api-gateway

一个 Claude Code Skill，带你从零搭建多供应商 LLM API 聚合网关。

## 核心理念

**你说需求，AI 自动完成。**

不用学 Docker、不用敲命令行。把供应商清单扔给 AI，它会帮你搞定下载、配置、启动、测试。

## 文件结构

```
setup-api-gateway/
├── SKILL.md                          # 核心文档（精简，few-shot）
├── PITFALLS.md                       # 详细踩坑记录（AI 排查时参考）
├── README.md                         # 本文件
├── LICENSE                           # MIT 许可证
├── examples/
│   ├── new-api-binary-start.sh       # New API 一键启动
│   ├── sub2api-one-click-install.sh  # sub2api 一键安装
│   ├── credentials-template.json     # 供应商配置模板
│   └── migrate-newapi-to-sub2api.sh  # 迁移脚本
└── prompts/
    ├── 01-quick-start.md             # 快速开始
    ├── 02-troubleshooting.md         # 故障排查
    └── 03-add-new-vendor.md          # 添加新供应商
```

## 设计原则

- **SKILL.md 保持精简**：200 行以内，弱模型也能加载
- **PITFALLS.md 写细**：AI 遇到具体问题时读取，不占用主上下文
- **对话驱动**：用户说需求，AI 自动完成，GUI 仅作验证

## 踩坑索引（12 个）

详见 [PITFALLS.md](PITFALLS.md)：

1. sub2api 空 model_mapping = 支持所有模型
2. 模型名特殊字符导致 New API Web 表单保存失败
3. New API 与 sub2api 的 model_mapping 格式不同
4. 忘记给模型加前缀
5. kimi User-Agent + Redis 调度缓存过滤字段
6. codesome 旧 key 的客户端限制（无法绕过）
7. 星程图像模型 max_tokens 导致 422
8. pnpm 10 忽略 build scripts
9. go:embed 导致页面空白
10. Docker 端口冲突
11. RUN_MODE=standard 导致余额不足
12. sub2api 默认关闭注册

## 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件。
