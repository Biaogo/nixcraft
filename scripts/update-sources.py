#!/usr/bin/env python3
"""Update pkgs/sources.json from upstream GitHub Releases.

Usage:
  scripts/update-sources.py [--sources pkgs/sources.json] [--package NAME ...]
                            [--force] [--write-fragment PATH] [--github-output PATH]
  scripts/update-sources.py --merge-fragments DIR [--sources pkgs/sources.json]

Resolves the latest GitHub Release for each package listed in pkgs/sources.json,
selects its Linux .tar.gz archives (x86_64-linux, aarch64-linux), and derives
Nix SRI sha256 hashes from GitHub's asset digest, SHA256SUMS.txt, or a direct
download fallback.
"""

from __future__ import annotations

import argparse
import base64
import hashlib
import json
import os
import pathlib
import re
import sys
import time
import urllib.error
import urllib.request

REPO_ROOT = pathlib.Path(__file__).resolve().parents[1]
DEFAULT_SOURCES = REPO_ROOT / "pkgs" / "sources.json"
UA = "nixcraft-update-sources"

ARCH_MAP = (
    ("x86_64-linux", "x86_64"),
    ("aarch64-linux", "aarch64"),
)

# Alternative asset names used by some upstreams for the same arch.
ARCH_ALIASES = {
    "x86_64": ("x86_64", "x64", "amd64"),
    "aarch64": ("aarch64", "arm64"),
}

# Debian architecture names used by .deb releases.
DEB_ARCH_MAP = (
    ("x86_64-linux", "amd64"),
    ("aarch64-linux", "arm64"),
)

SHA256_LINE_RE = re.compile(r"^([0-9a-fA-F]{64})\s+\*?(.+?)\s*$")


def gh_token() -> str:
    return os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN") or ""


def http_get(url: str, *, api: bool = False, retries: int = 5) -> bytes:
    headers = {"User-Agent": UA}
    tok = gh_token()
    if tok and ("api.github.com" in url or "github.com" in url):
        headers["Authorization"] = f"Bearer {tok}"
    if api:
        headers["Accept"] = "application/vnd.github+json"
        headers["X-GitHub-Api-Version"] = "2022-11-28"

    last_err: Exception | None = None
    for attempt in range(retries):
        try:
            req = urllib.request.Request(url, headers=headers)
            with urllib.request.urlopen(req, timeout=30) as resp:
                return resp.read()
        except urllib.error.HTTPError as e:
            if e.code in (404, 410):
                raise
            last_err = e
        except (OSError, urllib.error.URLError) as e:
            last_err = e
        if attempt + 1 < retries:
            time.sleep(2 * (attempt + 1))
    raise RuntimeError(f"GET {url} failed after {retries} attempts: {last_err}")


def hex_to_sri(hex_digest: str) -> str:
    raw = bytes.fromhex(hex_digest.strip())
    if len(raw) != 32:
        raise ValueError(f"expected 32-byte sha256 digest, got {len(raw)} bytes")
    return "sha256-" + base64.b64encode(raw).decode("ascii")


def parse_version(pkg: str, tag: str) -> str:
    v = tag.strip()
    prefix = f"{pkg}-"
    if v.startswith(prefix):
        v = v[len(prefix) :]
    if v.startswith("v"):
        v = v[1:]
    return v


def arch_aliases(arch: str) -> tuple[str, ...]:
    # Upstream naming variants for the same architecture (e.g. veil ships -linux-x64).
    return ARCH_ALIASES.get(arch, (arch,))


def select_tarball(pkg: str, version: str, arch: str, assets: list[dict]) -> dict | None:
    for alias in arch_aliases(arch):
        exact = f"{pkg}-{version}-linux-{alias}.tar.gz"
        for asset in assets:
            if asset.get("name") == exact:
                return asset

        # Fallback: match <pkg>-...-linux-<arch>.tar.gz but exclude -cli- and -server- tarballs.
        pat = re.compile(rf"^{re.escape(pkg)}-(?!cli-|server-).*-linux-{re.escape(alias)}\.tar\.gz$")
        matches = [a for a in assets if pat.match(a.get("name", ""))]
        if len(matches) == 1:
            return matches[0]
        # Secondary fallback: unversioned <pkg>-linux-<arch>.tar.gz
        plain = f"{pkg}-linux-{alias}.tar.gz"
        for asset in assets:
            if asset.get("name") == plain:
                return asset
    return None


