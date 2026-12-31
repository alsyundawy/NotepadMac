#!/usr/bin/env bash
# generate_sbom.sh — Generate CycloneDX 1.5 & SPDX 2.3 SBOMs for NotepadMac.
# Licensed under GNU General Public License v3.0 or later (GPL-3.0-or-later).
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
OUT_DIR="dist/sbom"
VERSION="$(tr -d '[:space:]' <"${ROOT_DIR}/VERSION")"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --output)
      OUT_DIR="$2"
      shift 2
      ;;
    --version)
      VERSION="$2"
      shift 2
      ;;
    --engines-only)
      # Retained for CLI compatibility; this script always emits thirdparty/versions.lock engines.
      shift
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      exit 1
      ;;
  esac
done

mkdir -p "${OUT_DIR}"
export ROOT_DIR OUT_DIR VERSION

python3 - <<'PY'
import datetime
import json
import os
import uuid
from pathlib import Path

root_dir = Path(os.environ["ROOT_DIR"])
out_dir = Path(os.environ["OUT_DIR"])
version = os.environ["VERSION"]

MODULES = {
    "SCINTILLA_VERSION": ("scintilla", "HPND", "https://www.scintilla.org"),
    "LEXILLA_VERSION": ("lexilla", "HPND", "https://www.scintilla.org/Lexilla.html"),
    "LUA_VERSION": ("lua", "MIT", "https://www.lua.org"),
    "UCHARDET_VERSION": ("uchardet", "MPL-1.1 OR GPL-2.0-or-later OR LGPL-2.1-or-later", "https://www.freedesktop.org/wiki/Software/uchardet/"),
    "PCRE2_VERSION": ("pcre2", "BSD-3-Clause", "https://github.com/PCRE2Project/pcre2"),
    "CMARK_GFM_VERSION": ("cmark-gfm", "BSD-2-Clause", "https://github.com/github/cmark-gfm"),
    "LPEG_VERSION": ("lpeg", "MIT", "https://www.inf.puc-rio.br/~roberto/lpeg/"),
    "LUAUTF8_VERSION": ("luautf8", "MIT", "https://github.com/starwing/luautf8"),
    "TREE_SITTER_VERSION": ("tree-sitter", "MIT", "https://github.com/tree-sitter/tree-sitter"),
    "TREE_SITTER_SWIFT_VERSION": ("tree-sitter-swift", "MIT", "https://github.com/alex-pinkus/tree-sitter-swift"),
    "DIFFER_VERSION": ("differ", "MIT", "https://github.com/tonyarnold/Differ"),
}

locked: dict[str, str] = {}
for line in (root_dir / "thirdparty" / "versions.lock").read_text(encoding="utf-8").splitlines():
    s = line.strip()
    if s and not s.startswith("#") and "=" in s:
        k, v = s.split("=", 1)
        locked[k.strip()] = v.strip()

now_iso = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
components = []
spdx_packages = []
spdx_rels = []

for key, (name, spdx_expr, url) in MODULES.items():
    ver = locked.get(key, "")
    if not ver:
        continue
    components.append({
        "type": "library",
        "name": name,
        "version": ver,
        "purl": f"pkg:generic/{name}@{ver}",
        "licenses": [{"expression": spdx_expr}],
        "externalReferences": [{"type": "website", "url": url}],
    })
    spdx_id = f"SPDXRef-Module-{name}"
    spdx_packages.append({
        "name": name,
        "SPDXID": spdx_id,
        "versionInfo": ver,
        "downloadLocation": url,
        "filesAnalyzed": False,
        "licenseConcluded": spdx_expr,
        "licenseDeclared": spdx_expr,
        "externalRefs": [{
            "referenceCategory": "PACKAGE-MANAGER",
            "referenceType": "purl",
            "referenceLocator": f"pkg:generic/{name}@{ver}",
        }],
    })
    spdx_rels.append({
        "spdxElementId": "SPDXRef-DOCUMENT",
        "relationshipType": "DESCRIBES",
        "relatedSpdxElement": spdx_id,
    })

cdx_doc = {
    "bomFormat": "CycloneDX",
    "specVersion": "1.5",
    "serialNumber": f"urn:uuid:{uuid.uuid4()}",
    "version": 1,
    "metadata": {
        "timestamp": now_iso,
        "component": {
            "type": "application",
            "name": "NotepadMac",
            "version": version,
            "licenses": [{"license": {"id": "GPL-3.0-or-later"}}],
        },
    },
    "components": components,
}
(out_dir / f"notepadmac-{version}.cdx.json").write_text(
    json.dumps(cdx_doc, indent=2) + "\n", encoding="utf-8"
)

spdx_doc = {
    "spdxVersion": "SPDX-2.3",
    "dataLicense": "CC0-1.0",
    "SPDXID": "SPDXRef-DOCUMENT",
    "name": f"NotepadMac-{version}",
    "documentNamespace": f"https://github.com/alsyundawy/NotepadMac/spdx/{version}-{uuid.uuid4()}",
    "creationInfo": {
        "created": now_iso,
        "creators": ["Tool: NotepadMac-generate_sbom.sh"],
    },
    "packages": spdx_packages,
    "relationships": spdx_rels,
}
(out_dir / f"notepadmac-{version}.spdx.json").write_text(
    json.dumps(spdx_doc, indent=2) + "\n", encoding="utf-8"
)
print(f"Generated NotepadMac v{version} SBOMs ({len(components)} components) in {out_dir}")
PY
