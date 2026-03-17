# my-sbox

可控的 sing-box 管理脚本项目（模块化、可回滚、可审计）。

## 已完成（MVP+）

- `sbctl init`：初始化配置目录与 state
- `sbctl core check|version`：检查 sing-box 内核
- `sbctl cert self-sign [domain]`：生成自签证书
- `sbctl cert acme <domain>`：通过 `acme.sh` 申请证书（standalone）
- `sbctl protocol list|set <csv>`：启用协议集合
- `sbctl render`：渲染配置到 release 并更新 active
- `sbctl apply`：校验并尝试重启 sing-box 服务
- `sbctl status`：查看状态
- `sbctl rollback`：回滚到上一版本配置
- `sbctl sub export [output_file]`：导出订阅链接文本

## 当前支持协议

- vless-reality
- vmess-ws-tls
- hysteria2

## 使用

```bash
cd /Users/linzhaosen/10_Code/ygkkk/my-sbox
./bin/sbctl init
./bin/sbctl cert self-sign localhost
./bin/sbctl protocol set vless-reality,vmess-ws-tls,hysteria2
./bin/sbctl render
./bin/sbctl sub export
./bin/sbctl status
```

如果系统已安装并托管 `sing-box.service`：

```bash
sudo ./bin/sbctl apply
```

## 默认数据目录

- 非 root：`~/.config/my-sbox`
- root：`/etc/my-sbox`

可通过环境变量覆盖：

```bash
SBCTL_HOME=/custom/path ./bin/sbctl init
```

## 目录结构

```text
bin/            # CLI 入口
lib/            # 核心库
lib/protocol/   # 协议插件
templates/      # 模板（预留）
config/         # 默认 profile
examples/       # 示例
docs/           # 设计文档
```

## 下一步

- 订阅导出增强（clash/sing-box JSON）
- 协议扩展（tuic/anytls）
- 更严格的参数校验与端口冲突检测