def select_deb(version: str, arch: str, assets: list[dict]) -> dict | None:
    # Match <anything>_<version>_<debarch>.deb, e.g. Clash.Verge_2.6.0_amd64.deb.
    pat = re.compile(rf"_{re.escape(version)}_{re.escape(arch)}\.deb$")
    matches = [a for a in assets if pat.search(a.get("name", ""))]
    if len(matches) == 1:
        return matches[0]
    return None


def select_appimage(app: str, version: str, arch: str, assets: list[dict]) -> dict | None:
    # Upstream ships one app-named AppImage per arch, e.g.
    # Strata-0.2.47-linux-x86_64.AppImage. Match the exact literal name,
    # case-sensitively and anchored at both ends, so the sibling
    # Strata-0.2.47-linux-x86_64.AppImage.sig is never picked up and a
    # case variant can never be silently accepted. `app` is the repo name
    # (its capitalization matches the asset), not the lowercase package key.
    for alias in arch_aliases(arch):
        exact = f"{app}-{version}-linux-{alias}.AppImage"
        pat = re.compile(rf"^{re.escape(exact)}$")
        matches = [a for a in assets if pat.match(a.get("name", ""))]
        if len(matches) == 1:
            return matches[0]
    return None


def load_sha256sums(assets: list[dict]) -> dict[str, str]:
    sums: dict[str, str] = {}
    for asset in assets:
        if asset.get("name") == "SHA256SUMS.txt":
            text = http_get(asset["browser_download_url"]).decode("utf-8", errors="replace")
            for line in text.splitlines():
                m = SHA256_LINE_RE.match(line)
                if m:
                    name = m.group(2).split("/")[-1]
                    sums[name] = m.group(1).lower()
            break
    return sums


def resolve_sri_hash(asset: dict, sums: dict[str, str]) -> str:
    # 1. GitHub Release API asset digest field (e.g. "sha256:<hex>")
    digest = asset.get("digest")
    if isinstance(digest, str) and digest.startswith("sha256:"):
        return hex_to_sri(digest.split(":", 1)[1])

    # 2. SHA256SUMS.txt from the same release
    name = asset["name"]
    if name in sums:
        return hex_to_sri(sums[name])

    # 3. Fallback: download archive and hash it directly
    print(f"  downloading {name} to compute sha256 (not in SHA256SUMS.txt)...", file=sys.stderr)
    data = http_get(asset["browser_download_url"], retries=3)
    return hex_to_sri(hashlib.sha256(data).hexdigest())


