# NotepadMac Project Wiki (`v1.2.0`)

Welcome to the central engineering & user reference wiki for **NotepadMac** (`v1.2.0`, Build `2026.12`), a native macOS source & text editor built with SwiftUI, AppKit, Scintilla Cocoa 5.7.0, Lexilla 5.6.0, and sandboxed Lua 5.5.1.

> [!NOTE]
> The hosted GitHub Wiki git remote (`NotepadMac.wiki.git`) becomes pushable once an initial page is saved in GitHub Settings -> Wiki UI. This repository keeps `WIKI.md` synchronized directly inside `main` / `1.2.0` and GitHub Pages (`jekyll-gh-pages.yml`).

---

## 1. Architecture Overview

| Layer         | Modules / Targets                                                                              | Role                                                           |
| :------------ | :--------------------------------------------------------------------------------------------- | :------------------------------------------------------------- |
| **App UI**    | `NotepadMac` (`Views/`, `Models/`, `Localization/`)                                            | SwiftUI chrome, attached tabs, Catalina `10.15+` compatibility |
| **Editor**    | `ScintillaCocoa` (`5.7.0`) + `Lexilla` (`5.6.0`)                                               | Native editing, margins, folding, 94 languages, 15 themes      |
| **Scripting** | `CLua` (`5.5.1`) + `CLuaExtensions` (`LPeg 1.1.0`, `luautf8 0.3.0`)                            | Sandboxed buffer scripting (`⌥⌘L`)                             |
| **Tools**     | `CUchardet`, `CPCRE2` (`10.45`), `CMarkdown` (`cmark-gfm`), `CTreeSitter` (`0.27.2`), `Differ` | Encoding detection, ReDoS-safe regex, Markdown, AST, Diff      |
| **OS Hooks**  | `NSSpellChecker`, async `/usr/bin/git` CLI, `CryptoKit` / `CommonCrypto`                       | Live spelling (`⌥⌘;`), Git margin, AES-256-GCM, hashes         |

---

## 2. Quick Links

- [README & Downloads](README.md) — Overview, checksums, and security mitigations.
- [User & Developer Guide](GUIDE.md) — Shortcuts table, themes, preferences, Lua API, Tools Hub.
- [Engineering Release Notes](DOCNOTE.md) — Static stack details, CWE hardening, checksums (`346` C/C++ units, `259` EN/ID localization keys).
- [Technical Specification](SPEC.md) — All 94 supported languages, 15 themes, invariants.
- [Changelog](CHANGELOG.md) — Version history (`1.0.0`, `1.1.0`, `1.2.0`).
- [Third-Party Notices](THIRD_PARTY_NOTICES.md) — Static dependencies and licenses.

---

## 3. Build, Verification & CI Matrix

```bash
# Universal Release Build (arm64 11.0+ & x86_64 10.15+)
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=1 ./scripts/build-app.sh
./scripts/build-dmg.sh

# Empirical Engine & Unit Tests
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=1 ./scripts/test-runner.sh
```

Quality & security gates enforced continuously across CI and local tooling:

- **Swift**: `swiftlint lint --strict` (51 Swift files, 0 violations)
- **C / C++**: Apple Clang (`/usr/bin/clang`, `clang++ -std=c++20`), `cppcheck`, `clangd --check` across all custom Bridges (`compile_commands.json`: 346 entries), CodeQL C/C++ analysis
- **Scripts & Configs**: `shellcheck -s bash`, `shfmt -i 2 -ci`, `actionlint`, `yamllint`, `ruff`, `plutil`, `markdownlint`, `trunk check --all --ci`, and MegaLinter (`v8`)
