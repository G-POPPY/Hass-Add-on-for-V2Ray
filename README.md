# HAOS 加速器（自维护版）

基于已停止维护的 [hassio4/addons](https://gitlab.com/hassio4/addons) 重建的 Home Assistant 加载项仓库。

## 和原仓库的关键区别

| 项目 | 原仓库 | 本仓库 |
| --- | --- | --- |
| 镜像来源 | Docker Hub 上作者停更的 `xyyyhtl/haos-turbo` 等预构建镜像 | 仓库自带 `Dockerfile` + `rootfs`，由 Home Assistant 本地构建 |
| v2ray 内核 | 固定在旧镜像内，无法自行更新 | `v2ray-core` / `Xray-core` 版本与 SHA-512 校验和集中写在 `versions.env`，一键更新 |
| 规则数据 | 旧镜像内置 | 使用 [v2rayA/dist-v2ray-rules-dat](https://github.com/v2rayA/dist-v2ray-rules-dat)（`geoip.dat` / `geosite.dat` / `LoyalsoldierSite.dat`），按 Git tag 固定并校验 SHA-256 |
| 维护方式 | 等待原作者 | 改 `versions.env` → 执行同步脚本，或由 GitHub Actions 每周自动提 PR |

## 当前组件版本（2026-12-23）

| 组件 | 版本 | 来源 |
| --- | --- | --- |
| v2ray-core | `v5.53.0`（最新） | [v2fly/v2ray-core](https://github.com/v2fly/v2ray-core/releases) |
| Xray-core | `v26.12.22`（最新） | [XTLS/Xray-core](https://github.com/XTLS/Xray-core/releases) |
| v2rayA | `v2.2.7.5` | [v2rayA/v2rayA](https://github.com/v2rayA/v2rayA/releases) |
| 规则数据 | `202612152204` | [v2rayA/dist-v2ray-rules-dat](https://github.com/v2rayA/dist-v2ray-rules-dat) |
| 基础镜像 | `ghcr.io/home-assistant/base:3.24` | [home-assistant/docker-base](https://github.com/home-assistant/docker-base) |

> **为什么 v2rayA 固定在 2.2.7.x？**
> v2rayA 从 v2.4.0 起改为内置自研的 `v2raya_core`，不再支持 `--v2ray-bin` 选择外部 `v2ray-core` / `xray-core`，原加载项的 `bin_app` 选项会失效。
> 保留 v2.2.7.5 可以继续使用原配置项自由切换/升级最新的 v2ray-core 与 Xray-core。

仓库仅保留一个主加载项 `haos_turbo`（slug 与原仓库一致，方便已有安装平滑升级）。

## 部署到自己的仓库

1. 在 GitHub / GitLab 新建一个空仓库（例如 `haos-turbo-addons`），把本目录内容推上去：

   ```bash
   cd haos-turbo-addons
   git init
   git add .
   git commit -m "Initial self-maintained HAOS Turbo add-ons"
   git remote add origin https://github.com/<你的用户名>/haos-turbo-addons.git
   git push -u origin main
   ```

2. 修改 `repository.yaml` 中的 `url` 和 `maintainer` 为你的仓库地址和邮箱，再提交一次。
3. 在 Home Assistant 中：**设置 → 加载项 → 加载项商店 → 右上角三点 → 仓库**，添加你的仓库 URL。
4. 安装 `HAOS加速器`；首次安装会由 HA 在设备上构建镜像（约需几分钟，取决于网络与设备性能）。

> 首次安装/构建需要访问 `github.com`、`ghcr.io`；如网络不通请自行配置代理或改用下面「预构建镜像」方案。

## 日常维护 / 升级 v2ray

**只需改一个文件：`versions.env`**（所有版本、校验和、规则数据 tag 都在这里）。

```bash
# 自动检查上游最新 release，更新 versions.env、校验和，并同步生成 Dockerfile / config.yaml
scripts/update-versions.sh

# 如果你手动改了 versions.env（或 IMAGE_PREFIX），重新同步生成 Dockerfile / config.yaml
scripts/sync-addons.sh

git add . && git commit -m "chore: update v2ray-core" && git push
```

已附带 GitHub Actions：
- `.github/workflows/update-upstream.yml`：每周一自动检查上游新版本，有更新则创建 PR，你审核后合并即可。
- `.github/workflows/build.yml`：可选的 GHCR 多架构镜像构建。

### 可选：用预构建镜像代替设备本地构建

设备本地构建慢且耗 SD 卡。若想改用 GHCR 预构建镜像：

1. 在 `versions.env` 填写 `IMAGE_PREFIX=ghcr.io/<你的用户名>/haos-turbo`
2. 运行 `scripts/sync-addons.sh`，会把 `image: "ghcr.io/<你的用户名>/haos-turbo/<slug>"` 写入各 `config.yaml`
3. 推送后在 GitHub Actions 手动触发 `Build add-on`，构建成功后将 GHCR 包设为 Public
4. 若不想用预构建镜像，把 `IMAGE_PREFIX` 清空再同步一次即可回到本地构建

> 注意：采用 `image` 时，必须**先发布新 tag 镜像，再提升 `ADDON_VERSION`**，否则 HA 会提示更新但拉不到镜像。

## 使用说明

- 启动后访问 `http://<HA主机IP>:2017`，注册账号并导入第三方订阅；详细步骤见各加载项目录下的 `DOCS.md` 与 `README.md`。
- 原加载项中的 `tun_config`、`dns_parsing`、`proxy_domains`、`direct_domains`、`proxy_ipcidr`、`direct_ipcidr` 为原作者私有脚本选项，为兼容已有配置予以保留；透明代理与分流规则请在 v2rayA Web UI 中配置（RoutingA）。
- `bin_app` 与 `logger_disable`、`clear_mode` 为有效选项，分别控制内核选择、日志级别、启动清空用户数据。

## 许可

MIT，见 [LICENSE](LICENSE)。原加载项版权归 hassio4 所有，上游组件分别遵循各自许可证。
