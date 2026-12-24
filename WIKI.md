<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

# NotepadMac Project Wiki (`v1.2.0`)

Welcome to the central engineering & user reference wiki for **NotepadMac** (`v1.2.0`, Build `2026.12`), a native macOS source & text editor built with SwiftUI, AppKit, Scintilla Cocoa 5.7.0, Lexilla 5.6.0, and sandboxed Lua 5.5.1.

> [!NOTE]
> The hosted GitHub Wiki git remote (`NotepadMac.wiki.git`) becomes pushable once an initial page is saved in GitHub Settings -> Wiki UI. This repository keeps `WIKI.md` synchronized directly inside `main` / `1.2.0` alongside GitHub Pages (`jekyll-gh-pages.yml`).

---

## 1. Architecture Overview

| Layer         | Modules / Targets                                                                              | Role                                                                         |
| :------------ | :--------------------------------------------------------------------------------------------- | :--------------------------------------------------------------------------- |
| **App UI**    | `NotepadMac` (`Views/`, `Models/`, `Localization/`)                                            | SwiftUI chrome, attached tabs, Finder open, Catalina `10.15+` shims          |
| **Editor**    | `ScintillaCocoa` (`5.7.0`) + `Lexilla` (`5.6.0`)                                               | Native editing, margins, folding, **116 languages** (`94` lexers), 15 themes |
| **Scripting** | `CLua` (`5.5.1`) + `CLuaExtensions` (`LPeg 1.1.0`, `luautf8 0.3.0`)                            | Sandboxed buffer scripting (`⌥⌘L`)                                           |
| **Tools**     | `CUchardet`, `CPCRE2` (`10.45`), `CMarkdown` (`cmark-gfm`), `CTreeSitter` (`0.27.2`), `Differ` | Encoding detection, ReDoS-safe regex, responsive GFM preview, AST, Diff      |
| **OS Hooks**  | `NSSpellChecker`, async `/usr/bin/git` CLI, `CryptoKit` / `CommonCrypto`                       | Live spelling (`⌥⌘;`), Git margin, AES-256-GCM, hashes                       |

---

## 2. Quick Links

- [README & Downloads](README.md) &nbsp;|&nbsp; [Dokumentasi Bahasa Indonesia](README-id.md)
- [Deployment, Verification & SEO (`DEPLOYMENT.md`)](DEPLOYMENT.md) — Universal install, GitHub Pages SEO, VM deploy, Cosign & SBOMs.
- [User & Developer Guide (`GUIDE.md`)](GUIDE.md) — Shortcuts table, themes, preferences, Lua API, Tools Hub.
- [Engineering Release Notes (`DOCNOTE.md`)](DOCNOTE.md) — Static stack details, CWE hardening, Finder open architecture.
- [Technical Specification (`SPEC.md`)](SPEC.md) — All 116 supported languages (`94` lexers), 15 themes, invariants.
- [Changelog (`CHANGELOG.md`)](CHANGELOG.md) — Version history (`1.0.0`, `1.1.0`, `1.2.0`).
- [Third-Party Notices (`THIRD_PARTY_NOTICES.md`)](THIRD_PARTY_NOTICES.md) — Static dependencies and licenses.

---

## 3. Build, Verification & CI Matrix

```bash
# Universal Release Build (arm64 11.0+ & x86_64 10.15+) on macOS
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=2 ./scripts/build-app.sh
./scripts/build-dmg.sh

# Empirical Engine & Unit Tests
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=2 ./scripts/test-runner.sh

# Repository Contract & Security Verification (VM / CI)
bash scripts/check-version-sync.sh
python3 scripts/check_upstream_versions.py --pinned-check
python3 scripts/check_i18n_parity.py
```

Quality & security gates enforced continuously across GitHub Actions (`ci.yml`, `ci-security.yml`, `ci-sbom.yml`, `codeql.yml`, `docs-lint.yml`, `e2e.yml`, `release.yml`, `scheduled-security.yml`, `upstream-bump.yml`, `build-universal.yml`, `jekyll-gh-pages.yml`, `mega-linter.yml`) and VM-offloaded tooling:

- **Swift**: `swiftlint lint --strict` across all Swift sources & tests (`0` violations)
- **C / C++**: Apple Clang (`/usr/bin/clang`, `clang++ -std=c++20`), `cppcheck` (`0` warnings on custom bridges), CodeQL C/C++ analysis
- **Web & Docs**: Playwright multi-browser responsive/CWV/CSP suite across Chromium/Firefox/WebKit (`scripts/check_web_responsive.mjs`), `markdownlint-cli2`, `prettier`
- **Scripts, Supply Chain & Configs**: `shellcheck -s bash`, `shfmt -i 2 -ci`, `actionlint`, `yamllint`, `trivy`, `semgrep`, `gitleaks`, `syft` + `scripts/generate_sbom.sh`, keyless `Cosign`, and `trunk check`
