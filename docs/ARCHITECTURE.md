# Architecture (Draft)

## Core modules

- `lib/core.sh`: 日志、错误处理、参数解析、锁
- `lib/state.sh`: 状态读写（启用协议、证书源、版本）
- `lib/cert.sh`: ACME / 自签证书生命周期
- `lib/render.sh`: 基于模板渲染 sing-box 配置
- `lib/service.sh`: systemd/openrc 控制
- `lib/sub.sh`: 订阅与节点导出

## Protocol plugin contract

每个协议插件建议实现：

- `protocol_validate`
- `protocol_ports`
- `protocol_render_inbound`
- `protocol_export_share_link`

## Apply flow

1. render 到临时文件
2. `sing-box check -c <file>`
3. 备份当前配置
4. 原子替换
5. 重启服务并探活
6. 失败自动回滚
