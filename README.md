# nixcraft

用 Nix flake 打包 Craft 系列桌面应用的**官方 Linux 预编译 Release（`.tar.gz`）**。包含 storytold 官方套件，以及 [Tangency Labs](https://github.com/tangency-labs)（`solidcraft`、`fieldcraft`、`pcbcraft`）、[UCS Labs](https://github.com/UCSLabs)（`mailcraft`、`projectcraft`、`paramaxis`、`veil`）和 [AlienTech](https://github.com/AlienTechSoftware)（`notecraft`、`pubcraft`）的社区应用。除 ArtCraft（Tauri + WebKitGTK）外均为纯 Rust。

[English](README.en.md)

## 包含的软件包

| 包名 | 说明 |
| --- | --- |
| `photocraft` | 图层图像编辑 |
| `pdfcraft` | PDF 编辑 |
| `filmcraft` | 视频编辑 |
| `lightcraft` | 相册与非破坏性 RAW 冲印 |
| `wordcraft` | 文字处理 |
| `vectorcraft` | 矢量图形 |
| `effectcraft` | 动态图形 / 特效 |
| `gridcraft` | 电子表格 |
| `cadcraft` | CAD 建模 |
| `designcraft` | 平面设计 |
| `deckcraft` | 演示文稿 |
| `soundcraft` | 音频编辑 |
| `figcraft` | 界面设计 |
| `texturecraft` | 3D 纹理绘制 |
| `craft-anything` | 看懂软件，再做出自己的 |
| `anicraft` | 2D 矢量动画编辑 |
| `materialcraft` | 节点式程序化材质设计 |
| `fontcraft` | 字体管理 |
| `stencilcraft` | 切割 / 模板排版工具（早期开发） |
| `solidcraft` | 参数化 3D CAD（Tangency Labs，社区应用） |
| `fieldcraft` | 结构 / 热 / 流体仿真建模（Tangency Labs，社区应用，目前仅 `x86_64-linux`） |
| `pcbcraft` | 电子 / PCB 设计（Tangency Labs，社区应用，目前仅 `x86_64-linux`） |
| `mailcraft` | 邮件 / 日历 / 联系人（UCS Labs，社区应用） |
| `projectcraft` | 项目排期（UCS Labs，社区应用） |
| `paramaxis` | 参数化 BIM 建模，带 MCP（UCS Labs，社区应用） |
| `veil` | 端到端加密视频通话（UCS Labs，社区应用，目前仅 `x86_64-linux`） |
| `notecraft` | 笔记与画布（AlienTech，社区应用，仅 GUI） |
| `pubcraft` | 桌面排版（AlienTech，社区应用） |
| `artcraft` | AI 图像与视频创作 IDE（Tauri + WebKitGTK，仅 GUI） |
| `clash-verge-rev` | Clash Verge Rev — 基于 Tauri 的 Clash GUI（上游 `.deb`，仅 GUI） |

除 `artcraft`、`notecraft`、`clash-verge-rev` 外，每个包通常同时提供 GUI 程序 `<名字>` 与命令行 / MCP 程序 `<名字>-cli`，以及上游打包好的 `.desktop`、图标、MIME、metainfo、man 手册与 shell 补全。`default` / `all` 是当前架构下全部可用包的合集。

未打包：`artcraftx`、`craft-launcher`。Web（wasm）版本亦不包含。

支持平台：`x86_64-linux`、`aarch64-linux`（CI 目前构建 `x86_64-linux`，双架构 URL/hash 均在 `pkgs/sources.json` 中同步维护）。

## 快速使用

```sh
nix run github:Biaogo/nixcraft#photocraft
nix build github:Biaogo/nixcraft#gridcraft
nix build github:Biaogo/nixcraft   # 全部
```

## 加入 flake / NixOS

```nix
# flake.nix
inputs.nixcraft = {
  url = "github:Biaogo/nixcraft";
  # Optional: follow your own nixpkgs
  # inputs.nixpkgs.follows = "nixpkgs";
};

# In a NixOS module (or home-manager):
{
  nixpkgs.overlays = [ inputs.nixcraft.overlays.default ];
  environment.systemPackages = with pkgs; [
    photocraft
    lightcraft
    # or: nixcraft-all
  ];
}
```

也可以直接使用 `inputs.nixcraft.packages.${system}.photocraft`，不必挂 overlay。

## Cachix 二进制缓存

CI 会把成功构建的**最终输出**推到公开缓存 [biaogo](https://app.cachix.org/cache/biaogo)（不推构建时依赖）。在 Nix / NixOS 配置中加入：

```nix
nix.settings = {
  substituters = [ "https://biaogo.cachix.org" ];
  trusted-public-keys = [
    "biaogo.cachix.org-1:pEsKASFTETzWAVGGsjpHnq869V5KNeDOBhQahLlrPzY="
  ];
};
```

公钥来自 [Cachix API](https://cachix.org/api/v1/cache/biaogo)。若 fork 本仓库并推送缓存，请在 GitHub Actions 中配置 `CACHIX_AUTH_TOKEN`；**已在运行的 workflow 看不到中途新加的 Secret，需重新触发一次**。

## CI 与更新维护

所有包的仓库、版本、双架构下载 URL 与 SRI hash 统一收口在 [`pkgs/sources.json`](pkgs/sources.json)，由 [`scripts/update-sources.py`](scripts/update-sources.py) 维护。

[`.github/workflows/build.yml`](.github/workflows/build.yml)：

- **触发**：
  - 每天 **00:00（Asia/Shanghai）**：检查全部包的最新 GitHub Release，仅重建并推送有新版本的包
  - 每周日 **00:00（Asia/Shanghai）**：额外执行 `nix flake update nixpkgs` 并全量验证重建
  - `workflow_dispatch`：支持 `force`（强制重推全部包，不改版本）、`bump_nixpkgs`（更新 `nixpkgs` 并全量重建）与 `package`（只构建指定包，留空 = 全部；单包运行不会提交 nixpkgs 升级）
  - push 到 `main`（忽略仅改 `flake.lock` 的提交）：按当前锁定版本构建并推送，不修改 `pkgs/sources.json`
- **构建与回写**：构建矩阵直接从 `pkgs/sources.json` 动态读取；单个包构建通过后才上传更新片段并推送/pin 到 Cachix；`nixpkgs` 的 `flake.lock` 更新**仅在 `flake-check` 与全部包构建均成功时**才提交回 `main`（提交信息含 `[skip ci]`）

## 说明与限制

- 直接打包上游官方预编译 Linux `.tar.gz`（`clash-verge-rev` 为上游 `.deb`，由 `pkgs/mk-deb-bin.nix` 解包），通过 `autoPatchelfHook` 与 `autoAddDriverRunpath` 注入 ELF `RUNPATH`（含 `/run/opengl-driver/lib` 与 Wayland / X11 / Vulkan / GL / dbus / alsa / fontconfig），不通过 `LD_LIBRARY_PATH` 污染子进程；NixOS 请开启 `hardware.graphics.enable`
- `clash-verge-rev` 的 `clash-verge-service` 服务安装脚本面向 systemd 发行版，在 NixOS 上建议使用内置的 sidecar 模式（无需 root 服务）
- 新增一个应用只需在 `pkgs/sources.json` 增加 `repo` 与 `description`，再执行更新脚本即可

```sh
nix fmt                                  # nixfmt-tree
python3 scripts/update-sources.py        # 检查并更新全部包到最新 Release
python3 scripts/update-sources.py --package photocraft
```
