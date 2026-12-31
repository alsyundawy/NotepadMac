# Changelog

All notable changes to **NotepadMac** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.4.0] - 2027-01-01

### Highlights: Full 38-Pillar Audit, Live Lua Selection Bridge, 64 MB Lua Sandbox Allocator, Scintilla/PCRE2/Shebang/Recovery Fixes & Catalina Menu Parity

NotepadMac v1.4.0 completes a repository-wide recursive audit across all Swift sources, custom C/C++/ObjC++ bridges, build scripts, and GitHub Actions workflows — resolving remaining stubs, dead parameters/state, subtle UTF-8 and search wrap bugs, security hardening gaps, and macOS 10.15 Catalina menu parity.

### Fixed & Hardened in v1.4.0

- **Live Lua Editor Bridge (`DocumentManager.swift`, `ScintillaEditorCoordinator.swift`, `ScintillaEditorRepresentable.swift`)**:
  - Replaced the stub `editorGetSelection()` (`return ""`) and append-only `editorReplaceSelection(_:)` with real `ScintillaView` UTF-8 selection reading and `SCI_REPLACESEL` replacement via a weak `activeEditorCoordinator` reference (cleared safely in `dismantleNSView`).
  - Made `editorSetText`, `editorReplaceSelection`, `editorInsertText`, and `editorClear` execute synchronously on the main thread while keeping `doc.content` immediately consistent, so sequential calls such as `editor.setText("x"); print(editor.getText())` observe updated content immediately.
- **Lua 5.5.1 Bounded Memory Sandbox & Crypto Zeroization (`CLuaBridge.h`, `LuaEngine.swift`, `CryptoTools.swift`)**:
  - Added an overflow-safe custom memory allocator (`lua_new_sandbox_state` / `lua_close_sandbox_state`) capping the Lua 5.5.1 sandbox VM at **64 MB** to block memory-exhaustion payloads such as `string.rep("a", 80 * 1024 * 1024)` cleanly inside `lua_pcall`.
  - Zeroized the temporary PBKDF2 `derivedKey` buffer with `resetBytes(in:)` after constructing `SymmetricKey` (retaining `NPMENC01:` backward compatibility).
- **Scintilla Search, PCRE2 UTF-8 Boundaries & Clipboard Hygiene (`ScintillaView.mm`, `ScintillaEditorCoordinator+Search.swift`)**:
  - Fixed upstream backwards wrap-around bug in `ScintillaView.mm` (`SCI_SEARCHNEXT` -> `SCI_SEARCHPREV`) so Find Previous wraps cleanly from top to end of document.
  - Added `advanceUTF8ByteOffset` / `retreatUTF8ByteOffset` so forward/backward PCRE2 regex stepping never lands mid-codepoint (`PCRE2_ERROR_BADUTFOFFSET`) on emoji or multi-byte UTF-8 text.
  - Removed the unreachable `isRegex` branch in `countLiteralMatches` and stripped trailing `\r` on CRLF lines in `handleCopyMarkedText`.
- **Recovery, Security, Thread Safety & Tooling Fixes (`AutosaveRecoveryManager.swift`, `DocumentManager.swift`, `CheckUpdateDialogView.swift`, `SpellCheckService.swift`, `LexerRegistry.swift`, `ConverterTools.swift`, `DeveloperTools.swift`, `MimeTools.swift`)**:
  - Actually pruned tampered `.snapshot.json` files on SHA-256 mismatch, re-enforced POSIX `0700` on existing recovery directories, preserved exact encoding names across snapshots, and restored them on recovery.
  - Blocked `saveDocument(_:to:)` from overwriting `isReadOnly` documents at their original path, blocked Lua `editorSetText` / `editorReplaceSelection` / `editorInsertText` / `editorClear` mutations on `isReadOnly` documents, and triggered `refreshGitGutter(immediate: true)` after save.
  - Hardened `CheckUpdateDialogView.isAllowedReleaseURL(_:)` with strict `URL` validation (`https`, exact `github.com` host, no userinfo, `standardized.path` under `/alsyundawy/NotepadMac`) and added an orange warning icon state on update check failure.
  - Marshaled `NSSpellChecker.shared.closeSpellDocument(withTag:)` onto the main thread when invoked off-main.
  - Replaced substring shebang matching (`lower.contains("sh")`) with exact interpreter basename parsing so `#!/usr/bin/wish` maps to Tcl and `#!/usr/bin/env ssh` no longer false-matches Bash.
  - Fixed uppercase `0X` prefix handling in `ConverterTools.hexToAscii`, explicit invalid Base64URL errors and `NSNumber` timestamp parsing in `DeveloperTools.decodeJwt`, and multi-scalar combining-character preservation in `MimeTools.quotedPrintableDecode`.
- **Dead-Parameter / UI State Cleanup, Encoding & Catalina Parity (`ToolsDialogView.swift`, `LuaConsoleSheet.swift`, `NotepadMacApp.swift`, `NotepadMenuCommands.swift`, `NotepadStatusBar.swift`, `SymbolOutlineService.swift`)**:
  - Rendered the `placeholder` hint inside `ToolsDialogView.inputEditorBox`, exposed a compact `Padding (=)` toggle wired to `isBase64Padding`, exposed compact `Indent: 2 / 4` and `UUID: A-Z / { } / -` controls in Developer Tools, and wired `.disabled(isRunning)` on `LuaConsoleSheet`'s Run Script button.
  - Brought `CatalinaAppRunner.buildMainMenu()` into full parity across File, Edit/Search, Format, View, Tools, and localized Help (`loc("notepad_help")`) menus on macOS 10.15 Catalina.
  - Added `Windows-1252` and `Shift_JIS` options to both `Format -> File Encoding` and the Status Bar encoding selector.
  - Documented clearly in `SymbolOutlineService.swift` that C/C++/Obj-C outline extraction uses the bundled MIT `tree-sitter-c` grammar.
