# NotepadMac Engineering & Architecture Release Notes (`DOCNOTE.md`)

**Version**: `1.2.0` (Build `2026.12`)
**Release Date**: `2026-12-06`
**Architecture**: Universal Mach-O Binary — Apple Silicon (`arm64`, macOS 11.0+) & Intel (`x86_64`, **macOS 10.15 Catalina+**)

---

## 1. Static Engine & Extension Stack (`v1.2.0`)

- **Core Editing (`Scintilla 5.7.0` + `Lexilla 5.6.0`, `C++20`)**: Hardware-accelerated editing across 94 language profiles with Scintilla Margin `3` Git gutter indicators, Indicator `8` search/mark highlights, and Indicator `9` native spellcheck squiggles.
- **Encoding Detection (`Sources/CUchardet` — `uchardet 0.0.8`)**: Statistical charset classification integrated into `EncodingDetector.detectEncoding` and `DocumentManager.decodeFileData` with UTF BOM fast-paths and confidence gating.
- **Perl-Compatible Regex (`Sources/CPCRE2` — `PCRE2 10.45`)**: 8-bit UTF-8 + Unicode character property (`SUPPORT_UNICODE`) engine backing Find Next/Prev, Replace Next/All, Count, Mark All, and Regex highlights with `match_limit = 50,000` and `depth_limit = 250` ReDoS caps.
- **Side-by-Side Document Compare (`Differ 1.4.6`)**: Myers line diffing rendered side-by-side (`DocumentCompareView`) with `Only Changes` filter, tab context menu trigger (`Compare With Active Tab`), and document swap.
- **Sandboxed Markdown Preview (`Sources/CMarkdown` — `cmark-gfm 0.29.0.gfm.12`)**: Full GFM extensions (`table`, `strikethrough`, `autolink`, `tagfilter`, `tasklist`), strict Content-Security-Policy, omitted `CMARK_OPT_UNSAFE`, JavaScript disabled in `WKWebView`, and external link delegation.
- **AST Symbol Outline (`Sources/CTreeSitter` — `tree-sitter 0.27.2`)**: Parallel incremental AST extraction across 7 bundled MIT grammars (`Swift`, `C/C++`, `Python`, `JavaScript/TypeScript`, `Lua`, `JSON`, `Rust`) with `OutlineGroup`-free Catalina UI (`SymbolOutlineSidebar`) and `SCI_ENSUREVISIBLEENFORCEPOLICY` jump-to-line navigation.
- **Sandboxed Lua 5.5.1 + Extensions (`Sources/CLuaExtensions` — `LPeg 1.1.0`, `luautf8 0.3.0`)**: Preloaded into `package.preload` (`require("lpeg")`, `require("luautf8")`) without `luaopen_utf8` symbol collisions and with `lfs` omitted for strict sandbox isolation.
- **Native Spelling & Git CLI Gutter**: AppKit `NSSpellChecker` with dynamic `NSMenuDelegate` right-click suggestions + UTF-8 byte translation, plus timeout-guarded async `/usr/bin/git` CLI (`diff --unified=0`, `symbolic-ref --short HEAD`) without `libgit2` overhead.

- **Scintilla Cocoa 5.7.0**:
  - Updated all core `include/`, `src/`, and `cocoa/` sources to upstream Scintilla 5.7.0 (`C++20`), including scroll-before-start bounds fixes, `SC_MULTIPASTE_EACH` handling, thin indicator drawing improvements, and updated `ScintillaBridge.mm` (`ScintillaSetLexer` cleanly resets to `nullptr` when switching back to Plain Text).
  - Preserved full **macOS 10.15 Catalina** compatibility in `PlatCocoa.mm` and `ScintillaCocoa.mm` using `@available(macOS 11.0, *)` availability guards around newer AppKit APIs (`imageWithSystemSymbolName:`, `NSBezelStyleAccessory`, `allowsAutomaticWindowTabbing`) and compiling via Apple Clang (`/usr/bin/clang++`).
