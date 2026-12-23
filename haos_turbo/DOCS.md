# HAOS 加速器 — 配置说明

## 有效选项

### 后台内核 (`bin_app`)

- `v2ray-core`（默认）：使用 [v2fly/v2ray-core](https://github.com/v2fly/v2ray-core) 最新版 `v5.53.0`
- `xray-core`：使用 [XTLS/Xray-core](https://github.com/XTLS/Xray-core) 最新版 `v26.12.22`

对应 v2rayA 的 `--v2ray-bin` 参数，更改后需重启加载项。

### 关闭部分日志 (`logger_disable`)

- `true`：v2rayA 日志级别设为 `error`，减少磁盘占用
- `false`：日志级别 `info`，便于排查问题

### 清除用户数据 (`clear_mode`)

- `true`：每次启动时清空 `/data/v2raya`（v2rayA 账号、订阅、节点配置都会被删除）
- `false`（默认）：保留配置

## 兼容旧版的选项（不作为自动生效规则）

以下选项保留在配置 schema 中，避免旧配置升级时报错；**实际分流与透明代理规则请在 v2rayA Web UI（RoutingA）中配置**：

- `tun_config`（`v1` / `v2`）
- `dns_parsing`（`direct` / `doh`）
- `proxy_domains`、`direct_domains`
- `proxy_ipcidr`、`direct_ipcidr`

## 内置规则数据

镜像构建时从 [v2rayA/dist-v2ray-rules-dat](https://github.com/v2rayA/dist-v2ray-rules-dat) 拉取并校验：

- `/usr/local/share/v2raya/geoip.dat`
- `/usr/local/share/v2raya/geosite.dat`
- `/usr/local/share/v2raya/LoyalsoldierSite.dat`（`geosite.dat` 副本，供 v2rayA GFWList/RoutingA 使用）

v2rayA Web UI 内也可在线更新这些规则数据，默认来源同样是 `v2rayA/dist-v2ray-rules-dat`。