- **Scripts, Tests & CI Reliability (`scripts/generate_sbom.sh`, `scripts/test-runner.sh`, `Tests/NotepadMacTests/NotepadMacTests.swift`, `.github/workflows/*.yml`)**:
  - Cleaned dead `ENGINES_ONLY` variable in `scripts/generate_sbom.sh` (retaining `--engines-only` CLI compatibility) and removed duplicate language-count check in `scripts/test-runner.sh`.
  - Added unit and live integration tests covering Lua OOM capping, live `ScintillaView` selection/replacement, synchronous `setText`/`getText`, backwards wrap-around search, UTF-8 boundary stepping, shebang accuracy, snapshot pruning/encoding restore, read-only save protection, uppercase `0X` hex, and JWT error reporting.
  - Raised `macos-latest` job timeouts to `45` minutes across `ci.yml`, `build-universal.yml`, and `release.yml`, updated `build-universal.yml` branch trigger to `"1.4.0"`, and bumped `softprops/action-gh-release` to `v3.1.1`.

---

## [1.3.0] - 2026-12-24

### Highlights: Direct Finder Document Opening, 139/139 Lexilla 5.6.0 Lexers (`161` Languages), Dead-Code Cleanup, Supply-Chain CI & IDE Thermal Safeguards

NotepadMac v1.3.0 resolves direct Finder document launching, expands syntax highlighting to **100% of all 139 compiled Lexilla 5.6.0 lexers** (`161` languages with verified `SciLexer.h` rules), removes dead C/Swift helpers, prevents macOS IDE/Java/C++ background build overload, and integrates automated CI/CD, SBOM, CodeQL, and keyless Cosign signing.

### Added & Updated in v1.3.0

- **Finder & External Document Open Pipeline (`NotepadMacApp.swift`, `DocumentManager.swift`, `MainEditorView.swift`, `Resources/Info.plist`)**:
  - Fixed blank-document bug when opening files from Finder, Drag-and-Drop, or CLI: implemented `AppDelegate.application(_:open:)`, `application(_:openFile:)`, `application(_:openFiles:)`, `application(_:openTempFile:)`, cold-launch `pendingExternalURLs` buffering, SwiftUI `WindowGroup` `.onOpenURL` + `.handlesExternalEvents`, security-scoped resource cleanup, canonical symlink deduplication, directory/oversized-file guards, and `DocumentManager.openExternalDocuments(from:)` untouched-blank-tab replacement (`Tests/NotepadMacTests` + `scripts/test-runner.sh` verified).
  - Expanded `Resources/Info.plist` `CFBundleDocumentTypes` with explicit source, script, config, data, Markdown, JSON, XML, and plain-text UTIs/extensions (`LSHandlerRank: Alternate`).
- **Full 139 / 139 Lexilla 5.6.0 Lexer & Property Coverage (`161` Languages / `139` Unique Lexers)**:
  - Enabled latest Lexilla 5.6.0 `DefineProperty` flags across `Rust` (`fold.at.else`, `fold.rust.*`), `Python` (`fold.quotes.python`, `lexer.python.unicode.identifiers`, `lexer.python.strings.{u,b}`), `Perl`, `Raku`, `F#`, `Julia`, `Haskell`, `Bash`, `SQL`, `R`, `GDScript`, and `ESCSEQ`.
  - Added 22 extended profiles (`ABL`, `ASN.1`, `Asymptote`, `AutoIt v3`, `AviSynth`, `BlitzBasic`, `.NET CIL`, `Clarion`, `DataFlex`, `ECL`, `Fortran 77`, `IEC 61131 Structured Text`, `Intel HEX`, `KiXtart`, `Literate Haskell`, `Modula-2/3`, `REBOL`, `SAS`, `SPICE`, `Stata`, `troff / Man Page`, `VBScript`) plus `LexerRegistry+LanguagesSpecialized.swift` covering all 45 remaining compiled Lexilla 5.6.0 lexers (`a68k`, `abaqus`, `apdl`, `as`/GAS, `ave`, `baan`, `bullant`, `clarionnocase`, `cppnocase`, `DMAP`, `DMIS`, `edifact`, `eiffelkw`, `escript`, `escseq`, `flagship`, `gap`, `gui4cli`, `hollywood`, `indent`, `kvirc`, `lot`, `lout`, `magiksf`, `maxima`, `metapost`, `mmixal`, `nimrod`, `opal`, `oscript`, `phpscript`, `PL/M`, `powerbasic`, `powerpro`, `scriptol`, `sinex`, `sorcins`, `specman`, `srec`, `TACL`, `tads3`, `TAL`, `tcmd`, `tehex`, `x12`) with verified `SciLexer.h` rules in `LexerSyntaxStyleMap+Specialized.swift`.
- **Dead-Code Elimination, UI Polish & Dynamic Version Parity**:
  - Wired `MimeTools.base64DecodeByLine(_:)` in `ToolsDialogView` alongside localized EN/ID keys (`261` synchronized keys via `LocalizationManager`).
  - Parameterized `"update_check_failed"` across EN/ID (`CheckUpdateDialogView` passes `AppMetadata.version`).
  - Pruned dead wrappers in `DocumentManager.swift` (`duplicateLine`, `deleteLine`, `makeUpperCase`, `makeLowerCase`, `capitalizeText`, `insertDateTime`), unused C shims in `CLuaBridge.h` (`lua_registry_index`, `lua_pop_stack`, `lua_is_noneornil`), and unused `@State` fields (`selectedSample` in `LuaConsoleSheet.swift`; `uuidCount`, `epochInput` in `ToolsDialogView.swift`).
  - Hardened `MarkdownPreviewRenderer.swift` CSS wrapping (`overflow-wrap: anywhere` and scrollable tables inside narrow `WKWebView` panes).
