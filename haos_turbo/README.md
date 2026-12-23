# Home Assistant Add-on：HAOS 加速器

基于 v2rayA 的 Home Assistant 系统级网络加速器，支持透明代理，同时为局域网内其它设备提供 Web 代理管理界面。

本版本由社区自维护，内置最新版 **v2ray-core v5.53.0**、**Xray-core v26.12.22**、**v2rayA v2.2.7.5**，规则数据来自 [v2rayA/dist-v2ray-rules-dat](https://github.com/v2rayA/dist-v2ray-rules-dat)。

## 使用注意

- 官方原版 HAOS 均支持；需要配合第三方订阅使用。
- 此加载项只能在 HA 启动、服务配置完成后生效，因此对首次安装时的联网没有帮助。
- 由于各地 ISP 网络环境差异，个别地区可能无法正常使用。
- 本版本对部分特殊协议支持有限，可在配置中将 `bin_app` 切换为 `xray-core` 尝试。

## 首次配置和使用

1. 启动加载项（此时代理服务尚未启动）。
2. 浏览器打开 `http://<HOME-ASSISTANT-HOSTIP>:2017`。
3. 注册用户名密码并记牢。
4. 进入「设置」：关闭「开启 IP 转发」，打开「开机端口分享」（按你的网络环境选择）。
5. 左上角点击「启动」服务，并导入订阅、选择节点。

更多功能（RoutingA 分流、透明代理模式等）请参考 v2rayA 官方文档。

## 启动后检查

在 HA 终端或宿主机执行：

```bash
curl ipinfo.io
```

## 更新内核

参见仓库根目录 `README.md` 与 `versions.env`；更新后重新构建/升级加载项即可。
