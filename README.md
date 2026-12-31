<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

<p align="center">
  <a href="https://github.com/alsyundawy/NotepadMac">
    <img src="Resources/AppIcon.iconset/icon_256x256.png" width="128" height="128" alt="NotepadMac Native macOS Application Icon" />
  </a>
</p>

<h1 align="center">NotepadMac</h1>

<p align="center">
  <b>NotepadMac — Lightweight, blazing-fast native macOS source &amp; text editor built with SwiftUI, AppKit, Scintilla Cocoa 5.7.0 &amp; Lexilla 5.6.0.</b><br>
  <i>Engineered as a Universal Mach-O binary (<code>arm64</code> Apple Silicon 11.0+ &amp; <code>x86_64</code> Intel 10.15 Catalina+) with zero external <code>.dylib</code> dependencies and embedded sandboxed Lua 5.5.1</i>
</p>

<p align="center">
  <b>English</b> &nbsp;|&nbsp; <a href="README-id.md"><b>Bahasa Indonesia</b></a>
</p>

<p align="center">
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest"><img src="https://img.shields.io/badge/Release-v1.4.0-2ea44f?style=for-the-badge&logo=github&logoColor=white" alt="Latest Release v1.4.0"></a>
  <a href="https://github.com/alsyundawy/NotepadMac"><img src="https://img.shields.io/badge/Platform-macOS%2010.15%E2%80%9326.x%20(Universal)-000000?style=for-the-badge&logo=apple&logoColor=white" alt="Supported macOS Platforms"></a>
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Standard-Swift%205.9%2B%20%7C%20ISO%20C%2B%2B20-00599C?style=for-the-badge&logo=swift&logoColor=white" alt="Swift and C++20 Standard"></a>
  <a href="https://developer.apple.com/xcode/swiftui/"><img src="https://img.shields.io/badge/Framework-SwiftUI%20%2B%20AppKit-F05138?style=for-the-badge&logo=apple&logoColor=white" alt="SwiftUI and AppKit"></a>
  <a href="https://www.scintilla.org"><img src="https://img.shields.io/badge/Engine-Scintilla%205.7.0%20%2B%20Lexilla%205.6.0-8957e5?style=for-the-badge" alt="Scintilla 5.7.0 + Lexilla 5.6.0 (161 Languages / 139 Lexers)"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-blue?style=for-the-badge" alt="GPL-3.0 License"></a>
  <a href="https://github.com/alsyundawy/NotepadMac/actions"><img src="https://img.shields.io/badge/CI%2FCD-Build%20%7C%20Security%20%7C%20SBOM%20%7C%20CodeQL-success?style=for-the-badge&logo=githubactions&logoColor=white" alt="CI/CD Status"></a>
</p>

<p align="center">
  <b>NotepadMac</b> is a fast, lightweight, security-hardened native text and source code editor for macOS built with SwiftUI, AppKit, and the hardware-accelerated <b>Scintilla Cocoa 5.7.0 / Lexilla 5.6.0</b> engines (<b>161 languages</b> covering all <b>139 / 139 compiled Lexilla lexers</b>, <b>15 built-in developer themes</b>) with clean attached <code>NotepadNext</code>-inspired top-rounded tabs and zero Electron or browser-editor overhead.
</p>

<p align="center">
  Engineered as an offline-first macOS native suite, it includes direct Finder file opening &amp; Drag-and-Drop integration, statistical <code>uchardet 0.0.8</code> charset detection, ReDoS-bounded <code>PCRE2 10.45</code> regex, <code>Differ 1.4.6</code> visual diff compare, CSP-hardened <code>cmark-gfm</code> Markdown preview, <code>tree-sitter 0.27.2</code> AST symbol outline (7 MIT grammars), sandboxed <b>Lua 5.5.1</b> scripting with <code>LPeg 1.1.0</code> + <code>luautf8 0.3.0</code>, native <code>NSSpellChecker</code>, async <code>/usr/bin/git</code> gutter indicators, AES-256-GCM cryptography &amp; developer utilities, and synchronized bilingual EN/ID UI (261 keys).
</p>

