#!/usr/bin/env python3
"""
This file is part of NotepadMac.

Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
https://github.com/alsyundawy/NotepadMac
ALSYUNDAWY IT SOLUTION <https://alsyundawy.com>

NotepadMac is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

NotepadMac is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with NotepadMac.  If not, see <https://www.gnu.org/licenses/>.
"""

import argparse
import hashlib
import os
import subprocess  # nosec B404
import sys

EXPECTED_ICNS_SHA256 = (
    "a6e82488cf693177bde911cc7ad1e6f2ded85708ebfbda5380ce79c0ad9f4b20"
)
REQUIRED_ICONSET_FILES = (
    "icon_16x16.png",
    "icon_16x16@2x.png",
    "icon_32x32.png",
    "icon_32x32@2x.png",
    "icon_128x128.png",
    "icon_128x128@2x.png",
    "icon_256x256.png",
    "icon_256x256@2x.png",
    "icon_512x512.png",
    "icon_512x512@2x.png",
)


def sha256_file(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def verify_iconset(iconset_dir: str) -> None:
    if not os.path.isdir(iconset_dir):
        raise SystemExit(f"Missing AppIcon.iconset directory: {iconset_dir}")
    for filename in REQUIRED_ICONSET_FILES:
        path = os.path.join(iconset_dir, filename)
        if not os.path.isfile(path) or os.path.getsize(path) <= 0:
            raise SystemExit(f"Missing or empty iconset asset: {path}")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Verify or package NotepadMac's committed AppIcon assets."
    )
    parser.add_argument(
        "--verify",
        action="store_true",
        help="Verify committed AppIcon.icns and AppIcon.iconset integrity.",
    )
    parser.add_argument(
        "--rebuild-from-iconset",
        action="store_true",
        help="Rebuild AppIcon.icns from Resources/AppIcon.iconset via iconutil.",
    )
    args = parser.parse_args()

    repo_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    iconset_dir = os.path.join(repo_root, "Resources", "AppIcon.iconset")
    icns_path = os.path.join(repo_root, "Resources", "AppIcon.icns")

    verify_iconset(iconset_dir)

    if (
        not args.rebuild_from_iconset
        and os.path.isfile(icns_path)
        and os.path.getsize(icns_path) > 0
    ):
        actual_sha = sha256_file(icns_path)
        if actual_sha != EXPECTED_ICNS_SHA256:
            print(
                f"ERROR: Resources/AppIcon.icns SHA-256 mismatch!\n"
                f"  expected: {EXPECTED_ICNS_SHA256}\n"
                f"  actual:   {actual_sha}",
                file=sys.stderr,
            )
            return 1
        print(
            f"Verified existing AppIcon.icns ({os.path.getsize(icns_path)} bytes, "
            f"sha256={actual_sha[:12]}...)."
        )
        return 0

    if args.verify:
        print(f"ERROR: Missing or empty {icns_path}", file=sys.stderr)
        return 1

    subprocess.run(  # nosec B603
        ["/usr/bin/iconutil", "-c", "icns", iconset_dir, "-o", icns_path],
        check=True,
    )
    print(f"Packaged AppIcon.icns from {iconset_dir} at {icns_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
