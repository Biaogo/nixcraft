#!/usr/bin/env python3
"""Generate the package-docs section of README.md / README.en.md from pkgs/sources.json.

Inspired by numtide/llm-agents.nix: the package list is generated from the
sources metadata instead of being hand-maintained.  The generated block lives
between two markers in each README:

    <!-- BEGIN GENERATED PACKAGE DOCS -->
    ...
    <!-- END GENERATED PACKAGE DOCS -->

Usage:
  scripts/generate-readme.py            # rewrite both READMEs in place
  scripts/generate-readme.py --check    # exit 1 if a README is out of date
"""

from __future__ import annotations

import argparse
import json
import pathlib
import sys

BEGIN_MARKER = "<!-- BEGIN GENERATED PACKAGE DOCS -->"
END_MARKER = "<!-- END GENERATED PACKAGE DOCS -->"

ROOT = pathlib.Path(__file__).resolve().parents[1]
SOURCES = ROOT / "pkgs" / "sources.json"
READMES = {
    "zh": ROOT / "README.md",
    "en": ROOT / "README.en.md",
}

# (repo owner, Chinese heading, English heading)
CATEGORIES = [
    ("storytold", "Storytold 官方应用", "Official Storytold apps"),
    ("tangency-labs", "Tangency Labs 社区应用", "Tangency Labs community apps"),
    ("UCSLabs", "UCS Labs 社区应用", "UCS Labs community apps"),
    ("AlienTechSoftware", "AlienTech 社区应用", "AlienTech community apps"),
]
OTHER = ("__other__", "其他", "Other")

LABELS = {
    "zh": {
        "version": "版本",
        "platforms": "平台",
        "source": "来源",
        "license": "许可证",
        "homepage": "主页",
        "usage": "用法",
    },
    "en": {
        "version": "Version",
        "platforms": "Platforms",
        "source": "Source",
        "license": "License",
        "homepage": "Homepage",
        "usage": "Usage",
    },
}

LICENSE_NAMES = {
    "mit": "MIT",
    "mit-asl20": "MIT / Apache-2.0",
    "asl20": "Apache-2.0",
    "gpl3": "GPL-3.0-only",
    "gpl3Plus": "GPL-3.0-or-later",
}


def source_label(entry: dict, lang: str) -> str:
    fmt = entry.get("format", "tarball")
    if fmt == "deb":
        return "上游 `.deb`" if lang == "zh" else "upstream `.deb`"
    if fmt == "appimage":
        return "上游 `.AppImage`" if lang == "zh" else "upstream `.AppImage`"
    if fmt == "artcraft":
        return "预编译 `.tar.gz`（Tauri）" if lang == "zh" else "prebuilt `.tar.gz` (Tauri)"
    return "预编译 `.tar.gz`" if lang == "zh" else "prebuilt `.tar.gz`"


def license_label(entry: dict) -> str:
    fmt = entry.get("format", "tarball")
    default = {"deb": "gpl3", "artcraft": "mit"}.get(fmt, "mit-asl20")
    return LICENSE_NAMES.get(entry.get("license", default), entry.get("license", default))


# Formats that keep runtime data outside the Nix store; the note is emitted
# for every package whose `format` is listed here.
SELF_MANAGED_NOTE = {
    "zh": "**数据自管**: 引擎 / 模型 / 配置存放在 `~/.local/share/{name}`，不进入 Nix store。请通过 flake 更新本包，不要使用应用内更新。",
    "en": "**Self-managed data**: the engine / models / config live in `~/.local/share/{name}`, not in the Nix store. Update through this flake, not the in-app updater.",
}


def data_note(name: str, entry: dict, lang: str) -> str | None:
    if entry.get("format") == "appimage":
        return SELF_MANAGED_NOTE[lang].format(name=name)
    return None


def display_description(name: str, entry: dict, lang: str) -> str:
    desc = entry.get(f"description_{lang}") or entry.get("description", "")
    # The base description is "<Name> — <text>"; drop the redundant "<Name> — ".
    for sep in (" — ", " - "):
        prefix = f"{name}{sep}"
        if desc.startswith(prefix):
            return desc[len(prefix) :]
    # Case-insensitive match for the product name (e.g. PubCraft vs pubcraft).
    low = desc.lower()
    if sep_ := next((s for s in (" — ", " - ") if low.startswith(name.lower() + s)), None):
        return desc[len(name) + len(sep_) :]
    return desc


def package_doc(name: str, entry: dict, lang: str) -> str:
    labels = LABELS[lang]
    desc = display_description(name, entry, lang)
    platforms = ", ".join(f"`{p}`" for p in entry.get("platforms", {}))
    homepage = entry.get("homepage") or f"https://github.com/{entry.get('repo', '')}"
    lines = [
        "<details>",
        f"<summary><strong>{name}</strong> — {desc}</summary>",
        "",
        f"- **{labels['version']}**: {entry.get('version', '?')}",
        f"- **{labels['platforms']}**: {platforms}",
        f"- **{labels['source']}**: {source_label(entry, lang)}",
        f"- **{labels['license']}**: {license_label(entry)}",
        f"- **{labels['homepage']}**: {homepage}",
        f"- **{labels['usage']}**: `nix run github:Biaogo/nixcraft#{name}`",
        *( [f"- {note}"] if (note := data_note(name, entry, lang)) else [] ),
        "",
        "</details>",
        "",
    ]
    return "\n".join(lines)


def generate_block(sources: dict, lang: str) -> str:
    owners = {owner for owner, _, _ in CATEGORIES}
    groups: dict[str, list[str]] = {}
    for owner, _, _ in CATEGORIES:
        groups[owner] = []
    groups[OTHER[0]] = []
    for name, entry in sources.items():
        owner = entry.get("repo", "").split("/", 1)[0]
        groups[owner if owner in owners else OTHER[0]].append(name)

    chunks: list[str] = []
    for owner, zh_heading, en_heading in CATEGORIES + [OTHER]:
        names = groups[owner]
        if not names:
            continue
        heading = zh_heading if lang == "zh" else en_heading
        chunks.append(f"### {heading}\n")
        chunks.extend(package_doc(name, sources[name], lang) for name in names)

    return "\n".join(chunks).rstrip("\n")


def update_readme(readme: pathlib.Path, sources: dict, lang: str) -> bool:
    """Rewrite the generated block in place. Returns True if the file changed."""
    content = readme.read_text(encoding="utf-8")
    begin = content.find(BEGIN_MARKER)
    end = content.find(END_MARKER)
    if begin == -1 or end == -1:
        raise SystemExit(f"{readme}: missing generated-docs markers")
    if end < begin:
        raise SystemExit(f"{readme}: END marker appears before BEGIN marker")

    before = content[:begin]
    after = content[end + len(END_MARKER) :]
    block = generate_block(sources, lang)
    new_content = f"{before}{BEGIN_MARKER}\n{block}\n\n{END_MARKER}{after}"
    if new_content == content:
        return False
    readme.write_text(new_content, encoding="utf-8")
    return True


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="exit non-zero if README is out of date")
    args = ap.parse_args()

    sources = json.loads(SOURCES.read_text(encoding="utf-8"))
    stale = []
    for lang, readme in READMES.items():
        changed = update_readme(readme, sources, lang)
        if changed:
            stale.append(readme.name)

    if args.check:
        if stale:
            print(f"README out of date: {', '.join(stale)}", file=sys.stderr)
            print("run `python3 scripts/generate-readme.py` and commit the result", file=sys.stderr)
            return 1
        print("README is up to date")
        return 0

    for name in stale:
        print(f"updated {name}")
    if not stale:
        print("README is up to date")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
