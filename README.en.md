# nixcraft

Nix flake packaging the Craft desktop apps from their **official prebuilt Linux `.tar.gz` releases**. Includes the official storytold suite plus community apps from [Tangency Labs](https://github.com/tangency-labs) (`solidcraft`, `fieldcraft`, `pcbcraft`), [UCS Labs](https://github.com/UCSLabs) (`mailcraft`, `projectcraft`, `paramaxis`, `veil`), and [AlienTech](https://github.com/AlienTechSoftware) (`notecraft`, `pubcraft`). Everything except ArtCraft (Tauri + WebKitGTK) is pure Rust.

[中文](README.md)

## Packages

| Attribute | Description |
| --- | --- |
| `photocraft` | Layered image editor |
| `pdfcraft` | PDF editor |
| `filmcraft` | Video editor |
| `lightcraft` | Photo library and non-destructive raw developer |
| `wordcraft` | Word processor |
| `vectorcraft` | Vector graphics |
| `effectcraft` | Motion graphics / effects |
| `gridcraft` | Spreadsheet |
| `cadcraft` | CAD modeller |
| `designcraft` | Graphic design |
| `deckcraft` | Presentation editor |
| `soundcraft` | Audio editor |
| `figcraft` | UI / interface design |
| `texturecraft` | 3D texture painting |
| `craft-anything` | Understand software, then craft your own |
| `anicraft` | 2D vector animation editor |
| `materialcraft` | Node-based procedural material designer |
| `fontcraft` | Font manager |
| `stencilcraft` | Stencil / cutting prep tool (early development) |
| `solidcraft` | Parametric 3D CAD (Tangency Labs, community app) |
| `fieldcraft` | Structural, thermal, and fluid simulation modeler (Tangency Labs, community app, `x86_64-linux` only) |
| `pcbcraft` | Electronics / PCB design (Tangency Labs, community app, `x86_64-linux` only) |
| `mailcraft` | Mail, calendar, and contacts client (UCS Labs, community app) |
| `projectcraft` | Project scheduling (UCS Labs, community app) |
| `paramaxis` | Parametric BIM authoring with MCP (UCS Labs, community app) |
| `veil` | End-to-end encrypted peer-to-peer video calls (UCS Labs, community app, `x86_64-linux` only) |
| `notecraft` | Notes, notebooks, and canvas pages (AlienTech, community app, GUI only) |
| `pubcraft` | Desktop publishing (AlienTech, community app) |
| `artcraft` | IDE for interactive AI image and video creation (Tauri + WebKitGTK, GUI only) |
| `clash-verge-rev` | Clash Verge Rev — Clash GUI based on Tauri (upstream `.deb`, GUI only) |

Except `artcraft`, `notecraft`, and `clash-verge-rev`, each package usually ships a GUI binary (`<name>`) and a CLI / MCP binary (`<name>-cli`), along with upstream `.desktop` entries, icons, MIME definitions, metainfo, man pages, and shell completions. `default` / `all` is a `symlinkJoin` of every package available for the target platform.

Not packaged: `artcraftx`, `craft-launcher`. Web (wasm) builds are also omitted.

Platforms: `x86_64-linux`, `aarch64-linux` (CI builds `x86_64-linux`; URLs and hashes for both architectures are tracked in `pkgs/sources.json`).

## Quick start

```sh
nix run github:Biaogo/nixcraft#photocraft
nix build github:Biaogo/nixcraft#gridcraft
nix build github:Biaogo/nixcraft   # everything
```

## Add to a flake / NixOS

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

You can also use `inputs.nixcraft.packages.${system}.photocraft` without an overlay.

## Cachix binary cache

CI pushes **final package outputs** (not build-time dependencies) to the public [biaogo](https://app.cachix.org/cache/biaogo) cache. Add this to your Nix / NixOS config:

```nix
nix.settings = {
  substituters = [ "https://biaogo.cachix.org" ];
  trusted-public-keys = [
    "biaogo.cachix.org-1:pEsKASFTETzWAVGGsjpHnq869V5KNeDOBhQahLlrPzY="
  ];
};
```

The public key comes from the [Cachix API](https://cachix.org/api/v1/cache/biaogo). If you fork this repo and push to the cache, set `CACHIX_AUTH_TOKEN` in GitHub Actions. **A run that already started will not see a secret added mid-flight — start a new run.**

## CI and maintenance

All package repos, release versions, and per-architecture URLs/SRI hashes live in [`pkgs/sources.json`](pkgs/sources.json), updated by [`scripts/update-sources.py`](scripts/update-sources.py).

[`.github/workflows/build.yml`](.github/workflows/build.yml):

- **Triggers:**
  - Daily at **00:00 Asia/Shanghai**: check latest GitHub Releases and rebuild/push only packages that changed
  - Weekly on **Sunday 00:00 Asia/Shanghai**: also run `nix flake update nixpkgs` and rebuild every package
  - `workflow_dispatch`: supports `force` (rebuild and re-push all packages without bumping versions), `bump_nixpkgs`, and `package` (build only the named package; empty = all — a single-package run never commits a nixpkgs bump)
  - Push to `main` (ignoring commits that only touch `flake.lock`): build and push pinned versions without modifying `pkgs/sources.json`
- **Build & commit-back:** matrix packages are read dynamically from `pkgs/sources.json`; each package's source update is only committed after `nix build` passes; a bumped `nixpkgs` `flake.lock` is **only committed when `flake-check` and every package build succeed** (bot commits include `[skip ci]`)

## Notes

- Repackages upstream prebuilt Linux `.tar.gz` archives (`clash-verge-rev` uses the upstream `.deb`, unpacked by `pkgs/mk-deb-bin.nix`) using `autoPatchelfHook` and `autoAddDriverRunpath` to set ELF `RUNPATH` (`/run/opengl-driver/lib` plus Wayland / X11 / Vulkan / GL / dbus / alsa / fontconfig) without polluting child processes via `LD_LIBRARY_PATH`; enable `hardware.graphics.enable` on NixOS
- `clash-verge-rev`'s `clash-verge-service` installer targets systemd distros; on NixOS use the built-in sidecar mode (no root service needed)
- Adding a new app only requires adding its `repo` and `description` to `pkgs/sources.json` and running the update script

```sh
nix fmt                                  # nixfmt-tree
python3 scripts/update-sources.py        # check and update all packages
python3 scripts/update-sources.py --package photocraft
```