- **IDE, SonarQube & C/C++ Bridge Hygiene**:
  - Cleaned CppCheck `cstyleCast` / `dangerousTypeCast` warnings in `Sources/CPCRE2/src/CPCRE2Bridge.c` (`0` cppcheck warnings across all C/C++ bridges) and enforced `const` discipline in `CMarkdownBridge.c`.
  - Added `.clangd` (routing C17 vs C++20/ObjC++ and suppressing vendor diagnostics), `.clang-tidy`, `.clang-format`, `.env.vm.example`, `VERSION`, updated `.github/dependabot.yml`, and hardened `.vscode/settings.json` (`sourcekit-lsp.disable`, `swift.disableSwiftPackageManagerIntegration`, `swift.sourcekit-lsp.backgroundIndexing: "off"`, `clangd.enable: false`, `c-cpp-flylint.enable: false`, `sonarlint.automaticAnalysis: false`, `trunk.autoInit: false`) to eliminate background macOS CPU/thermal load.
- **Application Icon Preservation & CI/CD, SBOM & Supply-Chain Security Workflows**:
  - Removed the synthetic `create_master_icon` fallback from `scripts/generate_app_icon.py` and updated `scripts/build-app.sh`, `scripts/test-runner.sh`, `.github/workflows/build-universal.yml`, and `.github/workflows/release.yml` to verify and preserve the committed `Resources/AppIcon.icns` (`2,494,270` B) byte-for-byte on CI runners instead of overwriting it.
  - Adapted and hardened GitHub Actions workflows: `ci.yml`, `ci-security.yml`, `ci-sbom.yml`, `codeql.yml`, `docs-lint.yml`, `release.yml`, `scheduled-security.yml`, `upstream-bump.yml`, `build-universal.yml`, `jekyll-gh-pages.yml`, and `mega-linter.yml` with SHA-pinned actions, `thirdparty/versions.lock`, CycloneDX 1.5 / SPDX 2.3 SBOMs, keyless Cosign release digests, and `scripts/{check-version-sync.sh,check_i18n_parity.py,check_upstream_versions.py,generate_sbom.sh}`.

---

## [1.2.0] - 2026-12-06

### Highlights: Static Zero-Dylib Stack (`uchardet`, `PCRE2`, `Differ`, `cmark-gfm`, `tree-sitter`, `LPeg`, `luautf8`), Native Spellcheck, Async Git CLI Gutter & Catalina 10.15 Support

NotepadMac v1.2.0 delivers eight statically linked developer capabilities with zero third-party `.dylib` dependencies while preserving full **macOS 10.15 Catalina (`x86_64`)** and **Apple Silicon (`arm64`)** Universal binary compatibility, CodeQL zero-alert security hardening, and verified CI/IDE hygiene.

### Added in v1.2.0

- **Automatic Encoding Detection (`Sources/CUchardet` — `uchardet 0.0.8`)**:
  - Added `EncodingDetector` and updated `DocumentManager.decodeFileData` for UTF BOM fast-paths plus statistical charset detection (Shift_JIS, EUC-KR, Big5, GB18030, ISO-8859-1, Windows-1252, UTF-8).
- **Perl-Compatible Regex Engine (`Sources/CPCRE2` — `PCRE2 10.45`)**:
  - Added `PCRE2RegexEngine` (`SUPPORT_UNICODE`, `SUPPORT_JIT=OFF`) with ReDoS bounds (`match_limit = 50,000`, `depth_limit = 250`) powering all regex Find, Replace, Count, Mark All, and Smart Highlight paths.
- **Side-by-Side Document Compare (`Differ 1.4.6`)**:
  - Added `DocumentDiffService` and `DocumentCompareView`, reachable via **Compare Documents...** or the tab right-click menu (**Compare With Active Tab**), with `Only Changes` filtering and document swap.
- **Sandboxed Markdown Live Preview (`Sources/CMarkdown` — `cmark-gfm 0.29.0.gfm.12`)**:
  - Added `MarkdownPreviewRenderer` + `MarkdownPreviewPane` (`⌥⌘M`) supporting GFM tables, strikethrough, autolinks, tagfilter, task lists, theme-matched CSS, strict CSP, omitted `CMARK_OPT_UNSAFE`, and JavaScript disabled in `WKWebView`.
- **Tree-Sitter AST Symbol Outline (`Sources/CTreeSitter` — `tree-sitter 0.27.2`)**:
  - Bundled the C11 runtime and 7 MIT grammars (**Swift, C/C++, Python, JavaScript/TypeScript, Lua, JSON, Rust**) driving `SymbolOutlineService` and Catalina-compatible `SymbolOutlineSidebar` (`⌥⌘O`) with `SCI_ENSUREVISIBLEENFORCEPOLICY` jump-to-line support.
- **Lua 5.5.1 Standard Extensions (`Sources/CLuaExtensions` — `LPeg 1.1.0` & `luautf8 0.3.0`)**:
  - Preloaded `lpeg` and `luautf8` into Lua's `package.preload` without symbol collisions with built-in Lua `utf8`, while keeping filesystem `lfs` disabled inside the sandbox.