<p align="center">
  <a href="#downloads--artifact-catalogs">
    <img src="https://img.shields.io/badge/Download_Artifacts-v1.4.0-238636?style=for-the-badge&logo=cloudsmith&logoColor=white" alt="Download Artifacts">
  </a>
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest">
    <img src="https://img.shields.io/badge/Releases_%26_Changelog-GitHub-0284c7?style=for-the-badge&logo=github&logoColor=white" alt="Releases and Changelog">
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
> 🍏 **[`Latest Releases (v1.4.0)`](https://github.com/alsyundawy/NotepadMac/releases/latest)** &nbsp;|&nbsp;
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
> NotepadMac shares design ergonomics with its sibling project [SparkNotePad](https://github.com/alsyundawy/SparkNotePad) alongside NotepadNext, Notepad++, Notepad--, and Notepad2/3/4, implementing a pure **SwiftUI + AppKit** macOS architecture (`CatalinaCompat` + `CatalinaAppRunner` for macOS 10.15+) with statically linked C17 / C++20 engines and zero third-party `.dylib` runtime dependencies.
>
> **Legal Notice**<br>
> NotepadMac is an independent free and open-source software project distributed under the **GNU General Public License v3.0 or later (`GPL-3.0-or-later`)**; see [LICENSE](LICENSE).

---

## 📜 Project Provenance, Architectural Heritage & Evolution

### Native SwiftUI + Scintilla Evolution (`v1.0.0` -> `v1.4.0`)

NotepadMac combines native macOS AppKit / SwiftUI UI ergonomics with statically linked C/C++ engines compiled under Apple Clang (`/usr/bin/clang` / `/usr/bin/clang++` with `-std=c++20` and C17), maintaining dual-slice Universal binary support (`arm64` minOS `11.0` and `x86_64` minOS `10.15 Catalina`).

### Proactive Security Hardening & Zero-Alert Posture

1. **Lua 5.5.1 Sandbox Isolation ([LuaEngine.swift](Sources/NotepadMac/Lua/LuaEngine.swift))**: Strips `os.execute`, `io`, `debug`, `dofile`, `loadfile`, and omits `LuaFileSystem (lfs)` while exposing `lpeg` + `luautf8` safely under instruction execution caps (`2M` ops) and a custom **64 MB memory allocator cap** (`lua_new_sandbox_state`).
2. **ReDoS-Bounded PCRE2 Regex ([PCRE2RegexEngine.swift](Sources/NotepadMac/Editor/PCRE2RegexEngine.swift))**: Enforces `match_limit = 50,000` and `depth_limit = 250` on all 8-bit UTF-8/UCP regex searches and replacements.
3. **Sandboxed Responsive Markdown Preview ([MarkdownPreviewRenderer.swift](Sources/NotepadMac/Tools/MarkdownPreviewRenderer.swift))**: Enforces strict CSP headers (`default-src 'none'; style-src 'unsafe-inline'; img-src data:;`), omits `CMARK_OPT_UNSAFE`, disables JavaScript inside `WKWebView`, intercepts external links cleanly, and adapts cleanly across viewport widths (`<meta name="viewport">`).
4. **XXE, Path Traversal, Finder Launch & Crypto Guards**: Enables `.nodeLoadExternalEntitiesNever` on `XMLDocument` (CWE-611), rejects path separators and relative traversal on disk tab rename (CWE-22), sanitizes Finder/CLI external URLs against directories and oversized files, validates `https` links in updates (`CheckUpdateDialogView`), encrypts via **AES-256-GCM + PBKDF2-HMAC-SHA256** (`100,000` iterations, `NPMENC01:` format), and stores atomic recovery snapshots with SHA-256 integrity (`0700` dir / `0600` files).
5. **Supply-Chain & Static Analysis Gates**: Automated CodeQL (`actions`, `c-cpp`, `python`, `swift`), Trivy (`HIGH,CRITICAL`), Semgrep, Gitleaks, CycloneDX 1.5 / SPDX 2.3 SBOMs (`scripts/generate_sbom.sh`), and keyless Cosign verification.

---

## 🧭 Navigation

- [Project Provenance, Architectural Heritage & Evolution](#-project-provenance-architectural-heritage--evolution)
- [Documentation & Wiki Hub](#-documentation--wiki-hub)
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

## 📚 Documentation & Wiki Hub

All engineering, user, specification, and release documents are kept synchronized at `VERSION = 1.4.0` (`scripts/check-version-sync.sh`):

| Chapter | Document                                                                 | Focus & Scope                                                                   |
| :-----: | :----------------------------------------------------------------------- | :------------------------------------------------------------------------------ |
| **01**  | [Project Wiki Hub (`WIKI.md`)](WIKI.md)                                  | Architecture layers, build matrix, CI quality gates, quick references           |
| **02**  | [User & Developer Guide (`GUIDE.md`)](GUIDE.md)                          | Shortcuts table, 15 themes, Finder workflow, Lua 5.5.1 + LPeg API, Tools        |
| **03**  | [Engineering Release Notes (`DOCNOTE.md`)](DOCNOTE.md)                   | Static engine stack, live Lua bridge, 139 lexers / 161 langs, CWE & audit fixes |
| **04**  | [Technical Spec (`SPEC.md`)](SPEC.md)                                    | All 161 Lexilla languages (`139` lexers), tab bar geometry, UI invariants       |
| **05**  | [Changelog (`CHANGELOG.md`)](CHANGELOG.md)                               | Chronological history across `1.0.0`, `1.1.0`, `1.2.0`, `1.3.0`, and `1.4.0`    |
| **06**  | [Third-Party Notices (`THIRD_PARTY_NOTICES.md`)](THIRD_PARTY_NOTICES.md) | Static C/C++/Swift dependencies and GPL-compatible licenses                     |

---

## Overview & Value Proposition

1. **Pure Native macOS Performance**: Built directly on AppKit, SwiftUI, and C++20 Scintilla without Electron/Chromium memory bloat or telemetry.
2. **Zero External `.dylib` Linkage**: Every static dependency compiles directly into `NotepadMac` (`otool -L` links strictly against `/usr/lib/` and `/System/Library/Frameworks/`).
3. **Seamless Finder & macOS `10.15–26.x` Compatibility**: Dual-architecture Universal binary supporting Intel macOS `10.15 Catalina+` (`CatalinaCompat` + `CatalinaAppRunner`) and Apple Silicon (`arm64` `11.0+`), with reliable direct Finder opening across cold and warm launches.
4. **Offline-First Security & Developer Suite**: Hashing, MIME/radix converters, JWT inspection, AES-256-GCM encryption, visual diffing, AST symbol outline, and Lua scripting run strictly on-device.

---

## Key Features & Capabilities Matrix

| Feature                                  | Capability Description                                                                                                              |              Shortcut               |
| :--------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------: |
| **Scintilla 5.7.0 & Lexilla 5.6.0**      | Hardware-accelerated editing, multi-selection, folding, smart highlight across **161 languages (`139 / 139` Lexilla 5.6.0 lexers)** |          Status Bar Switch          |
| **Finder Direct Open & Associations**    | Opens files cleanly from Finder, Drag-and-Drop, and CLI replacing untouched blank tabs without spawning blank duplicate windows     |    Finder / Dock / `open -a` CLI    |
| **Attached `NotepadNext` Tab Strip**     | `TopRoundedRectangle` (`6 pt` top corners only), inset `2 pt` top accent stripe, `30 pt` uniform height, custom tab colors          |         `⌘N` / `⌘W` / `⇧⌘R`         |
| **Automatic Charset Detection**          | Statistical encoding detection via `uchardet 0.0.8` + UTF BOM fast-paths (Shift_JIS, EUC-KR, Big5, GB18030, ISO-8859-1, UTF-8)      |         File Open / Status          |
| **PCRE2 10.45 Regex Search & Mark**      | Full Unicode/UCP PCRE2 Find, Replace, Count, Mark All, bookmarks (Margin `1`), with `50k` match / `250` depth ReDoS caps            |    `⌘F` / `⌥⌘F` / `⇧⌘M` / `⇧⌘F`     |
| **Side-by-Side Document Compare**        | Myers line diff viewer via `Differ 1.4.6` with cached diff updates, `Only Changes` filter, and side swap button                     |       `Compare Documents...`        |
| **Sandboxed Responsive Markdown View**   | Split-pane GFM preview (`cmark-gfm`) with tables, task lists, strikethrough, mobile viewport CSS, strict CSP, and disabled JS       |                `⌥⌘M`                |
| **Tree-Sitter AST Symbol Outline**       | Parallel AST symbol extraction across 7 MIT grammars (**Swift, C/C++, Python, JS/TS, Lua, JSON, Rust**) with search & jump          |                `⌥⌘O`                |
| **Lua 5.5.1 + `LPeg` & `luautf8`**       | Isolated Lua automation sandbox (`package.preload`) manipulating active buffers safely without filesystem/shell escape              |                `⌥⌘L`                |
| **Native Spellcheck (`NSSpellChecker`)** | Indicator `9` squiggles skipping underscores/URLs/camelCase with UTF-8 offsets and right-click spelling suggestions                 |                `⌥⌘;`                |
| **Async Git CLI Gutter & Branch Badge**  | Non-blocking timeout-guarded `/usr/bin/git` Margin `3` added/modified/deleted indicators plus active branch badge in footer         |              Automatic              |
| **Developer & Security Tools Hub**       | MD5/SHA-1/256/384/512/CRC32, file compare, AES-256-GCM PBKDF2, Base64 (full & per-line encode/decode), URL/MIME, JSON/XML/HTML, JWT | `⌃⌘T` / `H` / `M` / `C` / `E` / `D` |
| **Crash Recovery & Close Guard**         | Unsaved-changes confirmation on close/quit plus periodic SHA-256 atomic snapshots (`0700`/`0600`) with interactive restore          |        Automatic (`10 sec`)         |
| **Full Bilingual UI (`EN` & `ID`)**      | Live reactive localization across **261 synchronized English & Indonesian keys** (menus, status bar, preferences, dialogs)          |         Preferences (`⌘,`)          |

---

## Curated 15 Built-In Developer Themes

NotepadMac ships with **15 built-in dark and light themes** defined in [Theme.swift](Sources/NotepadMac/Themes/Theme.swift):

```text
SparkNotePad Light   SparkNotePad Dark    One Dark Pro        Dracula            Monokai
GitHub Light         Solarized Light      Catppuccin Mocha    Catppuccin Latte   Tokyo Night
Nord Dark            Gruvbox Dark         GitHub Dark         Solarized Dark     Ayu Dark
```

All RGB colors are converted safely to Scintilla BGR integer values via `scintillaColorRef` (`BBGGRR`) across Margins, Caret, Selection, Indent Guides, and all 139 unique Lexilla syntax style profiles in [ScintillaEditorRepresentable+SyntaxStyling.swift](Sources/NotepadMac/Editor/ScintillaEditorRepresentable+SyntaxStyling.swift) and [LexerSyntaxStyleMap+Specialized.swift](Sources/NotepadMac/Editor/LexerSyntaxStyleMap+Specialized.swift).

---

## System Architecture & Component Topology

```text
┌────────────────────────────────────────────────────────────────────────────┐
│                           NotepadMac Application                           │
│                                                                            │
│  ┌────────────────────────────────┐  ┌──────────────────────────────────┐  │
│  │ SwiftUI Chrome & CatalinaCompat│  │   ScintillaCocoa (Core View)     │  │
│  │ - TabBar, Toolbar, StatusBar   │  │   - Scintilla 5.7.0 (Cocoa C++20)│  │
│  │ - Finder AppDelegate Queue     │  │   - Lexilla 5.6.0 (161 Langs /   │  │
│  │ - CatalinaAppRunner (10.15+)   │  │     139 Unique Lexers — 100%)    │  │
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

Official production Universal macOS packages for **v1.4.0** are published via [GitHub Releases](https://github.com/alsyundawy/NotepadMac/releases/tag/v1.4.0):

| Platform              | Target Architecture                 | Format  | Artifact File                                                                                                                                  | Verification                               |
| :-------------------- | :---------------------------------- | :-----: | :--------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------------- |
| **macOS Universal**   | `arm64` (11.0+) + `x86_64` (10.15+) | `.dmg`  | [NotepadMac-1.4.0-macOS-Universal.dmg](https://github.com/alsyundawy/NotepadMac/releases/download/v1.4.0/NotepadMac-1.4.0-macOS-Universal.dmg) | Drag-and-drop Installer (`hdiutil verify`) |
| **macOS Universal**   | `arm64` (11.0+) + `x86_64` (10.15+) | `.zip`  | [NotepadMac-1.4.0-macOS-Universal.zip](https://github.com/alsyundawy/NotepadMac/releases/download/v1.4.0/NotepadMac-1.4.0-macOS-Universal.zip) | Portable Universal `.app` Archive          |
| **Release Checksums** | SHA-256 + Keyless Sigstore Bundle   | `.txt`  | [`SHA256SUMS.txt`](https://github.com/alsyundawy/NotepadMac/releases/download/v1.4.0/SHA256SUMS.txt) + `SHA256SUMS.txt.sigstore.json`          | `shasum -a 256 -c` & `cosign verify-blob`  |
| **Supply Chain SBOM** | CycloneDX 1.5 & SPDX 2.3 Manifests  | `.json` | `notepadmac-1.4.0.cdx.json` / `notepadmac-1.4.0.spdx.json`                                                                                     | All 11 Native C/C++/Swift Engines          |

---

## macOS Gatekeeper & Quarantine Removal

Because prebuilt open-source releases use ad-hoc deep code signing (`codesign --force --deep --sign -`), if macOS prompts on first launch, either Control-click `NotepadMac.app` -> **Open**, or clear the quarantine attribute via Terminal:

```bash
xattr -cr /Applications/NotepadMac.app
```

---

## Developer Setup, Building & CI Verification

### Build Prerequisites

- **macOS Build Host / GitHub `macos-latest`**: Xcode or Apple Command Line Tools (`/usr/bin/clang`, `/usr/bin/clang++`, `swift`), Python 3, `swiftlint`
- **Linux / Static Verification Host**: `trunk`, `shellcheck`, `shfmt`, `yamllint`, `cppcheck`, `ruff`

### Building from Source & Running Verification

```bash
# 1. Clone the repository
git clone https://github.com/alsyundawy/NotepadMac.git
cd NotepadMac

# 2. Verify version sync, pinned engine versions & EN/ID i18n parity
bash scripts/check-version-sync.sh
python3 scripts/check_upstream_versions.py --pinned-check
python3 scripts/check_i18n_parity.py

# 3. Run empirical engine & unit verification on macOS (161 language profiles + Finder open + bridges)
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=2 ./scripts/test-runner.sh

# 4. Build Universal .app (arm64 11.0+ & x86_64 10.15+) and .zip on macOS
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=2 ./scripts/build-app.sh

# 5. Package compressed Universal .dmg (verified via hdiutil verify)
./scripts/build-dmg.sh

# 6. Run VM-offloaded static linters (keeps macOS free of background lint daemons)
bash ~/.gemini/config/scripts/vm-exec.sh lint --all
```

---

## Changelog

Full chronological release history is documented in [CHANGELOG.md](CHANGELOG.md).

### `[v1.4.0]` — Full 38-Pillar Audit, Live Lua Selection Bridge, 64 MB Sandbox Allocator, UTF-8/Search/Recovery Fixes & Catalina Menu Parity (`2027-01-01`)

- Replaced `editorGetSelection()` stub and broken append-only `editorReplaceSelection(_:)` with live `ScintillaEditorCoordinator` selection bridge and synchronous main-thread Lua mutations (`editor.setText` / `editor.insertText` / `editor.clear`).
- Added a custom **64 MB memory allocator cap** (`lua_new_sandbox_state` / `lua_close_sandbox_state` in `CLuaBridge.h`) defending against Lua `string.rep` / OOM exhaustion, plus zeroization of derived PBKDF2 key buffers in `CryptoTools.swift`.
- Fixed Scintilla backwards wrap-around search (`ScintillaView.mm` `SCI_SEARCHPREV`), multi-byte UTF-8 boundary stepping in PCRE2 regex navigation (`BADUTFOFFSET`), exact shebang interpreter parsing (`wish`/`ssh`), main-thread `NSSpellChecker` teardown, corrupted recovery snapshot pruning + encoding restoration, read-only save and Lua mutation protection, strict `CheckUpdateDialogView` GitHub URL validation + error icon, uppercase `0X` hex stripping, JWT Base64URL error handling, `quotedPrintableDecode` combining scalars, CRLF copy cleanup, `ToolsDialogView` placeholder/padding/indent/UUID controls, `LuaConsoleSheet` run-state guard, `CatalinaAppRunner` menu parity (localized Help), `Shift_JIS`/`Windows-1252` encoding menu entries, and CI timeout/`action-gh-release v3.1.1` updates.

### `[v1.3.0]` — Direct Finder Open Fix, Full 139/139 Lexilla Lexer Matrix (`161` Languages), Dead-Code & IDE Hardening (`2026-12-24`)

- Fixed Finder/Drag-and-Drop/CLI document opening via `AppDelegate` (`open:urls`, `openFile:`, `openFiles:`), cold-launch queue, SwiftUI `.onOpenURL` + `.handlesExternalEvents`, untouched blank-tab replacement, and expanded `Info.plist` UTIs/extensions.
- Expanded Lexilla 5.6.0 coverage from `94` to **all `139 / 139` compiled native lexers** (**`161` language profiles**) with verified `SciLexer.h` style rules (`LexerSyntaxStyleMap+Specialized.swift`) and enabled Lexilla 5.6.0 folding/syntax properties across Rust, Python, Perl, Raku, F#, Julia, Haskell, Bash, SQL, R, GDScript, and ESCSEQ.
- Removed dead code (`DocumentManager` unused wrappers, `CLuaBridge.h` unused shims, unused UI `@State` fields), wired `MimeTools.base64DecodeByLine(_:)`, parameterized update dialog version strings, removed the synthetic fallback icon generator from `scripts/generate_app_icon.py` so CI/release builds strictly preserve the committed `Resources/AppIcon.icns`, hardened `.vscode/settings.json` (`sourcekit-lsp.disable`, `swift.disableSwiftPackageManagerIntegration`), added `.clangd`/`.clang-tidy`/`.clang-format`, and integrated full CI/Security/SBOM/Cosign workflows.

### `[v1.2.0]` — Static Zero-Dylib Stack: `uchardet`, `PCRE2`, `Differ`, `cmark-gfm`, `tree-sitter`, `LPeg`/`luautf8`, Spelling & Git Gutter (`2026-12-06`)

- Added static `uchardet 0.0.8`, `PCRE2 10.45`, `Differ 1.4.6`, sandboxed `cmark-gfm`, `tree-sitter 0.27.2` AST outline, `LPeg 1.1.0` + `luautf8 0.3.0`, native `NSSpellChecker`, and async `/usr/bin/git` gutter markers.

### `[v1.1.0]` — Scintilla 5.7.0, Lexilla 5.6.0, Catalina 10.15 Support & 38-Pillar Audit (`2026-12-05`)

- Upgraded Scintilla Cocoa (`5.7.0`) and Lexilla (`5.6.0`), lowered Intel floor to **macOS 10.15 Catalina** via `CatalinaCompat`, refined top-rounded attached tabs, and resolved CodeQL `#1` & `#2`.

### `[v1.0.0]` — Initial Native Universal macOS Release (`2025-11`)

- Launched SwiftUI + Scintilla Cocoa editor with embedded sandboxed Lua 5.5.1, Mark/Replace hub, AES-256-GCM Developer Tools, SHA-256 crash recovery, tab renaming/coloring, and bilingual EN/ID UI.

---

## Upstream Credits & Attribution

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, [ALSYUNDAWY IT SOLUTION](https://alsyundawy.com).
- **Scintilla (`5.7.0`) & Lexilla (`5.6.0`)** — Neil Hodgson & Contributors (HPND License).
- **Lua (`5.5.1`), `LPeg` (`1.1.0`), `luautf8` (`0.3.0`)** — PUC-Rio & Xavier Wang (`starwing/luautf8`) (MIT License).
- **`uchardet`, `PCRE2`, `Differ`, `cmark-gfm`, `tree-sitter` + 7 MIT Grammars** — Upstream open-source authors ([THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).
- **SparkNotePad / NotepadNext / Notepad++ / Notepad-- / Notepad2 / Notepad3 / Notepad4** — Open-source desktop editor inspirations.
- **Apple Inc.** — AppKit, SwiftUI, CryptoKit, WebKit, and macOS Platform SDKs.

---

## Frequently Asked Questions (FAQ)

### Why choose NotepadMac over Electron-based editors?

NotepadMac runs directly on Swift, AppKit, and Scintilla C++20 without bundling Chromium or Node.js runtimes, launching rapidly with compact `.dmg` size and zero external dynamic libraries.

### Does NotepadMac still run on Intel macOS 10.15 Catalina?

Yes. The `x86_64` slice explicitly targets `macOS 10.15` (`minos 10.15`), backed by `CatalinaAppRunner` and `CatalinaCompat` shims, while the `arm64` slice targets `macOS 11.0+` in the same Universal binary.

### Why did opening a file from Finder previously show a blank document, and how is it fixed?

Prior to `v1.2.0` updates, `WindowGroup` and `AppDelegate` did not intercept AppKit/SwiftUI external URL events (`application(_:open:)`, `.onOpenURL`, `.handlesExternalEvents`), leaving the default empty `"New 1"` tab active. NotepadMac now queues cold and warm Finder URLs, activates the primary window, validates security-scoped file access, and cleanly replaces an untouched initial empty tab.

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
