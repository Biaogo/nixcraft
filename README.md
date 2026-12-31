# nixcraft

用 Nix flake 打包 Craft 系列桌面应用的**官方 Linux 预编译 Release（`.tar.gz`）**。包含 storytold 官方套件，以及 [Tangency Labs](https://github.com/tangency-labs)（`solidcraft`、`fieldcraft`、`pcbcraft`）、[UCS Labs](https://github.com/UCSLabs)（`mailcraft`、`projectcraft`、`paramaxis`、`veil`）和 [AlienTech](https://github.com/AlienTechSoftware)（`notecraft`、`pubcraft`）的社区应用。除 ArtCraft（Tauri + WebKitGTK）外均为纯 Rust。

[English](README.en.md)

## 包含的软件包

<!-- BEGIN GENERATED PACKAGE DOCS -->
### Storytold 官方应用

<details>
<summary><strong>photocraft</strong> — 图层图像编辑</summary>

- **版本**: 0.25.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/photocraft
- **用法**: `nix run github:Biaogo/nixcraft#photocraft`

</details>

<details>
<summary><strong>pdfcraft</strong> — PDF 编辑</summary>

- **版本**: 0.23.2
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/pdfcraft
- **用法**: `nix run github:Biaogo/nixcraft#pdfcraft`

</details>

<details>
<summary><strong>filmcraft</strong> — 视频编辑</summary>

- **版本**: 0.21.1
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/filmcraft
- **用法**: `nix run github:Biaogo/nixcraft#filmcraft`

</details>

<details>
<summary><strong>lightcraft</strong> — 相册与非破坏性 RAW 冲印</summary>

- **版本**: 0.24.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/lightcraft
- **用法**: `nix run github:Biaogo/nixcraft#lightcraft`

</details>

<details>
<summary><strong>wordcraft</strong> — 文字处理</summary>

- **版本**: 0.22.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/wordcraft
- **用法**: `nix run github:Biaogo/nixcraft#wordcraft`

</details>

<details>
<summary><strong>vectorcraft</strong> — 矢量图形</summary>

- **版本**: 0.27.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/vectorcraft
- **用法**: `nix run github:Biaogo/nixcraft#vectorcraft`

</details>

<details>
<summary><strong>effectcraft</strong> — 动态图形 / 特效</summary>

- **版本**: 0.27.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/effectcraft
- **用法**: `nix run github:Biaogo/nixcraft#effectcraft`

</details>

<details>
<summary><strong>gridcraft</strong> — 电子表格</summary>

- **版本**: 0.20.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/gridcraft
- **用法**: `nix run github:Biaogo/nixcraft#gridcraft`

</details>

<details>
<summary><strong>cadcraft</strong> — CAD 建模</summary>

- **版本**: 0.22.1
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/cadcraft
- **用法**: `nix run github:Biaogo/nixcraft#cadcraft`

</details>

<details>
<summary><strong>designcraft</strong> — 平面设计</summary>

- **版本**: 0.23.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/designcraft
- **用法**: `nix run github:Biaogo/nixcraft#designcraft`

</details>

<details>
<summary><strong>deckcraft</strong> — 演示文稿</summary>

- **版本**: 0.21.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/deckcraft
- **用法**: `nix run github:Biaogo/nixcraft#deckcraft`

</details>

<details>
<summary><strong>soundcraft</strong> — 音频编辑</summary>

- **版本**: 0.21.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/soundcraft
- **用法**: `nix run github:Biaogo/nixcraft#soundcraft`

</details>

<details>
<summary><strong>figcraft</strong> — 界面设计</summary>

- **版本**: 0.21.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/figcraft
- **用法**: `nix run github:Biaogo/nixcraft#figcraft`

</details>

<details>
<summary><strong>texturecraft</strong> — 3D 纹理绘制</summary>

- **版本**: 0.7.4
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/texturecraft
- **用法**: `nix run github:Biaogo/nixcraft#texturecraft`

</details>

<details>
<summary><strong>craft-anything</strong> — 看懂软件，再做出自己的</summary>

- **版本**: 0.8.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/craft-anything
- **用法**: `nix run github:Biaogo/nixcraft#craft-anything`

</details>

<details>
<summary><strong>anicraft</strong> — 2D 矢量动画编辑</summary>

- **版本**: 0.4.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/anicraft
- **用法**: `nix run github:Biaogo/nixcraft#anicraft`

</details>

<details>
<summary><strong>materialcraft</strong> — 节点式程序化材质设计</summary>

- **版本**: 0.5.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/materialcraft
- **用法**: `nix run github:Biaogo/nixcraft#materialcraft`

</details>

<details>
<summary><strong>fontcraft</strong> — 字体管理</summary>

- **版本**: 0.2.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/fontcraft
- **用法**: `nix run github:Biaogo/nixcraft#fontcraft`

</details>

<details>
<summary><strong>stencilcraft</strong> — 切割 / 模板排版工具（早期开发）</summary>

- **版本**: 0.1.1
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/storytold/stencilcraft
- **用法**: `nix run github:Biaogo/nixcraft#stencilcraft`

</details>

<details>
<summary><strong>artcraft</strong> — AI 图像与视频创作 IDE（Tauri + WebKitGTK，仅 GUI）</summary>

- **版本**: 0.41.1
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`（Tauri）
- **许可证**: MIT
- **主页**: https://getartcraft.com
- **用法**: `nix run github:Biaogo/nixcraft#artcraft`

</details>

### Tangency Labs 社区应用

<details>
<summary><strong>solidcraft</strong> — 参数化 3D CAD（Tangency Labs，社区应用）</summary>

- **版本**: 0.79.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/tangency-labs/solidcraft
- **用法**: `nix run github:Biaogo/nixcraft#solidcraft`

</details>

<details>
<summary><strong>fieldcraft</strong> — 结构 / 热 / 流体仿真建模（Tangency Labs，社区应用）</summary>

- **版本**: 0.11.0
- **平台**: `x86_64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/tangency-labs/fieldcraft
- **用法**: `nix run github:Biaogo/nixcraft#fieldcraft`

</details>

<details>
<summary><strong>pcbcraft</strong> — 电子 / PCB 设计（Tangency Labs，社区应用）</summary>

- **版本**: 0.4.0
- **平台**: `x86_64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/tangency-labs/pcbcraft
- **用法**: `nix run github:Biaogo/nixcraft#pcbcraft`

</details>

### UCS Labs 社区应用

<details>
<summary><strong>mailcraft</strong> — 邮件 / 日历 / 联系人（UCS Labs，社区应用）</summary>

- **版本**: 0.19.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://mailcraft.work
- **用法**: `nix run github:Biaogo/nixcraft#mailcraft`

</details>

<details>
<summary><strong>projectcraft</strong> — 项目排期（UCS Labs，社区应用）</summary>

- **版本**: 0.1.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/UCSLabs/projectcraft
- **用法**: `nix run github:Biaogo/nixcraft#projectcraft`

</details>

<details>
<summary><strong>paramaxis</strong> — 参数化 BIM 建模，带 MCP（UCS Labs，社区应用）</summary>

- **版本**: 0.1.2
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/UCSLabs/paramaxis
- **用法**: `nix run github:Biaogo/nixcraft#paramaxis`

</details>

<details>
<summary><strong>veil</strong> — 端到端加密视频通话（UCS Labs，社区应用）</summary>

- **版本**: 0.1.20
- **平台**: `x86_64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/UCSLabs/veil
- **用法**: `nix run github:Biaogo/nixcraft#veil`

</details>

### AlienTech 社区应用

<details>
<summary><strong>notecraft</strong> — 笔记与画布（AlienTech，社区应用，仅 GUI）</summary>

- **版本**: 0.0.46
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/AlienTechSoftware/notecraft
- **用法**: `nix run github:Biaogo/nixcraft#notecraft`

</details>

<details>
<summary><strong>pubcraft</strong> — 桌面排版（AlienTech，社区应用）</summary>

- **版本**: 0.1.3
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 预编译 `.tar.gz`
- **许可证**: MIT / Apache-2.0
- **主页**: https://github.com/AlienTechSoftware/Pubcraft
- **用法**: `nix run github:Biaogo/nixcraft#pubcraft`

</details>

### 其他

<details>
<summary><strong>clash-verge-rev</strong> — Clash Verge Rev — 基于 Tauri 的 Clash GUI（上游 `.deb`，仅 GUI）</summary>

- **版本**: 2.6.0
- **平台**: `x86_64-linux`, `aarch64-linux`
- **来源**: 上游 `.deb`
- **许可证**: GPL-3.0-only
- **主页**: https://github.com/clash-verge-rev/clash-verge-rev
- **用法**: `nix run github:Biaogo/nixcraft#clash-verge-rev`

</details>

<details>
<summary><strong>strata</strong> — 本地 AI 客户端（上游 AppImage，仅 x86_64-linux）</summary>

- **版本**: 0.2.48
- **平台**: `x86_64-linux`
- **来源**: 上游 `.AppImage`
- **许可证**: MIT
- **主页**: https://github.com/Niko1221/Strata
- **用法**: `nix run github:Biaogo/nixcraft#strata`
- **数据自管**: 引擎 / 模型 / 配置存放在 `~/.local/share/strata`，不进入 Nix store。请通过 flake 更新本包，不要使用应用内更新。

</details>

<!-- END GENERATED PACKAGE DOCS -->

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

### Clash Verge Rev 的 NixOS 模块

`nixosModules.clash-verge-rev` 提供声明式的 `clash-verge-service` 特权守护进程（替代已从 nixpkgs 移除的 `programs.clash-verge`）：

```nix
# flake.nix inputs 中：
#   nixcraft.url = "github:Biaogo/nixcraft";

# In a NixOS module:
{
  imports = [ inputs.nixcraft.nixosModules.clash-verge-rev ];
  programs.clash-verge-rev.enable = true;
}
```

可选：`serviceMode`（默认 `true`，TUN 必需）、`serviceGroup`（默认 `wheel`）、`tunMode`（给 GUI 挂 capabilities，sidecar 模式用）、`autoStart`。模块会在系统激活时把包里的 `verge-mihomo` 核心装进 `/var/lib/clash-verge-service/cores/`（root 所有，0550），这样 GUI 不需要 pkexec 安装器也能直接连上服务；state 目录同时会被修正为 root:root 0700。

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
- 新增一个应用只需在 `pkgs/sources.json` 增加 `repo`、`description`（以及可选的 `description_zh` / `description_en`），再执行更新脚本即可
- 上面的「包含的软件包」区块由 [`scripts/generate-readme.py`](scripts/generate-readme.py) 从 `pkgs/sources.json` 生成（`<!-- BEGIN/END GENERATED PACKAGE DOCS -->` 之间），**不要手改**；CI 会在 `flake-check` 里跑 `--check`，更新脚本回写 `sources.json` 后也会自动重新生成并提交

```sh
nix fmt                                  # nixfmt-tree
python3 scripts/update-sources.py        # 检查并更新全部包到最新 Release
python3 scripts/update-sources.py --package photocraft
python3 scripts/generate-readme.py       # 重新生成 README 的包列表区块
python3 scripts/generate-readme.py --check  # 校验 README 是否最新（CI 用）
```
