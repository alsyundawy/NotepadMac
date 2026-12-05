<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

<p align="center">
  <a href="https://github.com/alsyundawy/NotepadMac">
    <img src="Resources/AppIcon.iconset/icon_256x256.png" width="128" height="128" alt="NotepadMac Native macOS Application Icon" />
  </a>
</p>

<h1 align="center">NotepadMac</h1>

<p align="center">
  <b>NotepadMac — Fast, lightweight native macOS source &amp; text editor built with SwiftUI, AppKit, Scintilla Cocoa 5.7.0 &amp; Lexilla 5.6.0.</b><br>
  <i>Engineered as a Universal Mach-O binary (<code>arm64</code> Apple Silicon 11.0+ &amp; <code>x86_64</code> Intel 10.15 Catalina+) with zero external <code>.dylib</code> dependencies and embedded sandboxed Lua 5.5.1</i>
</p>

<p align="center">
  <b>English</b> &nbsp;|&nbsp; <a href="README-id.md"><b>Bahasa Indonesia</b></a>
</p>

<p align="center">
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest"><img src="https://img.shields.io/badge/Release-v1.2.0-2ea44f?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release v1.2.0"></a>
  <a href="https://github.com/alsyundawy/NotepadMac"><img src="https://img.shields.io/badge/Platform-macOS%2010.15%E2%80%9326.x%20(Universal)-000000?style=for-the-badge&logo=apple&logoColor=white" alt="Supported macOS Platforms"></a>
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Standard-Swift%205.9%2B%20%7C%20ISO%20C%2B%2B20-00599C?style=for-the-badge&logo=swift&logoColor=white" alt="Swift and C++20 Standard"></a>
  <a href="https://developer.apple.com/xcode/swiftui/"><img src="https://img.shields.io/badge/Framework-SwiftUI%20%2B%20AppKit-F05138?style=for-the-badge&logo=apple&logoColor=white" alt="SwiftUI and AppKit"></a>
  <a href="https://www.scintilla.org"><img src="https://img.shields.io/badge/Engine-Scintilla%205.7.0%20%2B%20Lexilla%205.6.0-8957e5?style=for-the-badge" alt="Scintilla 5.7.0 + Lexilla 5.6.0 (94 Languages)"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=for-the-badge" alt="GPL-3.0 License"></a>
  <a href="https://github.com/alsyundawy/NotepadMac/actions"><img src="https://img.shields.io/badge/CI%2FCD-Build%20%7C%20CodeQL%20%7C%20MegaLinter-success?style=for-the-badge&logo=githubactions&logoColor=white" alt="CI/CD Status"></a>
</p>

<p align="center">
  <b>NotepadMac</b> is a native, security-hardened macOS text &amp; source code editor combining the hardware-accelerated <b>Scintilla Cocoa 5.7.0</b> and <b>Lexilla 5.6.0</b> engines (<b>94 programming languages</b>, <b>15 built-in developer themes</b>) with clean SwiftUI / AppKit chrome and attached <code>NotepadNext</code>-inspired top-rounded tabs — with zero Electron or browser-based editor overhead.
</p>

<p align="center">
  Statically compiled with <code>uchardet 0.0.8</code> charset detection, ReDoS-bounded <code>PCRE2 10.45</code> regex, <code>Differ 1.4.6</code> side-by-side document compare, sandboxed <code>cmark-gfm</code> Markdown live preview, <code>tree-sitter 0.27.2</code> AST symbol outline across 7 grammars, sandboxed <b>Lua 5.5.1</b> scripting with <code>LPeg 1.1.0</code> + <code>luautf8 0.3.0</code>, native AppKit <code>NSSpellChecker</code>, asynchronous <code>/usr/bin/git</code> gutter indicators, AES-256-GCM cryptography &amp; developer utilities, and bilingual EN/ID localization (259 keys).
</p>