- **Native Spelling Checker (`NSSpellChecker`)**:
  - Added `SpellCheckService` (`⌥⌘;`) rendering Scintilla Indicator `9` squiggles with UTF-8 byte offset translation and `NSMenuDelegate` right-click spelling suggestions, Ignore Spelling, and Learn Spelling.
- **Git CLI Gutter & Branch Badge (`GitGutterService`)**:
  - Added asynchronous timeout-guarded `/usr/bin/git` CLI inspection (`diff --unified=0`, `symbolic-ref --short HEAD`) rendering added/modified/deleted line indicators in Scintilla Margin `3` alongside an active branch badge in the status bar.

### Fixed & Hardened in v1.2.0

- **CodeQL & C/C++ Safety**: Fixed CodeQL `cpp/comparison-with-wider-type` in `Sources/CTreeSitter/src/runtime/language.h`, eliminated `const` cast in `Sources/CPCRE2/src/CPCRE2Bridge.c`, resolved `uint8_t` narrowing + OOM/overflow/capture-depth guards in `Sources/CLuaExtensions/src/luautf8.c`, and removed dead `lua_open_all_libs` declaration in `Sources/CLua/include/CLuaBridge.h`.
- **Spellcheck CI & UTF-16 Safety (`SpellCheckService`)**: Filtered tokens containing underscores directly (`word.contains("_")`) so `snake_case_tok` and identifiers are reliably ignored across all macOS SDKs, and added `found.location >= anchorUTF16Offset` bounds checks.
- **UI Performance, Security & Catalina Parity**: Cached `DocumentDiffService.compare` results in `DocumentCompareView` `@State` outside `body`, validated `https` scheme before opening external release URLs in `CheckUpdateDialogView`, added missing `v1.2.0` menu items and shortcuts to `CatalinaAppRunner`, and expanded synchronized EN/ID localization (`261` keys each) across Preferences About/Lua documentation and Developer Tools (`LPeg`, `luautf8`, `Base64 Decode By Line`).
- **Linter & IDE Hygiene**: Updated `compile_commands.json` (`346` C/C++ entries) and third-party vendor exclusions across `.trunk/trunk.yaml`, `sonar-project.properties`, `.mega-linter.yml`, `.yamllint.yml`, `.gitleaks.toml`, and `.vscode/settings.json`.

### Verified in v1.2.0

- Verified clean Universal Mach-O build (`build/NotepadMac-1.2.0-macOS-Universal.dmg` `9.0 MiB`, SHA-256 `da9e0818abf1912169c7d04ef45822ccec3caf7bea2c972774be461bd3b02250`; `.zip` `7.8 MiB`, SHA-256 `4e9dcb45a7a8f6b77cd7e543bccd756874a8418888c543b6e412a9f513f96dcb`), `vtool` (`x86_64` minos `10.15`, `arm64` minos `11.0`), `otool -L` static linkage gate, `codesign --verify --deep --strict`, `hdiutil verify`, `trunk check --all --ci`, `swiftlint --strict` (51/51 files), `49/49` XCTest cases, `shellcheck`, `shfmt`, `actionlint`, `yamllint`, `markdownlint`, `cppcheck` (`0` warnings), and `./scripts/test-runner.sh`.

---

## [1.1.0] - 2026-12-05

### Highlights: Scintilla 5.7.0 & Lexilla 5.6.0, 94 Languages, Top-Corner Attached Tabs, macOS 10.15 Catalina Support, Full Bilingual UI & 38-Pillar Security/Reliability Audit

NotepadMac v1.1.0 upgrades the core native C++20 editing and syntax highlighting engines, expands language coverage to 94 languages, introduces a clean attached NotepadNext-inspired tab strip with gentle top-two-corner curvature, lowers the Intel deployment floor to **macOS 10.15 Catalina** while keeping **Apple Silicon (`arm64`)** on macOS 11.0+, and resolves runtime, security, localization, accessibility, and CI/IDE linter findings across the entire repository.

### Added

- **Scintilla 5.7.0 (Cocoa) & Lexilla 5.6.0 Engine Upgrade**:
  - Upgraded `Sources/ScintillaCocoa` to upstream **Scintilla 5.7.0** (C++20, scroll-before-start guard, `SC_MULTIPASTE_EACH`, thin indicator fixes) and **Lexilla 5.6.0** (including `lexlib/OptionSet.cxx` and updated lexer modules).
  - Updated `Package.swift` C++ standard to `.cxx20` and preserved **macOS 10.15 Catalina** compatibility across Objective-C++ Cocoa classes (`PlatCocoa.mm`, `ScintillaCocoa.mm`) using `@available(macOS 11.0, *)` guards around newer AppKit APIs.
- **94 Supported Languages (`LexerRegistry` + `LexerSyntaxStyleMap`)**:
  - Expanded language registry across Core (`LexerRegistry+LanguagesCore`), Modern (`LexerRegistry+LanguagesModern`), Data (`LexerRegistry+LanguagesData`), and Extended (`LexerRegistry+LanguagesExtended`) cohorts.
  - Added full explicit style rules in `LexerSyntaxStyleMap` covering Go, TypeScript, GDScript, BibTeX, AsciiDoc, Raku, Terraform, Protocol Buffers, TOML, Groovy, Lua 5.5.1, Zig, Nix, Haskell, SQL dialects, and more.
- **Catalina 10.15 Compatibility Layer (`CatalinaCompat.swift`)**:
  - Added `CatalinaAppRunner` (`NSApplication` + `NSHostingController` fallback for macOS 10.15), `CompatSymbol`, `CompatTextEditor`, `CompatColorPicker`, `CompatMenuButton`, `CompatProgressView`, and `CompatScrollContainer`.
