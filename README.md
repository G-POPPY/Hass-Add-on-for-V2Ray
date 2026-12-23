# HAOS 加速器（自维护版）

基于已停止维护的 [hassio4/addons](https://gitlab.com/hassio4/addons) 重建的 Home Assistant 加载项仓库。

## 和原仓库的关键区别

| 项目 | 原仓库 | 本仓库 |
| --- | --- | --- |
| 镜像来源 | Docker Hub 上作者停更的 `xyyyhtl/haos-turbo` 等预构建镜像 | GitHub Actions 构建并发布到 GHCR 的多架构镜像（amd64 / aarch64），也可切回 HA 本地构建 |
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

## 部署

仓库地址：`https://github.com/G-POPPY/Hass-Add-on-for-V2Ray`

1. **首次发布镜像**：推送本仓库后，在 GitHub 的 **Actions → Build add-on (GHCR)** 手动运行一次（或等待首次自动触发），等待 `build` 与 `manifest` 两个作业全部成功。
2. **把 GHCR 包设为公开**：进入 GitHub 右侧 **Packages** → 找到 `hass-add-on-for-v2ray/haos_turbo` → **Package settings → Change visibility → Public**。否则 HA 拉取时会报未授权。
3. 在 Home Assistant 中：**设置 → 加载项 → 加载项商店 → 右上角三点 → 仓库**，添加 `https://github.com/G-POPPY/Hass-Add-on-for-V2Ray`。
4. 安装 `HAOS加速器`。此时 HA 只需从 `ghcr.io/g-poppy/hass-add-on-for-v2ray/haos_turbo:3.0.0` 拉取成品镜像，不需要在设备上下载 GitHub release 或本地构建。

> 若你的 HA 所在网络连 `ghcr.io` 也不通，可把构建好的镜像转存到国内可用的镜像仓库，修改 `versions.env` 的 `IMAGE_PREFIX` 后重新同步并推送。

## 日常维护 / 升级 v2ray

**只需改一个文件：`versions.env`**（所有版本、校验和、规则数据 tag 都在这里）。

```bash
# 自动检查上游最新 release，更新 versions.env、校验和，并同步生成 Dockerfile / config.yaml
scripts/update-versions.sh

# 如果你手动改了 versions.env（或 IMAGE_PREFIX），重新同步生成 Dockerfile / config.yaml
scripts/sync-addons.sh

git add . && git commit -m "chore: update v2ray-core" && git push
```

推送后 GitHub Actions 会自动构建新版本镜像并推送到 GHCR；构建完成前请先不要在 HA 里点更新。

已附带 GitHub Actions：
- `.github/workflows/update-upstream.yml`：每周一自动检查上游新版本，有更新则创建 PR，你审核后合并即可。
- `.github/workflows/build.yml`：构建 amd64 + aarch64 多架构镜像并发布到 GHCR，同时打 `版本号` 和 `latest` 两个 tag。

> **升级顺序**：采用 `image` 时，务必保证「新 tag 镜像已推送成功」再让 HA 升级，否则 HA 会提示有更新但拉不到镜像。自动更新 PR 合并后等 Actions 跑完再在 HA 里更新即可。

### 切回 HA 本地构建

把 `versions.env` 中的 `IMAGE_PREFIX` 清空，运行 `scripts/sync-addons.sh` 后推送。同步脚本会删除 `config.yaml` 里的 `image:` 行，HA 安装时改为在设备上按 `Dockerfile` 构建（需要设备能访问 `github.com`、`codeload.github.com`、`ghcr.io` 及 Alpine 源）。

## 使用说明

- 启动后访问 `http://<HA主机IP>:2017`，注册账号并导入第三方订阅；详细步骤见 `haos_turbo/DOCS.md` 与 `haos_turbo/README.md`。
- 原加载项中的 `tun_config`、`dns_parsing`、`proxy_domains`、`direct_domains`、`proxy_ipcidr`、`direct_ipcidr` 为原作者私有脚本选项，为兼容已有配置予以保留；透明代理与分流规则请在 v2rayA Web UI 中配置（RoutingA）。
- `bin_app` 与 `logger_disable`、`clear_mode` 为有效选项，分别控制内核选择、日志级别、启动清空用户数据。

## 许可

MIT，见 [LICENSE](LICENSE)。原加载项版权归 hassio4 所有，上游组件分别遵循各自许可证。