- **Lexilla 5.6.0**:
  - Updated all `lexilla/include/`, `lexilla/lexlib/` (including `OptionSet.cxx`), `lexilla/lexers/`, and `lexilla/src/` components to C++20 Lexilla 5.6.0.
- **94 Supported Languages (`LexerRegistry` + `LexerSyntaxStyleMap`)**:
  - Modularized across `LexerRegistry+LanguagesCore.swift`, `LexerRegistry+LanguagesModern.swift`, `LexerRegistry+LanguagesData.swift`, and `LexerRegistry+LanguagesExtended.swift`.
  - Every language entry resolves dynamically through live C `CreateLexer()` and carries explicit style token mappings in `ScintillaEditorRepresentable+SyntaxStyling.swift`.
- **Sandboxed Lua 5.5.1 Engine (`CLua` + `LuaEngine.swift`)**:
  - Safe zero-argument handling (`print()` guard for `nArgs == 0`), clamped offset checks in `editor.insertText(position, text)`, and reactive Lua Console execution logs.

## 2. Tab Design & macOS 10.15 Catalina UI Architecture

- **Attached NotepadNext-Inspired Tab Strip (`NotepadTabBar.swift`)**:
  - Custom `TopRoundedRectangle` and `TabThreeSidedBorder` shapes draw `6 pt` circular corners on the **top two corners only**, keeping bottom corners square so the active tab merges directly into the editor pane.
  - The active `2 pt` top accent `Capsule()` is inset inside `[radius + 2, width - radius - 2]` so accent color never bleeds onto rounded corners.
  - Resting inactive tabs are borderless and separated by clean `1 pt x 14 pt` vertical dividers; tab height is locked at `30 pt`; zero stiff tab-strip animations or hover width jitter exist.
- **Catalina Backwards-Compatibility Shims (`CatalinaCompat.swift`)**:
  - `CatalinaAppRunner` boots an `NSWindow` + `NSHostingController(rootView: MainEditorView())` and native `NSMenu` on macOS 10.15 while `NotepadMacApp` (`SwiftUI App`) runs on macOS 11.0+.
  - `CompatSymbol`, `CompatTextEditor`, `CompatColorPicker`, `CompatMenuButton`, `CompatProgressView`, and `CompatScrollContainer` provide smooth feature parity across macOS 10.15–26.

## 3. Localization, Accessibility, Security & Reliability Hardening (`v1.1.0` -> `v1.2.0`)

- **Full Bilingual Synchronization (259 EN / 259 ID Keys)**:
  - Menus (`NotepadMenuCommands.swift`, `CatalinaAppRunner` with full `v1.2.0` menu parity), right-click context menu (`ScintillaEditorCoordinator+ContextMenu.swift`), `MainEditorView`, `NotepadStatusBar`, `PreferencesView` (About & Lua/LPeg/luautf8 API guide), `AboutView`, `LuaConsoleSheet`, `CrashRecoverySheet`, `CheckUpdateDialogView` (HTTPS scheme validation before external URL open), `FindReplaceDialogView`, `DocumentCompareView` (`@State` diff caching outside `body`), `SymbolOutlineSidebar`, `MarkdownPreviewPane`, and `ToolsDialogView` react immediately via `LocalizationManager.shared`.
- **Input & Shortcut Correctness**:
  - Moved **Time/Date** shortcut from bare `'5'` to `F5` (`\u{F708}`) so numeric typing is never intercepted; removed duplicate Zoom shortcut bindings from `Format -> Font Size`.
- **Preferences & Status Bar Parity**:
  - Wired `tabIndentSpaces` and `useSpacesForTab` directly into Scintilla (`SCI_SETTABWIDTH`, `SCI_SETINDENT`, `SCI_SETUSETABS`).
  - Wired Status Bar line-ending & encoding pickers to `DocumentManager.setLineEnding(_:)` and `DocumentManager.setEncoding(_:)`.