- **Comprehensive User Guide (`GUIDE.md`)**:
  - Added dedicated end-to-end documentation covering menus, keyboard shortcuts, Lua 5.5.1 scripting API, Developer & Crypto Tools Hub, Crash Recovery, and bilingual UI switching.

### Changed

- **Refined NotepadNext-Style Attached Tab Strip (`NotepadTabBar.swift`)**:
  - Built custom `TopRoundedRectangle` and `TabThreeSidedBorder` shapes with `6 pt` circular arcs exclusively on the **top-left and top-right corners**, leaving the bottom edge flat and seamlessly attached to the editor surface.
  - Inset the active `2 pt` top accent `Capsule()` within the straight segment `[radius + 2, width - radius - 2]` so color never bleeds outside rounded tab corners.
  - Made resting inactive tabs borderless with subtle `1 pt x 14 pt` vertical dividers, fixed uniform `30 pt` tab height, and eliminated stiff tab-strip animations and hover width jitter.
- **Full Bilingual Localization (`LocalizationManager` — 226 Synchronized EN/ID Keys)**:
  - Connected `AppMenuCommands`, `FileMenuCommands`, `EditMenuCommands`, `FormatMenuCommands`, `ViewMenuCommands`, `ExtraMenuCommands`, `CatalinaAppRunner`, `ScintillaEditorCoordinator+ContextMenu`, `MainEditorView`, `NotepadStatusBar`, `PreferencesView`, `AboutView`, `LuaConsoleSheet`, `CrashRecoverySheet`, `CheckUpdateDialogView`, `FindReplaceDialogView`, and `ToolsDialogView` to live bilingual translations (`English` & `Bahasa Indonesia`).
  - Removed 17 unused/dead localization aliases for 100% key utilization.
- **Preferences Indentation Wiring (`ScintillaEditorRepresentable.swift`)**:
  - Wired `tabIndentSpaces` and `useSpacesForTab` directly into Scintilla (`SCI_SETTABWIDTH`, `SCI_SETINDENT`, `SCI_SETUSETABS`) so Preferences changes take effect immediately.
- **Status Bar State Synchronization (`NotepadStatusBar.swift`)**:
  - Routed line-ending and encoding selectors through `DocumentManager.setLineEnding(_:)` and `DocumentManager.setEncoding(_:)` so buffer newlines convert properly and mark the document modified.
- **VoiceOver Accessibility Improvements**:
  - Added `.accessibility(addTraits: .isButton)` and `.accessibility(label:)` / `.accessibility(hidden: true)` across clickable controls and application icon images cleanly for macOS 10.15+.

### Fixed

- **Typing `'5'` Blocked by Menu Shortcut (`NotepadMenuCommands.swift`)**:
  - Replaced `.keyboardShortcut(.init("5"), modifiers: [])` on **Edit -> Time/Date** with `KeyEquivalent("\u{F708}")` (`F5`) and removed duplicate `⌘+` / `⌘-` / `⌘0` shortcut bindings on **Format -> Font Size**.
- **`LuaEngine.print()` Zero-Argument Crash (`LuaEngine.swift`)**:
  - Guarded `if nArgs >= 1` before `1...nArgs` so calling `print()` with no arguments never triggers a fatal Swift range crash.
- **Infinite Recursion in "Use Selection for Find" (`ScintillaEditorCoordinator+Search.swift`)**:
  - Guarded `notif.userInfo?["query"] == nil` in the `.notepadUseSelectionForFind` observer so posting the resolved query never creates a main-queue loop.
  - Bounded `highlightOccurrences` (`<= 500_000` bytes / `2000` matches) and replaced $O(N^2)$ prefix byte scanning in `handleMarkAll` with incremental UTF-8 offset accumulation.
