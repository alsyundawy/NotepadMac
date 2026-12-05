# NotepadMac

[![Build Universal Binary](https://github.com/alsyundawy/NotepadMac/actions/workflows/build-universal.yml/badge.svg)](https://github.com/alsyundawy/NotepadMac/actions/workflows/build-universal.yml)
[![CodeQL](https://github.com/alsyundawy/NotepadMac/actions/workflows/codeql.yml/badge.svg)](https://github.com/alsyundawy/NotepadMac/actions/workflows/codeql.yml)
[![MegaLinter](https://github.com/alsyundawy/NotepadMac/actions/workflows/mega-linter.yml/badge.svg)](https://github.com/alsyundawy/NotepadMac/actions/workflows/mega-linter.yml)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)

**NotepadMac v1.2.0** is a native, fast, security-hardened macOS text & source code editor built with **SwiftUI**, **AppKit**, **Scintilla Cocoa 5.7.0**, **Lexilla 5.6.0**, and an embedded sandboxed **Lua 5.5.1** scripting engine—running natively as a Universal Mach-O binary on **Apple Silicon (`arm64`, macOS 11.0+)** and **Intel (`x86_64`, macOS 10.15 Catalina+)**.

> **Documentation & Guides**: [Project Wiki (`WIKI.md`)](WIKI.md) • [User & Developer Guide (`GUIDE.md`)](GUIDE.md) • [Changelog (`CHANGELOG.md`)](CHANGELOG.md) • [Engineering Notes (`DOCNOTE.md`)](DOCNOTE.md) • [Technical Spec (`SPEC.md`)](SPEC.md) • [Third-Party Notices (`THIRD_PARTY_NOTICES.md`)](THIRD_PARTY_NOTICES.md)

---

## Key Features (`v1.2.0`)

- **Scintilla 5.7.0 & Lexilla 5.6.0 (`C++20`)**: Hardware-accelerated editing, multi-selection, hierarchical code folding, smart highlight occurrences, brace matching, configurable tab width / space indentation, and **94 supported languages** across Core, Modern, Data, and Extended cohorts.
- **Automatic Charset Detection (`uchardet 0.0.8`)**: Automatically detects legacy and international file encodings (UTF-8, UTF-16/32 BOM, Shift_JIS, EUC-KR, Big5, GB18030, ISO-8859-1, Windows-1252, and more) cleanly on file open.
- **Perl-Compatible Regex Search & Replace (`PCRE2 10.45`)**: Full Unicode/UCP PCRE2 pattern matching in Find, Replace, Count, Mark All, and Smart Highlight with bounded ReDoS protection (`match_limit = 50,000`, `depth_limit = 250`).
- **Side-by-Side Document Compare (`Differ 1.4.6`)**: Compare any two open tabs side-by-side (`Compare With Active Tab` context menu or `Compare Documents...`) with line numbers, added/removed/modified highlighting, `Only Changes` filter, and swap button.
- **Sandboxed Markdown Live Preview (`cmark-gfm 0.29.0.gfm.12`)**: Split-pane GFM preview (`⌥⌘M`) supporting tables, task lists, strikethrough, autolinks, active theme CSS synchronization, strict CSP, `CMARK_OPT_UNSAFE` disabled, and JavaScript disabled in `WKWebView`.
- **Tree-Sitter AST Symbol Outline (`tree-sitter 0.27.2`, `⌥⌘O`)**: Parallel AST sidebar for **Swift, C/C++, Python, JavaScript/TypeScript, Lua, JSON, and Rust** with live symbol filtering and click-to-jump navigation.
- **Native Spelling & Git Gutter Integrations**: Real-time AppKit `NSSpellChecker` squiggles (`⌥⌘;`, Indicator `9`) with right-click suggestions, plus asynchronous `/usr/bin/git` CLI diff bars in Scintilla Margin `3` and branch status in the footer.
- **Lua 5.5.1 + `LPeg 1.1.0` & `luautf8 0.3.0` (`⌥⌘L`)**: Automate buffer edits cleanly with full PEG pattern parsing and Unicode UTF-8 string utilities inside an isolated Lua sandbox (`lfs` disabled).
- **Catalina 10.15+ Universal Architecture**: Dual `x86_64` (`minos 10.15`) + `arm64` (`11.0`) Mach-O binary with dedicated `CatalinaAppRunner` and `CatalinaCompat` UI adapters and **zero third-party runtime `.dylib` dependencies**.
- **Full Bilingual UI (`English` & `Bahasa Indonesia`)**: Reactive live translation across menus, editor right-click context menus, status bar, preferences, crash recovery, compare/outline panes, and tools dialogs.
- **Developer & Security Tools Hub (`⌃⌘T`)**:
  - **Hashes & File Checksum**: MD5, SHA-1, SHA-256, SHA-384, SHA-512, IEEE 802.3 CRC32, memory-mapped file hashing, and two-file byte comparison.
  - **Encryption**: AES-256-GCM with PBKDF2-HMAC-SHA256 (`100,000` iterations, random 16-byte salt, `NPMENC01:`) and password strength evaluation.
  - **Developer Converters**: JSON Pretty/Minify, XXE-hardened XML Format/Minify, HTML/CSS/JS Format & Minify, Base64URL-aware JWT Decoder, UUID v4, Epoch <-> ISO 8601, Base64, URL (RFC 3986), HTML Entities, Quoted-Printable, ASCII <-> HEX, and Base 2/8/10/16 conversions.
- **Data Loss Prevention & Crash Recovery**: Unsaved-changes guard on close/quit plus periodic background atomic snapshots (`0700` dir / `0600` files) verified with SHA-256 checksums (`CrashRecoverySheet`).

---

## Download & Checksums (`v1.2.0`)

Prebuilt signed Universal binaries are available via [GitHub Releases](https://github.com/alsyundawy/NotepadMac/releases):

| Package                                | Architecture                 | Size       | SHA-256                                                            |
| :------------------------------------- | :--------------------------- | :--------- | :----------------------------------------------------------------- |
| `NotepadMac-1.2.0-macOS-Universal.dmg` | Universal (`x86_64`/`arm64`) | `11.2 MiB` | `b7ebaf485b10401bdc43599e8b1de626dfa67015d9746a5d14ba461fefbfb30d` |
| `NotepadMac-1.2.0-macOS-Universal.zip` | Universal (`x86_64`/`arm64`) | `10.1 MiB` | `7ad4ec42737710aa082fb19107b33c3bfaff0832695f0b820788dd9ed47a478f` |

See the complete walkthrough and keyboard shortcut table in [GUIDE.md](GUIDE.md).

---

## Security Architecture & Mitigations

NotepadMac is engineered with memory safety and modern macOS sandboxing invariants:

| Advisory / CVE     | Description                                                 | Target / Component           | NotepadMac Mitigation & Immunity                                                                                         |
| :----------------- | :---------------------------------------------------------- | :--------------------------- | :----------------------------------------------------------------------------------------------------------------------- |
| **CVE-2025-15556** | WinGUp updater integrity flaw without XML signatures        | Notepad++ (prior to 8.8.9)   | **Immune**: NotepadMac does not use WinGUp. Update checks run via read-only HTTPS GitHub Releases API queries.           |
| **CVE-2025-49144** | Insecure executable search path / installer binary planting | Notepad++ (prior to 8.8.1)   | **Immune**: macOS Mach-O bundles load from sandboxed `/Applications` with standard `.dmg` drag-and-drop.                 |
| **CVE-2026-73250** | Installer and Windows component search path hijacking       | Windows Installers           | **Immune**: Irrelevant on macOS. Standard signed AppKit bundles with no dynamic CWD library searching.                   |
| **CVE-2026-52884** | Path traversal in `isInTrustedDirectory()` Run Dialog       | Notepad++ (prior to 8.9.6.2) | **Immune**: Disk tab rename strictly rejects path separators (`/` / `\`) and canonicalizes URLs within parent folder.    |
| **CWE-119 / 787**  | Buffer overflow / memory corruption                         | C/C++ text parsers           | **Immune**: Scintilla 5.7.0 & Lexilla 5.6.0 run with memory-safe C++20 abstractions; XML parses block external entities. |

---

## Building from Source & Running Verification Tests

Requirements: macOS with Xcode / Command Line Tools (`/usr/bin/clang`, `swift`). No external Homebrew libraries are linked into the app binary.

```bash
# Run Swift + C++/Lexilla + Lua empirical test suite
CC=/usr/bin/clang CXX=/usr/bin/clang++ ./scripts/test-runner.sh

# Build Universal .app (arm64 11.0+ & x86_64 10.15 Catalina+) and .zip
CC=/usr/bin/clang CXX=/usr/bin/clang++ ./scripts/build-app.sh

# Build Compressed Universal Disk Image (.dmg)
./scripts/build-dmg.sh
```

---

## Third-Party Credits & Acknowledgments

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, ALSYUNDAWY IT SOLUTION.
- **Scintilla (v5.7.0) & Lexilla (v5.6.0)** — Neil Hodgson & Contributors (HPND License).
- **Lua Programming Language (v5.5.1)** — Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo / PUC-Rio (MIT License).
- **SparkNotePad** — Harry Dertin Sutisna Alsyundawy & ALSYUNDAWY IT SOLUTION (GPLv3).
- **NotepadNext** — Alexey Shcherbakov & Contributors (GPLv3).
- **Notepad++** — Don Ho & Notepad++ Contributors (GPLv3).
- **Notepad--** — cxasm & Contributors (GPLv3).
- **Notepad2 / Notepad3 / Notepad4** — Florian Balmer, Kai Liu, Rizonesoft, Zufuliu (BSD-3-Clause).
- **Apple Inc.** — AppKit, SwiftUI, CryptoKit, and macOS Platform SDKs.

---

## License

NotepadMac is free software: you can redistribute it and/or modify it under the terms of the **GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version**.

See [LICENSE](LICENSE) for the full license text.
