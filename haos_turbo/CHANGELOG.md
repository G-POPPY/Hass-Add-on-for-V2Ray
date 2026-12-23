### 3.0.1（2026-12-23）

- 移除 v2rayA v2.2.7.5 不支持的 `--core-startup-timeout` 启动参数，修复启动报错

### 3.0.0（2026-12-23）

- 从停更的 `hassio4/addons` 重建为可自行构建、自行维护的加载项仓库
- 移除对 Docker Hub 停更镜像 `xyyyhtl/haos-turbo` 的依赖，新增 `Dockerfile` 与 S6 启动脚本
- v2ray-core 升级至 `v5.53.0`，Xray-core 升级至 `v26.12.22`，v2rayA 更新至 `v2.2.7.5`
- 规则数据改用 `v2rayA/dist-v2ray-rules-dat`（tag `202612152204`），构建时校验 SHA-256
- 所有上游版本与校验和集中到 `versions.env`，提供同步与自动更新脚本