- **Security Hardening (XXE, Path Traversal, Hardcoded Credential, URL Validation)**:
  - **CWE-611 (`DeveloperTools.swift`)**: Added `.nodeLoadExternalEntitiesNever` to `XMLDocument` parsing in `formatXml` and `minifyXml`.
  - **CWE-22 (`DocumentManager.swift`)**: Rejected path separators (`/` and `\`), `.`, and `..` with standardized parent verification during disk tab rename (`applyRenameDocument`).
  - **CWE-798 (`ToolsDialogView.swift`)**: Removed hardcoded fallback passphrase `"notepad"` in AES password-protected HTML encryption so empty passphrases prompt validation instead.
  - **Negative Offset & Indent Clamping**: Clamped `editorInsertText(at:)` offsets cleanly (`max(0, min(...))`), clamped `formatJson` `indentSpaces` (`1...16`), and added Base64URL normalization (`-`/`_`) to `decodeJwt`.
  - **Non-UTF-8 File Open Safety (`DocumentManager.swift`)**: Added UTF-8 -> UTF-16 BOM -> ISO-Latin-1 decoding fallback in `openDocument(from:)` to prevent silent empty-string truncation.
  - **Semantic Update Comparison (`CheckUpdateDialogView.swift`)**: Added numeric semver comparison (preventing older release tags from showing upgrade prompts), verified `https://github.com/alsyundawy/NotepadMac` prefix on release URLs, reported offline failures accurately, and removed dead `@State private var releaseNotes`.
- **Scintilla C++ Integer Multiplication Overflow Hardening (`CodeQL #1`, `#2`)**:
  - Updated `Sources/ScintillaCocoa/src/Editor.cxx` (`PositionUpOrDown`) to cast `skipLines`, `direction`, and `vs.lineHeight` to `Sci::Line` prior to multiplication so `lineDelta` cannot overflow signed 32-bit `int` before widening.
  - Updated `Sources/ScintillaCocoa/src/XPM.cxx` (`XPM::Init`, `Draw`, `PixelAt`, `RGBAImage::SetPixel`) with non-positive dimension guards, `size_t` arithmetic bounded by `maxPixels` (`16 * 1024 * 1024`), and `std::min(len, widthPixels)` pixel row clamping.
- **Dead Code & Build/CI/Linter Hygiene**:
  - Fixed `ScintillaBridge.mm` (`ScintillaSetLexer`) to pass `nullptr` to `SCI_SETILEXER` cleanly when clearing lexers.
  - Removed dead variable `activeModifiedDocIds` in `AutosaveRecoveryManager.swift` and duplicate identical branches in `ToolsDialogView.loadInitialText()`.
  - Fixed 8 `flake8` `E501` violations and replaced user-specific absolute path in `scripts/generate_app_icon.py`.
  - Fixed `shellcheck` `SC2312` in `scripts/test-runner.sh`.
  - Added `.yamllint.yml`, fixed `.github/workflows/codeql.yml` comments, regenerated 209-entry `compile_commands.json` (`c++20`, Apple Clang, macOS 10.15 target, zero missing files), and fixed `.vscode/settings.json` SonarLint glob patterns for standalone mode.

---

## [1.0.0] - 2026-11-21

### 🌟 Release: Production Native macOS Text Editor (Scintilla Cocoa 5.6.9, Lexilla 5.5.5, Embedded Lua 5.5.1, Developer & Security Tools Hub, Modern Find/Replace/Mark Hub, Data Loss Prevention Guard, Focus Ring Elimination, Autosave Snapshot & Crash Recovery, Tab Rename & Custom Color & Universal Binary)

NotepadMac v1.0.0 marks the initial major production release of the fast, lightweight, and modern native macOS desktop text editor powered by Scintilla Cocoa 5.6.9, Lexilla 5.5.5, SwiftUI, AppKit, and an embedded sandboxed Lua 5.5.1 scripting engine.

#### 🆕 Added

- **Core Editing Engine (Scintilla Cocoa 5.6.9 & Lexilla 5.5.5)**:
  - Integrated official **Scintilla 5.6.9** (Cocoa port) native C++17 editing engine via `ScintillaCocoa` with hardware-accelerated text layout, caret rendering, multi-selection, and undo/redo stacks.
  - Integrated official **Lexilla 5.5.5** syntax highlighters supporting 50+ programming languages with hierarchical code folding.
  - Automatic Lexilla syntax colorization (`SCI_COLOURISE`) on document load, tab switching, and content mutations.
  - Zero-allocation UTF-8 byte traversal in `EditorDocument.lineCount`, replacing costly line-array allocations.
- **50+ Programming Languages & Extended Lexers**:
  - Core languages: Plain Text, Lua, Python, Swift, C/C++, Objective-C/C++, Rust, Go, Zig, JavaScript, TypeScript, HTML, CSS, SCSS, Less, PHP, Ruby, Perl, Bash, Zsh, PowerShell, Batch, Java, C#, SQL, XML, JSON, JSON5, YAML, TOML, Markdown, Diff, Makefile, CMake, Properties/INI.
  - Extended Lexilla languages: Ada, Assembly (x86/ARM), COBOL, CoffeeScript, D, Dart, Dockerfile, Erlang, Fortran, F#, GDScript, Haskell, Julia, Kotlin, LaTeX/TeX, Common Lisp/Scheme, MATLAB/Octave, Nim, Nix, OCaml, Pascal/Delphi, R, Scala, Tcl/Tk, Verilog HDL, VHDL, Visual Basic.
  - Organized all 50+ languages alphabetically with dedicated letter submenus (A–Z) across the App Menu, Toolbar, and Status Bar.
- **Embedded Sandboxed Lua 5.5.1 Automation Engine**:
  - Built-in sandboxed Lua 5.5.1 runtime initialized via `CLuaBridge` C-bridge.
  - Interactive **Lua Console** sheet (`⌘K`) with script execution log, clear console button, and standard error handling.
  - Exposed direct `editor.*` APIs for automation, macros, and plugin scripting:
    - `editor.getText()`: Returns buffer text
    - `editor.setText(string)`: Replaces buffer content
    - `editor.getSelection()`: Returns selected substring
    - `editor.replaceSelection(string)`: Overwrites current selection
    - `editor.getLineCount()`: Returns total lines
    - `editor.getCurrentLine()`: Returns cursor line index
    - `editor.insertText(position, string)`: Inserts string at offset
    - `editor.clear()`: Resets editor buffer
    - `editor.zoomIn()` / `editor.zoomOut()`: Adjusts zoom level
- **Modernized Find, Replace & Mark Hub (`FindReplaceDialogView`)**:
  - Dedicated standalone modal dialog window aligned with Tools Hub design tokens and macOS Human Interface Guidelines.
  - Native segmented tab navigation across **Find**, **Replace**, and **Mark** modes.
  - Comprehensive search controls: Match Case (`Aa`), Whole Word Only (`\b`), Regular Expression (`.*`), and Wrap Around (`↩`).
  - Bidirectional search: Direction Up (`arrow.up`) and Down (`arrow.down`) radio selectors.
  - Action buttons: Find Next (`Return`), Find Previous, Replace, Replace All, and Count occurrences across the entire buffer.
  - Full Notepad++ **Mark** subsystem: Mark All with Indicator 8 (`INDIC_ROUNDBOX`) highlighting, line bookmarking in margin 1 (`🔖`), Clear All Marks, and Copy Marked Text.
  - Continuous single replacement workflow: replaces current selection and automatically advances to next match.
  - In-window collapsible search bar (`⇧⌘F`) retained for inline quick-search with full localization and quick-expand button.
- **Developer & Security Tools Hub (`ToolsDialogView` & `Sources/NotepadMac/Tools/`)**:
  - **Developer Tools**:
    - **HTML, JSON, CSS & JavaScript Minify & Unminify (Prettify)**: Syntax-aware beautification and minification with configurable indent spacing.
    - **HTML Encrypt & Decrypt Engine**: Inspired by `html-code-generator.com`, featuring client-side JS `unescape`, Base64 dynamic evaluation, and password-protected standalone AES-GCM Web Crypto HTML containers.
    - XML document validator and minifier.
    - JWT token inspector with header, claims, payload, and exp/iat timestamp parsing.
    - UUID v4 generator.
    - Unix Epoch timestamp / ISO 8601 converter.
  - **Hash Tools**:
    - High-performance cryptographic hash computation (MD5, SHA-1, SHA-256, SHA-384, SHA-512) via Apple `CryptoKit` and IEEE 802.3 CRC32 with precomputed lookup table.
    - Real-time text hash calculation with instant copy-to-clipboard.
    - **File Checksum Generator & Verifier**: Memory-mapped (`.mappedIfSafe`) streaming file hash computation supporting direct file attachment (`NSOpenPanel`), expected checksum validation (`✓ MATCH` / `✗ MISMATCH`), and two-file byte-for-byte comparison.
  - **Crypto Tools**:
    - Military-grade AES-256-GCM authenticated encryption and decryption.
    - PBKDF2-HMAC-SHA256 key derivation (100,000 iterations, 16-byte cryptographically secure salt via `SecRandomCopyBytes`, 12-byte nonce, 16-byte authentication tag).
    - Self-describing `NPMENC01:` container format.
    - Interactive password strength evaluation.
  - **MIME Tools**:
    - RFC 4648 Base64 encoding and decoding (full buffer and line-by-line).
    - RFC 3986 URL percent-encoding and decoding.
    - HTML entity encoding and decoding.
  - **Converter Tools**:
    - ASCII to Hexadecimal string translation (and reverse).
    - Multi-base numeric converter (Binary, Octal, Decimal, Hexadecimal).
- **Data Loss Prevention Guard (Unsaved Changes Protection)**:
  - Native confirmation sheet (`NSAlert`) triggered before closing modified tabs, closing other tabs, closing tabs to the right, closing the window, and quitting the application (`⌘Q`).
  - Standard options: **Save** (`Return`), **Don't Save** (`⌘D`), and **Cancel** (`Esc`).
  - Automatically switches tab focus to the modified document so changes can be visually inspected before making a decision.
  - Intercepts `NSWindowDelegate.windowShouldClose` and `NSApplicationDelegate.applicationShouldTerminate` (`.terminateCancel` cleanly preserves buffers).
- **Autosave Snapshot & Crash Recovery Subsystem (`AutosaveRecoveryManager` & `CrashRecoverySheet`)**:
  - Industrial-grade background document snapshot daemon running periodically (default 10s interval) capturing modified in-memory Scintilla buffers.
  - Secure sandboxed snapshot directory in `~/Library/Application Support/NotepadMac/Recovery/` with strict POSIX `0700` directory and `0600` private file permissions (CWE-732 defense).
  - Cryptographic SHA-256 tamper-detection and integrity checksum validation (`CryptoKit`) on every snapshot write and read, immediately rejecting and pruning corrupted or tampered recovery files (CWE-353 / CWE-354 defense).
  - Automatic snapshot cleanup/pruning upon clean document save (`saveDocument`) or clean document closure (`closeDocument`).
  - Native SwiftUI `CrashRecoverySheet` modal presentation upon app launch whenever ungraceful termination or sudden crashes (SIGSEGV, SIGKILL, sudden power loss) leave pending snapshots on disk.
  - Features real-time content preview pane, byte and line statistics, individual checkbox selection, and one-click actions: **Recover All**, **Recover Selected**, **Discard Selected**, and **Discard All**.
  - Fully integrated with bilingual localization (`LocalizationManager`) in both English and Bahasa Indonesia.
- **Tab Renaming & Custom Tab Coloring Subsystem (`RenameTabSheet` & `NotepadTabBar`)**:
  - Dedicated modal sheet (`RenameTabSheet`) allowing seamless renaming of untitled documents and physical disk files.
  - Triggered via Tab right-click context menu ("Rename Tab..."), double-clicking on any tab title, or menu bar / keyboard shortcut (`⇧⌘R`).
  - Atomic filesystem rename with duplicate file collision detection and immediate Lexilla language re-detection when changing extensions.
  - Full tab coloring palette featuring 10 vibrant presets (Red, Coral, Amber, Emerald, Teal, Sky Blue, Indigo, Purple, Pink, Gray) plus native macOS `ColorPicker` custom hex support.
  - Visual tab styling enhancements: glowing top indicator capsule, soft color tinting across active and inactive states, tinted border stroke, and dedicated color dot indicator.
- **7 Handcrafted Developer Color Themes**:
  - SparkNotePad Light, SparkNotePad Dark, One Dark Pro (Default Dark), Dracula, Monokai, GitHub Light, and Solarized Light.
  - Automatic BGR Scintilla color calculation and SwiftUI color-space synchronizers.
- **Native Format Menu & Text Transformations**:
  - Dedicated **Format** menu (`FormatMenuCommands`) in menu bar.
  - Case conversions: `UPPERCASE` (`⇧⌘U`), `lowercase` (`⌃⌘L`), `Capitalize` (Title Case), and `Invert Case`.
  - Block Indent (`Tab` / `increase.indent`) and Outdent (`⇧Tab` / `decrease.indent`).
  - White Space & EOL character display toggle (`paragraphsign`) and Indentation Guides toggle (`ruler`).
  - Smart word detection fallback when no text is explicitly selected.
- **Bilingual Localization (i18n)**:
  - Full native support for **English** and **Bahasa Indonesia** (`id`) across all menus, toolbars, status bars, dialogs, status badges, and toolkits via `LocalizationManager`.
  - Instant reactive language switching without application restart.
- **Check for Updates Dialog (`CheckUpdateDialogView`)**:
  - Native update checker with GitHub Releases REST API integration and release notes display.

#### 🛡️ Security Hardening (2025–2026 CVE Audit)

- **CVE-2025-15556 Immunity**: Notepad++ updaters prior to v8.8.9 lacked cryptographic package verification (WinGUp updater flaw). NotepadMac is immune: it does not use WinGUp, and update queries are read-only HTTPS requests against GitHub Releases API without executing unverified binaries.
- **CVE-2025-49144, CVE-2026-73250, CVE-2026-25926 Immunity**: Insecure search path in Windows installers allowing binary planting (LPE). NotepadMac is immune: macOS Mach-O binaries load from sandboxed app bundles with standard drag-and-drop `.dmg` distribution.
- **CVE-2026-52884 Immunity**: Path traversal flaw in Notepad++ Run Dialog `isInTrustedDirectory()` allowing command execution outside trusted folders via `..\..\`. NotepadMac is immune: resolves all paths through Foundation `URL` with sandbox path canonicalization and does not expose unverified `ShellExecute` commands.
- **Memory Safety & Pointer Hardening**: Hardened cryptographic buffer pointer access in `CryptoTools` with graceful error propagation, completely eliminating force unwraps (`!`).
- **Scintilla 5.6.9 & Lexilla 5.5.5 Invariants**: C++17 memory-safe buffer management with bounded style runs and zero fixed-size stack buffers.

#### 🔧 Changed & Improved

- **Modernized Tab Bar & Toolbar Ergonomics**:
  - Distinctive permanent dark toolbar (`#21252b`) locked across all themes to preserve icon contrast.
  - Custom tab bar with document status badges (saved, unsaved/modified indicator dot, read-only) and color-coded tab tagging.
  - Responsive status bar with live cursor position (line, column), total line count, encoding, lexer language, and theme name.
  - Comprehensive right-click context menu on editor canvas with editing, find/replace submenus, case conversion, line navigation, and view toggles.

#### 🐞 Fixed

- **Focus Ring & Blue Square Background Artifact Elimination (`ModalCloseButton`)**:
  - Completely eliminated the macOS AppKit blue focus ring / rectangular background artifact around dialog close icons by introducing `ModalCloseButton`.
  - Decoupled the visible glyph (`Image` with `.contentShape(Circle())`, `.onHover`, and `.onTapGesture`) from an invisible zero-size key equivalent receiver (`Button` with `.frame(width: 0, height: 0)`, `.opacity(0)`, `.focusable(false)`, and `.keyboardShortcut(.cancelAction)`).
  - Applied across `ToolsDialogView`, `FindReplaceDialogView`, `CheckUpdateDialogView`, and `FindReplaceBar`.
  - Replaced text-field clear buttons (`xmark.circle`) in `FindReplaceBar` and `FindReplaceDialogView` with direct tap-gesture glyphs.
  - Refactored tab close buttons in `NotepadTabBar` with native circular hover and tap gestures, ensuring clean rendering with zero focus outline artifacts during tab navigation.
- **Dialog Box Icon Polish**:
  - Removed accidental filled circular and rectangular backgrounds behind icons across Find/Replace, Tools Hub, Update Checker, and About dialogs.
- **DMG Packaging Race Condition**:
  - Fixed filesystem synchronization race condition on `hdiutil verify` in `scripts/build-dmg.sh` by introducing `sync` and a brief delay before verification.

#### 📦 Packaging & CI/CD

- **Universal Binary Build Pipeline (`scripts/build-app.sh`)**:
  - Dual-architecture compilation for **Apple Silicon (`arm64`)** and **Intel (`x86_64`)** via Swift Package Manager (`swift build -c release`).
  - Fat binary creation using `lipo -create` and ad-hoc code-signing (`codesign --force --deep --sign -`).
  - Produces universal application bundle `build/NotepadMac.app` and distribution zip `build/NotepadMac-1.0.0-macOS-Universal.zip`.
- **Universal DMG Packaging (`scripts/build-dmg.sh`)**:
  - Packages `NotepadMac.app` with an `/Applications` symlink into a compressed `UDZO` disk image (`build/NotepadMac-1.0.0-macOS-Universal.dmg`) with verified CRC32 checksum.
- **Automated CI/CD Workflows**:
  - `.github/workflows/build-universal.yml`: Automated CI that builds, tests, packages DMG and ZIP, and publishes GitHub releases on version tags.
  - `.github/workflows/mega-linter.yml`: Automated code quality gate scanning Swift, Shell, YAML, Markdown, and Python.

#### 👥 Credits & Acknowledgments

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, ALSYUNDAWY IT SOLUTION.
- **Scintilla & Lexilla** — Neil Hodgson & Scintilla Contributors (HPND License).
- **Lua Programming Language** — Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo / PUC-Rio (MIT License).
- **SparkNotePad** — Harry Dertin Sutisna Alsyundawy & ALSYUNDAWY IT SOLUTION (GPLv3).
- **Notepad++** — Don Ho & Notepad++ Contributors (GPLv3).
- **Apple Inc.** — AppKit, SwiftUI, and macOS Platform SDKs.