<p align="center">
  <a href="#downloads--artifact-catalogs">
    <img src="https://img.shields.io/badge/Download_Artifacts-v1.2.0-238636?style=for-the-badge&logo=cloudsmith&logoColor=white" alt="Download Artifacts">
  </a>
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest">
    <img src="https://img.shields.io/badge/Releases_%26_Changelog-GitHub-0284c7?style=for-the-badge&logo=github&logoColor=white" alt="Releases and Changelog">
  </a>
  <a href="https://www.scintilla.org">
    <img src="https://img.shields.io/badge/Engine_Heritage-Scintilla_%26_Lexilla-orange?style=for-the-badge&logo=cplusplus&logoColor=white" alt="Scintilla Heritage">
  </a>
  <a href="WIKI.md">
    <img src="https://img.shields.io/badge/Documentation-Project_Wiki-6f42c1?style=for-the-badge&logo=gitbook&logoColor=white" alt="Project Wiki">
  </a>
  <a href="https://github.com/alsyundawy/NotepadMac/issues">
    <img src="https://img.shields.io/badge/Report_Issue-GitHub_Issues-red?style=for-the-badge&logo=github&logoColor=white" alt="Report Issue">
  </a>
</p>

---

> Lead Developer &amp; Maintainer:<br>
> **[`HARRY DERTIN SUTISNA ALSYUNDAWY (@alsyundawy)`](https://github.com/alsyundawy)** — [`ALSYUNDAWY IT SOLUTION`](https://alsyundawy.com)<br>
>
> 🍏 **[`Latest Releases (v1.2.0)`](https://github.com/alsyundawy/NotepadMac/releases/latest)** &nbsp;|&nbsp;
> 📚 **[`Project Wiki (WIKI.md)`](WIKI.md)** &nbsp;|&nbsp;
> 📘 **[`User Guide (GUIDE.md)`](GUIDE.md)** &nbsp;|&nbsp;
> 📖 **[`Release DocNotes (DOCNOTE.md)`](DOCNOTE.md)** &nbsp;|&nbsp;
> 🛠️ **[`Technical Spec (SPEC.md)`](SPEC.md)** &nbsp;|&nbsp;
> 📜 **[`Changelog (CHANGELOG.md)`](CHANGELOG.md)** &nbsp;|&nbsp;
> 🧾 **[`Third-Party Notices (THIRD_PARTY_NOTICES.md)`](THIRD_PARTY_NOTICES.md)** &nbsp;|&nbsp;
> 🐛 **[`Issue Tracker`](https://github.com/alsyundawy/NotepadMac/issues)** &nbsp;|&nbsp;
> 💖 **[`Support via PayPal`](https://www.paypal.me/alsyundawy)**

---

> [!IMPORTANT]
>
> ### ⚠️ Architectural Heritage, Engine Invariants & Legal Notice
>
> **Core Editing Invariant**<br>
> NotepadMac is natively bound to **Scintilla Cocoa 5.7.0** and **Lexilla 5.6.0** via [ScintillaBridge.mm](Sources/ScintillaCocoa/cocoa/ScintillaBridge.mm). It will never replace the native Scintilla editing buffer with Electron, Chromium, or WebView text controls, ensuring fast startup and native macOS responsiveness.
>
> **Independent Native macOS Engineering**<br>
> NotepadMac draws workflow inspiration from [SparkNotePad](https://github.com/alsyundawy/SparkNotePad), NotepadNext, Notepad++, Notepad--, and Notepad2/3/4 while implementing a clean **SwiftUI + AppKit** macOS architecture (`CatalinaCompat` + `CatalinaAppRunner` for macOS 10.15+) with statically linked C11 / C++20 engines and zero third-party `.dylib` runtime dependencies.
>
> **Legal Notice**<br>
> NotepadMac is an independent free and open-source software project distributed under the **GNU General Public License v3.0 or later (`GPL-3.0-or-later`)**; see [LICENSE](LICENSE).

---

## 📜 Architectural Heritage, Security Hardening & Evolution

### Native SwiftUI + Scintilla Architecture (`v1.0.0` -> `v1.2.0`)

NotepadMac combines native macOS AppKit / SwiftUI UI ergonomics with statically linked C/C++ engines compiled under Apple Clang (`/usr/bin/clang` / `/usr/bin/clang++` with `-std=c++20` and C11), maintaining dual-slice Universal binary support (`arm64` minOS `11.0` and `x86_64` minOS `10.15 Catalina`).

### Proactive Security Hardening & Zero-Alert Posture

NotepadMac enforces defensive engineering boundaries across every subsystem (**0 open CodeQL alerts**):

1. **Lua 5.5.1 Sandbox Isolation ([LuaEngine.swift](Sources/NotepadMac/Lua/LuaEngine.swift))**: Strips `os.execute`, `io`, `debug`, `dofile`, `loadfile`, and omits `LuaFileSystem (lfs)` while exposing `lpeg` + `luautf8` safely under instruction execution caps.
2. **ReDoS-Bounded PCRE2 Regex ([PCRE2RegexEngine.swift](Sources/NotepadMac/Editor/PCRE2RegexEngine.swift))**: Enforces `match_limit = 50,000` and `depth_limit = 250` on all 8-bit UTF-8/UCP regex searches and replacements.
3. **Sandboxed Markdown Preview ([MarkdownPreviewRenderer.swift](Sources/NotepadMac/Tools/MarkdownPreviewRenderer.swift))**: Uses strict Content-Security-Policy headers, omits `CMARK_OPT_UNSAFE`, disables JavaScript inside `WKWebView`, and intercepts external links cleanly.
4. **XXE, Path Traversal & Crypto Guards**: Enables `.nodeLoadExternalEntitiesNever` on `XMLDocument` (CWE-611), rejects path separators and relative traversal on disk tab rename (CWE-22), validates `https` links in updates (`CheckUpdateDialogView`), encrypts via **AES-256-GCM + PBKDF2-HMAC-SHA256** (`100,000` iterations, `NPMENC01:` format), and stores atomic autosave recovery snapshots with SHA-256 integrity (`0700` dir / `0600` files).
5. **CodeQL C/C++ Verification (Alerts `#1`–`#3` Fixed)**: Hardened integer arithmetic in `Editor.cxx` & `XPM.cxx` and bounded `TSSymbol` lookahead iteration in [language.h](Sources/CTreeSitter/src/runtime/language.h).

---

## 🧭 Navigation

- [Architectural Heritage, Security Hardening & Evolution](#-architectural-heritage-security-hardening--evolution)
- [Project Wiki & Documentation Hub](#-project-wiki--documentation-hub)
- [Overview & Value Proposition](#overview--value-proposition)
- [Key Features & Capabilities Matrix](#key-features--capabilities-matrix)
- [Curated 15 Built-In Developer Themes](#curated-15-built-in-developer-themes)
- [System Architecture & Component Topology](#system-architecture--component-topology)
- [Downloads & Artifact Catalogs](#downloads--artifact-catalogs)
- [macOS Gatekeeper & Quarantine Removal](#macos-gatekeeper--quarantine-removal)
- [Developer Setup, Building & CI Verification](#developer-setup-building--ci-verification)
- [Changelog](#changelog)
- [Upstream Credits & Attribution](#upstream-credits--attribution)
- [Frequently Asked Questions (FAQ)](#frequently-asked-questions-faq)
- [📬 Maintainer & Contact](#-maintainer--contact)
- [💖 Support & Donations](#-support--donations)
- [License](#license)

---

## 📚 Project Wiki & Documentation Hub

All engineering, user, specification, and release documents are maintained in-repo alongside GitHub Pages (`jekyll-gh-pages.yml`):

| Section | Document                                                                 | Focus & Scope                                                             |
| :-----: | :----------------------------------------------------------------------- | :------------------------------------------------------------------------ |
| **01**  | [Project Wiki Hub (`WIKI.md`)](WIKI.md)                                  | Architecture layers, build matrix, CI quality gates, quick references     |
| **02**  | [User & Developer Guide (`GUIDE.md`)](GUIDE.md)                          | Complete shortcuts table, 15 themes, Lua 5.5.1 + LPeg APIs, Tools Hub     |
| **03**  | [Engineering Release Notes (`DOCNOTE.md`)](DOCNOTE.md)                   | Static engine stack, CWE hardening, SHA-256 checksums, `compile_commands` |
| **04**  | [Technical Spec (`SPEC.md`)](SPEC.md)                                    | All 94 Lexilla languages, tab bar geometry, UI boundaries & invariants    |
| **05**  | [Changelog (`CHANGELOG.md`)](CHANGELOG.md)                               | Version history across `1.0.0`, `1.1.0`, and `1.2.0`                      |
| **06**  | [Third-Party Notices (`THIRD_PARTY_NOTICES.md`)](THIRD_PARTY_NOTICES.md) | Static C/C++/Swift dependencies and GPL-compatible licenses               |

---

## Overview & Value Proposition

1. **Pure Native macOS Performance**: Built directly on AppKit, SwiftUI, and C++20 Scintilla without Electron/Chromium memory bloat.
2. **Zero External `.dylib` Linkage**: Every static dependency compiles into `NotepadMac` (`otool -L` links strictly against `/usr/lib/` and `/System/Library/Frameworks/`).
3. **Broad macOS Compatibility (`10.15–26.x`)**: Dual-architecture Universal binary supporting Intel macOS `10.15 Catalina+` (`CatalinaCompat` + `CatalinaAppRunner`) and Apple Silicon (`arm64` `11.0+`).
4. **Offline-First Security Tools**: Hashing, MIME/radix conversions, JWT inspection, AES-256-GCM encryption, diff compare, AST symbol outline, and Lua automation execute strictly on-device with zero telemetry.

---

## Key Features & Capabilities Matrix

| Feature                                  | Capability Description                                                                                                         |              Shortcut               |
| :--------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------- | :---------------------------------: |
| **Scintilla 5.7.0 & Lexilla 5.6.0**      | Hardware-accelerated editing, multi-selection, folding, smart highlight, brace matching across **94 programming languages**    |          Status Bar Switch          |
| **Attached `NotepadNext` Tab Strip**     | `TopRoundedRectangle` (`6 pt` top corners only), inset `2 pt` top accent stripe, `30 pt` uniform height, custom tab colors     |         `⌘N` / `⌘W` / `⇧⌘R`         |
| **Automatic Charset Detection**          | Statistical encoding detection via `uchardet 0.0.8` + UTF BOM fast-paths (Shift_JIS, EUC-KR, Big5, GB18030, ISO-8859-1, UTF-8) |         File Open / Status          |
| **PCRE2 10.45 Regex Search & Mark**      | Full Unicode/UCP PCRE2 Find, Replace, Count, Mark All, bookmarks (Margin `1`), with `50k` match / `250` depth ReDoS caps       |    `⌘F` / `⌥⌘F` / `⇧⌘M` / `⇧⌘F`     |
| **Side-by-Side Document Compare**        | Myers line diff viewer via `Differ 1.4.6` with cached diff updates, `Only Changes` filter, and side swap button                |       `Compare Documents...`        |
| **Sandboxed Markdown Live Preview**      | Split-pane GFM preview (`cmark-gfm`) with tables, task lists, strikethrough, theme CSS sync, strict CSP, and disabled JS       |                `⌥⌘M`                |
| **Tree-Sitter AST Symbol Outline**       | Parallel AST symbol extraction across 7 MIT grammars (**Swift, C/C++, Python, JS/TS, Lua, JSON, Rust**) with search & jump     |                `⌥⌘O`                |
| **Lua 5.5.1 + `LPeg` & `luautf8`**       | Isolated Lua automation sandbox (`package.preload`) manipulating active buffers safely without filesystem/shell escape         |                `⌥⌘L`                |
| **Native Spellcheck (`NSSpellChecker`)** | Indicator `9` squiggles skipping underscores/URLs/camelCase with UTF-8 offsets and right-click spelling suggestions            |                `⌥⌘;`                |
| **Async Git CLI Gutter & Branch Badge**  | Non-blocking timeout-guarded `/usr/bin/git` Margin `3` added/modified/deleted indicators plus active branch badge in footer    |              Automatic              |
| **Developer & Security Tools Hub**       | MD5/SHA-1/256/384/512/CRC32, memory-mapped file compare, AES-256-GCM PBKDF2, Base64/URL/MIME, JSON/XML/HTML/CSS/JS, JWT, UUID  | `⌃⌘T` / `H` / `M` / `C` / `E` / `D` |
| **Crash Recovery & Close Guard**         | Unsaved-changes confirmation on close/quit plus periodic SHA-256 atomic snapshots (`0700`/`0600`) with interactive restore     |        Automatic (`10 sec`)         |
| **Full Bilingual UI (`EN` & `ID`)**      | Live reactive localization across **259 synchronized English & Indonesian keys** (menus, status bar, preferences, dialogs)     |         Preferences (`⌘,`)          |

---

## Curated 15 Built-In Developer Themes

NotepadMac ships with **15 built-in dark and light themes** defined in [Theme.swift](Sources/NotepadMac/Themes/Theme.swift):

```text
SparkNotePad Light   SparkNotePad Dark    One Dark Pro        Dracula            Monokai
GitHub Light         Solarized Light      Catppuccin Mocha    Catppuccin Latte   Tokyo Night
Nord Dark            Gruvbox Dark         GitHub Dark         Solarized Dark     Ayu Dark
```

All RGB colors are converted safely to Scintilla BGR integer values via `scintillaColorRef` (`BBGGRR`) across Margins, Caret, Selection, Indent Guides, and all 94 Lexilla syntax profiles in [ScintillaEditorRepresentable+SyntaxStyling.swift](Sources/NotepadMac/Editor/ScintillaEditorRepresentable+SyntaxStyling.swift).

---

## System Architecture & Component Topology

```text
┌────────────────────────────────────────────────────────────────────────────┐
│                           NotepadMac Application                           │
│                                                                            │
│  ┌────────────────────────────────┐  ┌──────────────────────────────────┐  │
│  │ SwiftUI Chrome & CatalinaCompat│  │   ScintillaCocoa (Core View)     │  │
│  │ - TabBar, Toolbar, StatusBar   │  │   - Scintilla 5.7.0 (Cocoa C++20)│  │
│  │ - CatalinaAppRunner (10.15+)   │  │   - Lexilla 5.6.0 (94 Lexers)    │  │
│  └───────────────┬────────────────┘  └────────────────┬─────────────────┘  │
│                  ▼                                    ▼                    │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │              Statically Linked C / C++20 / Swift Services            │  │
│  │  - CLua 5.5.1 + CLuaExtensions (LPeg 1.1.0, luautf8 0.3.0)          │  │
│  │  - CUchardet (uchardet 0.0.8)    - CPCRE2 (PCRE2 10.45 ReDoS-safe)   │  │
│  │  - CMarkdown (cmark-gfm CSP)     - CTreeSitter (0.27.2, 7 grammars)  │  │
│  │  - DocumentDiffService (Differ)  - GitGutterService (/usr/bin/git)   │  │
│  │  - SpellCheckService (AppKit)    - CryptoKit AES-256-GCM / Recovery  │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────┘
```

---

## Downloads & Artifact Catalogs

Official prebuilt Universal macOS packages for **v1.2.0** are published via [GitHub Releases](https://github.com/alsyundawy/NotepadMac/releases/tag/v1.2.0):

| Platform             | Target Architecture                 | Format | Artifact File                                                                                                                                  | Size       | SHA-256 Checksum                                                   |
| :------------------- | :---------------------------------- | :----: | :--------------------------------------------------------------------------------------------------------------------------------------------- | :--------- | :----------------------------------------------------------------- |
| **macOS Universal**  | `arm64` (11.0+) + `x86_64` (10.15+) | `.dmg` | [NotepadMac-1.2.0-macOS-Universal.dmg](https://github.com/alsyundawy/NotepadMac/releases/download/v1.2.0/NotepadMac-1.2.0-macOS-Universal.dmg) | `11.2 MiB` | `b7ebaf485b10401bdc43599e8b1de626dfa67015d9746a5d14ba461fefbfb30d` |
| **macOS Universal**  | `arm64` (11.0+) + `x86_64` (10.15+) | `.zip` | [NotepadMac-1.2.0-macOS-Universal.zip](https://github.com/alsyundawy/NotepadMac/releases/download/v1.2.0/NotepadMac-1.2.0-macOS-Universal.zip) | `10.1 MiB` | `7ad4ec42737710aa082fb19107b33c3bfaff0832695f0b820788dd9ed47a478f` |
| **macOS App Bundle** | `arm64` + `x86_64`                  | `.app` | `NotepadMac.app`                                                                                                                               | —          | Universal Mach-O Fat Binary (`x86_64 arm64`)                       |

---

## macOS Gatekeeper & Quarantine Removal

Because prebuilt open-source releases use ad-hoc deep code signing (`codesign --force --deep --sign -`), if macOS prompts on first launch, either Control-click `NotepadMac.app` -> **Open**, or clear the quarantine attribute via Terminal:

```bash
xattr -cr /Applications/NotepadMac.app
```

---

## Developer Setup, Building & CI Verification

### Build Prerequisites

- **macOS** with Xcode or Apple Command Line Tools (`/usr/bin/clang`, `/usr/bin/clang++`, `swift`)
- Optional Icon Generator / Linters: Python 3 (`Pillow`), `swiftlint`, `shellcheck`, `shfmt`, `yamllint`, `actionlint`, `trunk`

### Building from Source & Running Verification

```bash
# 1. Clone the repository
git clone https://github.com/alsyundawy/NotepadMac.git
cd NotepadMac

# 2. Run empirical engine & unit verification (all 94 Lexilla languages + bridges)
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=1 ./scripts/test-runner.sh

# 3. Build Universal .app (arm64 11.0+ & x86_64 10.15+) and .zip
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=1 ./scripts/build-app.sh

# 4. Package compressed Universal .dmg (verified via hdiutil verify)
./scripts/build-dmg.sh

# 5. Run code quality & linter gates
swiftlint lint --strict
trunk check --all --ci
```

---

## Changelog

Full chronological release history is documented in [CHANGELOG.md](CHANGELOG.md).

### `[v1.2.0]` — Zero-Dylib Static Toolchain Expansion & CodeQL Audit (`2026-12-06`)

- Added static `CUchardet` (`uchardet 0.0.8`), `CPCRE2` (`PCRE2 10.45`), `Differ 1.4.6` Document Compare, `CMarkdown` (`cmark-gfm` CSP preview), `CTreeSitter` (`tree-sitter 0.27.2` + 7 MIT grammars), `CLuaExtensions` (`LPeg 1.1.0` + `luautf8 0.3.0`), `NSSpellChecker`, and async `/usr/bin/git` CLI gutter & branch badge.
- Fixed CodeQL Alert `#3` in `language.h`, `SpellCheckService` underscore-token CI edge case, `DocumentCompareView` `@State` diff caching, `CheckUpdateDialogView` `https` check, Catalina `10.15` menu parity, **259** synchronized EN/ID keys, `346`-entry `compile_commands.json`, and green GitHub CI (`Build Universal`, `CodeQL`, `MegaLinter`, `Deploy Jekyll`).

### `[v1.1.0]` — Scintilla 5.7.0, Lexilla 5.6.0, 94 Languages & Catalina 10.15 Support (`2026-12-05`)

- Upgraded Scintilla Cocoa (`5.7.0`) and Lexilla (`5.6.0`), modularized **94 languages**, lowered Intel floor to **macOS 10.15 Catalina** via `CatalinaCompat`, refined top-rounded attached tabs, and fixed CodeQL `#1` & `#2`.

### `[v1.0.0]` — Initial Native Universal macOS Release (`2025-11`)

- Launched SwiftUI + Scintilla Cocoa editor with embedded sandboxed Lua 5.5.1, Mark/Replace hub, AES-256-GCM Developer Tools, SHA-256 crash recovery, tab renaming/coloring, and bilingual EN/ID UI.

---

## Upstream Credits & Attribution

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, [ALSYUNDAWY IT SOLUTION](https://alsyundawy.com).
- **Scintilla (`5.7.0`) & Lexilla (`5.6.0`)** — Neil Hodgson & Contributors (HPND License).
- **Lua (`5.5.1`), `LPeg` (`1.1.0`), `luautf8` (`0.3.0`)** — PUC-Rio & Xavier Wang (`starwing/luautf8`) (MIT License).
- **`uchardet`, `PCRE2`, `Differ`, `cmark-gfm`, `tree-sitter` + 7 MIT Grammars** — Upstream open-source authors ([THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).
- **SparkNotePad / NotepadNext / Notepad++ / Notepad-- / Notepad2 / Notepad3 / Notepad4** — Open-source desktop editor inspirations.
- **Apple Inc.** — AppKit, SwiftUI, CryptoKit, WebKit, and macOS SDKs.

---

## Frequently Asked Questions (FAQ)

### Why choose NotepadMac over Electron-based editors?

NotepadMac runs directly on Swift, AppKit, and Scintilla C++20 without bundling Chromium or Node.js runtimes, launching rapidly with compact `.dmg` size (`11.2 MiB`) and zero external dynamic libraries.

### Does NotepadMac still run on Intel macOS 10.15 Catalina?

Yes. The `x86_64` slice explicitly targets `macOS 10.15` (`minos 10.15`), backed by `CatalinaAppRunner` and `CatalinaCompat` shims, while the `arm64` slice targets `macOS 11.0+` in the same Universal binary.

### Does NotepadMac support macOS Dark Mode and developer themes?

Yes. NotepadMac adapts seamlessly to macOS Light and Dark appearances and provides **15 built-in developer themes** switchable from the Status Bar or **Preferences (`⌘,`)**.

---

## 📬 Maintainer & Contact

- **Lead Maintainer**: **HARRY DERTIN SUTISNA ALSYUNDAWY** — [`ALSYUNDAWY IT SOLUTION`](https://alsyundawy.com)
- **Official Website**: [`https://alsyundawy.com`](https://alsyundawy.com)
- **GitHub Profile**: [`https://github.com/alsyundawy`](https://github.com/alsyundawy)
- **Email**: [`alsyundawy@gmail.com`](mailto:alsyundawy@gmail.com)
- **Telegram / X (Twitter)**: [`@alsyundawy`](https://t.me/alsyundawy) &nbsp;|&nbsp; [`@alsyundawy`](https://x.com/alsyundawy)
- **Repository**: [`https://github.com/alsyundawy/NotepadMac`](https://github.com/alsyundawy/NotepadMac)

---

## 💖 Support & Donations

If **NotepadMac** boosts your productivity on macOS, consider supporting its ongoing development:

### 💳 International Donations: PayPal

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://www.paypal.me/alsyundawy)

- **PayPal Link**: [`https://www.paypal.me/alsyundawy`](https://www.paypal.me/alsyundawy)

### 🇮🇩 Domestic Donations (Indonesia): QRIS

Scan the QRIS barcode using any Indonesian banking application (BCA, Mandiri, BRI, BNI, BSI, CIMB Niaga, Permata) or e-wallet (GoPay, OVO, DANA, LinkAja, ShopeePay):

![QRIS Donation Barcode - ALSYUNDAWY](https://github.com/user-attachments/assets/a0126f28-6dde-43da-ba14-d7c9a27de0df)

- **Merchant**: **ALSYUNDAWY**
- **NMID**: **`ID1020021153676`**

---

## License

This program is free software; you can redistribute it and/or modify it under the terms of the **GNU General Public License v3.0 (GPL-3.0-or-later)** as published by the Free Software Foundation. See the full license text in [LICENSE](LICENSE).

```text
NotepadMac
Copyright (C) 2025-2026 Harry Dertin Sutisna Alsyundawy (@alsyundawy)
ALSYUNDAWY IT SOLUTION <https://alsyundawy.com>

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.
```