def update_package(pkg: str, entry: dict, *, force: bool = False) -> tuple[dict, bool, str]:
    repo = entry["repo"]
    release = json.loads(
        http_get(f"https://api.github.com/repos/{repo}/releases/latest", api=True).decode("utf-8")
    )
    tag = release.get("tag_name")
    if not tag:
        raise RuntimeError(f"{repo}: latest release has no tag_name")

    version = parse_version(pkg, tag)
    old_tag = entry.get("tag")
    old_platforms = entry.get("platforms") or {}

    if not force and old_tag == tag and old_platforms:
        return entry, False, f"up to date ({tag})"

    assets = release.get("assets") or []
    # Dispatch on the explicit `format` field; absent means the default
    # prebuilt tarball so existing entries need no change. Never probe the
    # asset list to guess the format.
    fmt = entry.get("format", "tarball")
    selected: dict[str, dict] = {}
    if fmt == "deb":
        for nix_sys, arch in DEB_ARCH_MAP:
            asset = select_deb(version, arch, assets)
            if asset is not None:
                selected[nix_sys] = asset
    elif fmt == "appimage":
        app = repo.split("/", 1)[-1]
        for nix_sys, arch in ARCH_MAP:
            asset = select_appimage(app, version, arch, assets)
            if asset is not None:
                selected[nix_sys] = asset
    elif fmt in ("tarball", "artcraft"):
        # `artcraft` is a prebuilt tarball that only differs in its builder
        # (mk-artcraft-bin.nix); asset selection is shared with plain tarballs.
        for nix_sys, arch in ARCH_MAP:
            asset = select_tarball(pkg, version, arch, assets)
            if asset is not None:
                selected[nix_sys] = asset
    else:
        raise RuntimeError(f"{repo}: unsupported format {fmt!r}")

    if not selected:
        names = [a.get("name") for a in assets]
        kind = {
            "deb": "Linux .deb",
            "appimage": "Linux .AppImage",
            "tarball": "Linux .tar.gz",
            "artcraft": "Linux .tar.gz",
        }.get(fmt, fmt)
        raise RuntimeError(f"{repo}@{tag}: no {kind} release assets found (saw {names[:10]})")

    needs_sums = any(
        not (isinstance(a.get("digest"), str) and a["digest"].startswith("sha256:"))
        for a in selected.values()
    )
    sums = load_sha256sums(assets) if needs_sums else {}

    platforms: dict[str, dict[str, str]] = {}
    for nix_sys, asset in selected.items():
        platforms[nix_sys] = {
            "url": asset["browser_download_url"],
            "hash": resolve_sri_hash(asset, sums),
        }

    updated = dict(entry)
    updated["version"] = version
    updated["tag"] = tag
    updated["platforms"] = platforms

    changed = updated != entry
    status = f"{old_tag or 'none'} -> {tag}" if old_tag != tag else f"refreshed {tag}"
    return updated, changed, status


def write_json(path: pathlib.Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def write_gh_output(path: str, pairs: dict[str, str]) -> None:
    with open(path, "a", encoding="utf-8") as fh:
        for k, v in pairs.items():
            fh.write(f"{k}={v}\n")


def merge_fragments(sources_path: pathlib.Path, fragments_dir: pathlib.Path) -> int:
    sources = json.loads(sources_path.read_text(encoding="utf-8"))
    files = sorted(fragments_dir.glob("*.json"))
    if not files:
        print("no source fragments to merge")
        return 0
    changed = 0
    for f in files:
        frag = json.loads(f.read_text(encoding="utf-8"))
        for pkg, entry in frag.items():
            if sources.get(pkg) != entry:
                sources[pkg] = entry
                changed += 1
                print(f"merged {pkg} ({entry.get('tag')})")
    if changed:
        write_json(sources_path, sources)
    else:
        print("sources.json unchanged")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sources", type=pathlib.Path, default=DEFAULT_SOURCES)
    ap.add_argument("--package", action="append", dest="packages", help="Package name(s) to update")
    ap.add_argument("--force", action="store_true", help="Refresh URLs/hashes even when tag matches")
    ap.add_argument("--write-fragment", type=pathlib.Path, help="Write updated entry fragment for CI")
    ap.add_argument("--merge-fragments", type=pathlib.Path, help="Merge fragment JSON files into sources.json")
    ap.add_argument("--github-output", help="Append changed/tag outputs to $GITHUB_OUTPUT")
    args = ap.parse_args()

    if args.merge_fragments is not None:
        return merge_fragments(args.sources, args.merge_fragments)

    sources = json.loads(args.sources.read_text(encoding="utf-8"))
    targets = args.packages if args.packages else list(sources.keys())
    unknown = [p for p in targets if p not in sources]
    if unknown:
        raise SystemExit(f"unknown package(s): {', '.join(unknown)}")

    any_changed = False
    fragment: dict[str, dict] = {}
    last_tag = ""
    for pkg in targets:
        updated, changed, status = update_package(pkg, sources[pkg], force=args.force)
        print(f"{pkg:<16} {status}")
        last_tag = updated["tag"]
        if changed:
            sources[pkg] = updated
            fragment[pkg] = updated
            any_changed = True

    if any_changed:
        write_json(args.sources, sources)
        if args.write_fragment is not None:
            write_json(args.write_fragment, fragment)

    if args.github_output:
        write_gh_output(
            args.github_output,
            {
                "updated": "true" if any_changed else "false",
                "tag": last_tag,
            },
        )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
