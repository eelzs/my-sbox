# my-sbox

一个可控、可维护的 sing-box 管理脚本项目（替代大而全单文件脚本）。

## 目标

- 模块化：协议、证书、渲染、服务管理解耦
- 可回滚：每次 apply 都保留版本
- 可审计：配置和状态文件结构清晰
- 最小侵入：默认不改系统防火墙，不做隐式 root 动作

## 规划中的命令

- `sbctl init`
- `sbctl protocol enable <name>`
- `sbctl cert issue --acme --domain <domain>`
- `sbctl render`
- `sbctl apply`
- `sbctl status`
- `sbctl rollback`

## 项目结构

```text
bin/            # CLI 入口
lib/            # 核心库
lib/protocol/   # 协议插件
templates/      # 配置模板
config/         # 默认配置
examples/       # 示例 profile
docs/           # 设计文档
```

## 当前状态

脚手架初始化完成，待实现命令与协议插件。
