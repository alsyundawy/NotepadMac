#!/usr/bin/env python3
"""Verify pinned third-party engine versions across NotepadMac sources and manifests."""

from __future__ import annotations

import argparse
import http.client
import json
import os
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LOCK_FILE = ROOT / "thirdparty" / "versions.lock"


def read_kv(path: pathlib.Path) -> dict[str, str]:
    out: dict[str, str] = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        s = line.strip()
        if not s or s.startswith("#") or "=" not in s:
            continue
        k, v = s.split("=", 1)
        out[k.strip()] = v.strip()
    return out


def verify_pinned_parity() -> list[str]:
    errors: list[str] = []
    if not LOCK_FILE.is_file():
        return [f"Missing lockfile: {LOCK_FILE}"]

    locked = read_kv(LOCK_FILE)
    app_meta = (
        ROOT / "Sources" / "NotepadMac" / "Models" / "AppMetadata.swift"
    ).read_text(encoding="utf-8")
    pkg_swift = (ROOT / "Package.swift").read_text(encoding="utf-8")
    lua_h = (ROOT / "Sources" / "CLua" / "include" / "lua.h").read_text(
        encoding="utf-8"
    )
    notices = (ROOT / "THIRD_PARTY_NOTICES.md").read_text(encoding="utf-8")

    meta_checks = {
        "SCINTILLA_VERSION": r'scintillaVersion\s*=\s*"([^"]+)"',
        "LEXILLA_VERSION": r'lexillaVersion\s*=\s*"([^"]+)"',
        "LUA_VERSION": r'luaVersion\s*=\s*"([^"]+)"',
    }
    for key, pattern in meta_checks.items():
        m = re.search(pattern, app_meta)
        found = m.group(1) if m else ""
        if locked.get(key) != found:
            errors.append(
                f"{key}: lock={locked.get(key)!r} vs AppMetadata.swift={found!r}"
            )

    m_diff = re.search(r'Differ\.git",\s*exact:\s*"([^"]+)"', pkg_swift)
    found_diff = m_diff.group(1) if m_diff else ""
    expected_diff = locked.get("DIFFER_VERSION")
    if expected_diff != found_diff:
        errors.append(
            f"DIFFER_VERSION: lock={expected_diff!r} vs Package.swift={found_diff!r}"
        )

    m_maj = re.search(r"#define\s+LUA_VERSION_MAJOR_N\s+(\d+)", lua_h)
    m_min = re.search(r"#define\s+LUA_VERSION_MINOR_N\s+(\d+)", lua_h)
    m_rel = re.search(r"#define\s+LUA_VERSION_RELEASE_N\s+(\d+)", lua_h)
    found_lua = (
        f"{m_maj.group(1)}.{m_min.group(1)}.{m_rel.group(1)}"
        if (m_maj and m_min and m_rel)
        else ""
    )
    if locked.get("LUA_VERSION") != found_lua:
        errors.append(
            f"LUA_VERSION: lock={locked.get('LUA_VERSION')!r} vs lua.h={found_lua!r}"
        )

    for key in (
        "SCINTILLA_VERSION",
        "LEXILLA_VERSION",
        "LUA_VERSION",
        "UCHARDET_VERSION",
        "PCRE2_VERSION",
        "CMARK_GFM_VERSION",
        "LPEG_VERSION",
        "LUAUTF8_VERSION",
        "TREE_SITTER_VERSION",
        "TREE_SITTER_SWIFT_VERSION",
        "DIFFER_VERSION",
    ):
        ver = locked.get(key, "")
        if not ver:
            errors.append(f"{key} missing from thirdparty/versions.lock")
        elif ver not in notices:
            errors.append(f"{key}={ver} missing from THIRD_PARTY_NOTICES.md")

    return errors


def probe_github_latest_tags() -> int:
    def latest_lexilla_rel(tags: list[dict[str, str]]) -> str:
        for item in tags:
            name = item.get("name", "")
            if name.startswith("rel-"):
                return name.removeprefix("rel-").replace("-", ".")
        return tags[0]["name"] if tags else ""

    repos = {
        "LEXILLA_VERSION": (
            "ScintillaOrg/lexilla",
            "/repos/ScintillaOrg/lexilla/tags?per_page=25",
            latest_lexilla_rel,
        ),
        "LUA_VERSION": (
            "lua/lua",
            "/repos/lua/lua/tags?per_page=5",
            lambda tags: tags[0]["name"].lstrip("v") if tags else "",
        ),
        "PCRE2_VERSION": (
            "PCRE2Project/pcre2",
            "/repos/PCRE2Project/pcre2/tags?per_page=5",
            lambda tags: tags[0]["name"].removeprefix("pcre2-") if tags else "",
        ),
        "TREE_SITTER_VERSION": (
            "tree-sitter/tree-sitter",
            "/repos/tree-sitter/tree-sitter/tags?per_page=5",
            lambda tags: tags[0]["name"].lstrip("v") if tags else "",
        ),
        "DIFFER_VERSION": (
            "tonyarnold/Differ",
            "/repos/tonyarnold/Differ/tags?per_page=5",
            lambda tags: tags[0]["name"].lstrip("v") if tags else "",
        ),
    }
    locked = read_kv(LOCK_FILE)
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "NotepadMac-UpstreamCheck",
    }
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    if token:
        headers["Authorization"] = f"Bearer {token}"

    for key, (repo, path, extract_latest) in repos.items():
        conn = http.client.HTTPSConnection("api.github.com", timeout=8)
        try:
            conn.request("GET", path, headers=headers)
            resp = conn.getresponse()
            raw = resp.read().decode("utf-8")
            if resp.status != 200:
                print(
                    f"[upstream-probe] WARN {repo}: HTTP {resp.status}",
                    file=sys.stderr,
                )
                continue
            data = json.loads(raw)
            latest = extract_latest(data) if data else ""
            print(
                f"[upstream-probe] {key}: pinned={locked.get(key)} latest_tag={latest}"
            )
        except (
            OSError,
            http.client.HTTPException,
            json.JSONDecodeError,
            IndexError,
        ) as exc:
            print(f"[upstream-probe] WARN {repo}: {exc}", file=sys.stderr)
        finally:
            conn.close()
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--pinned-check", action="store_true", help="Verify local manifest parity"
    )
    parser.add_argument(
        "--check", action="store_true", help="Probe GitHub upstream tags"
    )
    args = parser.parse_args()

    errors = verify_pinned_parity()
    if errors:
        for err in errors:
            print(f"[upstream-check] ERROR: {err}", file=sys.stderr)
        return 1

    print("[upstream-check] OK: all pinned engine versions match manifests & notices.")
    if args.check:
        return probe_github_latest_tags()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
