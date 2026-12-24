#!/usr/bin/env python3
"""Verify EN/ID localization parity and reject unused or placeholder keys."""

from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LOC_FILE = (
    ROOT / "Sources" / "NotepadMac" / "Localization" / "LocalizationManager.swift"
)
SOURCES_DIR = ROOT / "Sources" / "NotepadMac"
TESTS_DIR = ROOT / "Tests"
FORBIDDEN_RE = re.compile(r"TODO_TRANSLATE|__MISSING__")


def main() -> int:
    errors: list[str] = []
    if not LOC_FILE.is_file():
        print(f"[i18n-parity] ERROR: Missing {LOC_FILE}", file=sys.stderr)
        return 1

    loc_text = LOC_FILE.read_text(encoding="utf-8")
    if "private let translations:" not in loc_text or ".indonesian:" not in loc_text:
        print(
            "[i18n-parity] ERROR: Unexpected LocalizationManager structure",
            file=sys.stderr,
        )
        return 1

    body = loc_text.split("private let translations:", 1)[1]
    en_part, id_part = body.split(".indonesian:", 1)

    en_keys = set(re.findall(r'"([A-Za-z0-9_]+)"\s*:', en_part))
    id_keys = set(re.findall(r'"([A-Za-z0-9_]+)"\s*:', id_part))

    missing_id = sorted(en_keys - id_keys)
    extra_id = sorted(id_keys - en_keys)
    if missing_id:
        errors.append(f"Missing Indonesian translations for keys: {missing_id}")
    if extra_id:
        errors.append(f"Extra Indonesian keys missing in English: {extra_id}")

    other_code = "\n".join(
        p.read_text(encoding="utf-8")
        for p in sorted(SOURCES_DIR.rglob("*.swift"))
        if p != LOC_FILE
    )
    if TESTS_DIR.is_dir():
        other_code += "\n" + "\n".join(
            p.read_text(encoding="utf-8") for p in sorted(TESTS_DIR.rglob("*.swift"))
        )

    unused = [k for k in sorted(en_keys) if f'"{k}"' not in other_code]
    if unused:
        errors.append(f"Unused localization keys: {unused}")

    for path in sorted(SOURCES_DIR.rglob("*.swift")):
        text = path.read_text(encoding="utf-8", errors="ignore")
        for lineno, line in enumerate(text.splitlines(), start=1):
            if FORBIDDEN_RE.search(line):
                errors.append(
                    f"{path.relative_to(ROOT)}:{lineno}: placeholder token found"
                )

    for doc_name in ("README.md", "README-id.md"):
        if not (ROOT / doc_name).is_file():
            errors.append(f"Missing required bilingual doc: {doc_name}")

    if errors:
        for err in errors:
            print(f"[i18n-parity] ERROR: {err}", file=sys.stderr)
        return 1

    print(
        f"[i18n-parity] OK: {len(en_keys)} EN / {len(id_keys)} ID keys synchronized, "
        "zero unused keys, zero placeholders."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