- **Search & Performance**:
  - Eliminated infinite notification recursion on **Use Selection for Find** (`⌘E`).
  - Bounded live smart-highlighting (`<= 500 KB` / `2000` matches) and replaced $O(N^2)$ UTF-8 offset traversal in **Mark All** with $O(N)$ incremental tracking.
- **CWE Hardening**:
  - **CWE-611**: Enabled `.nodeLoadExternalEntitiesNever` on `XMLDocument` format/minify operations.
  - **CWE-22**: Blocked directory separators and relative traversal (`.`, `..`) in `DocumentManager.applyRenameDocument()`.
  - **CWE-798**: Removed hardcoded `"notepad"` fallback passphrase in password-protected HTML encryption.
  - **UTF-16 / ISO-Latin-1 Read Safety**: Added BOM & Latin-1 fallback decoding in `DocumentManager.openDocument(from:)`.
  - **CWE-190 / CodeQL `#1`–`#3` (`ScintillaCocoa` & `CTreeSitter`)**: Cast `Sci::Line` and `size_t` operands prior to multiplication in `Editor.cxx` (`PositionUpOrDown`) and `XPM.cxx` (`XPM::Init`, `Draw`, `PixelAt`, `RGBAImage::SetPixel`), bounded `TSSymbol` lookahead iteration via `uint32_t` + `UINT16_MAX` in `Sources/CTreeSitter/src/runtime/language.h`, and added OOM/overflow/capture-depth guards in `luautf8.c`.
- **VoiceOver Accessibility**:
  - Added `.accessibility(addTraits: .isButton)` and icon `.accessibility(label:)` / `.accessibility(hidden: true)` annotations compatible with macOS 10.15+.

## 4. Build Artifacts, Checksums & Tooling Health (`v1.2.0`)

| Artifact                                     | Architecture       | Min OS Target    | Size       | SHA-256                                                            |
| :------------------------------------------- | :----------------- | :--------------- | :--------- | :----------------------------------------------------------------- |
| `build/NotepadMac-1.2.0-macOS-Universal.dmg` | `x86_64` + `arm64` | `10.15` / `11.0` | `11.2 MiB` | `b7ebaf485b10401bdc43599e8b1de626dfa67015d9746a5d14ba461fefbfb30d` |
| `build/NotepadMac-1.2.0-macOS-Universal.zip` | `x86_64` + `arm64` | `10.15` / `11.0` | `10.1 MiB` | `7ad4ec42737710aa082fb19107b33c3bfaff0832695f0b820788dd9ed47a478f` |

- `otool -L` verified: zero Homebrew or third-party dynamic library dependencies (`/usr/lib/` and `/System/Library/Frameworks/` only).
- `hdiutil verify`: `VALID` CRC32 disk image verification.
- `compile_commands.json` regenerated with all **346** active `.cxx`, `.mm`, and `.c` compilation entries across all 7 native C/C++ targets (`ScintillaCocoa`, `CLua`, `CUchardet`, `CPCRE2`, `CMarkdown`, `CLuaExtensions`, `CTreeSitter`) paired with `.yamllint.yml`, `.trunk/trunk.yaml`, `.mega-linter.yml`, `.gitleaks.toml`, `sonar-project.properties`, and `.vscode/settings.json`.

## 5. Third-Party Credits & Acknowledgments

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, ALSYUNDAWY IT SOLUTION.
- **Scintilla (v5.7.0) & Lexilla (v5.6.0)** — Neil Hodgson & Contributors (HPND License).
- **Lua Programming Language (v5.5.1)** — Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo / PUC-Rio (MIT License).
- **NotepadNext** — Alexey Shcherbakov & Contributors (GPLv3) for attached tab strip inspiration.
- **SparkNotePad / Notepad++ / Notepad-- / Notepad2 / Notepad3 / Notepad4** — UI ergonomics & editor inspirations.
- **Apple Inc.** — AppKit, SwiftUI, CryptoKit, and macOS Platform SDKs.
