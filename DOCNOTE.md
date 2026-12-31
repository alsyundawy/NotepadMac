<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

# NotepadMac Engineering & Architecture Release Notes (`DOCNOTE.md`)

**Version**: `1.4.0` (Build `2027.01`)
**Release Date**: `2027-01-01`
**Architecture**: Universal Mach-O Binary — Apple Silicon (`arm64`, macOS 11.0+) & Intel (`x86_64`, **macOS 10.15 Catalina+**)

---

## 1. Static Engine & Extension Stack (`v1.4.0`)

- **Core Editing (`Scintilla 5.7.0` + `Lexilla 5.6.0`, `C++20`)**: Hardware-accelerated editing across **161 language profiles (`139 / 139` compiled Lexilla 5.6.0 lexers — 100% coverage)** with Scintilla Margin `3` Git gutter indicators, Indicator `8` search/mark highlights, and Indicator `9` native spellcheck squiggles. Added `LexerRegistry+LanguagesSpecialized.swift`, `LexerSyntaxStyleMap+Specialized.swift`, and Lexilla 5.6.0 folding/syntax properties across Rust, Python, Perl, Raku, F#, Julia, Haskell, Bash, SQL, R, GDScript, and ESCSEQ.
- **Finder & External Launch Fix (`NotepadMacApp`, `AppDelegate`, `DocumentManager`, `Info.plist`)**: Implemented `AppDelegate` (`application(_:open:)`, `application(_:openFile:)`, `application(_:openFiles:)`, `application(_:openTempFile:)`) with cold-launch pending queue (`pendingExternalURLs`), SwiftUI `WindowGroup` `.onOpenURL` + `.handlesExternalEvents`, CLI path handling, security-scoped URL access, canonical symlink deduplication, directory/oversized-file guards, untouched empty `"New 1"` tab replacement (`DocumentManager.openExternalDocuments(from:)`), and comprehensive `CFBundleDocumentTypes` extensions/UTIs.
- **Encoding Detection (`Sources/CUchardet` — `uchardet 0.0.8`)**: Statistical charset classification integrated into `EncodingDetector.detectEncoding` and `DocumentManager.decodeFileData` with UTF BOM fast-paths and confidence gating.
- **Perl-Compatible Regex (`Sources/CPCRE2` — `PCRE2 10.45`)**: 8-bit UTF-8 + Unicode character property (`SUPPORT_UNICODE`) engine backing Find Next/Prev, Replace Next/All, Count, Mark All, and Regex highlights with `match_limit = 50,000` and `depth_limit = 250` ReDoS caps; cleaned C11 bridge casts in `CPCRE2Bridge.c` (`0` cppcheck warnings).
- **Side-by-Side Document Compare (`Differ 1.4.6`)**: Myers line diffing rendered side-by-side (`DocumentCompareView`) with `Only Changes` filter, tab context menu trigger (`Compare With Active Tab`), and document swap.
- **Responsive Sandboxed Markdown Preview (`Sources/CMarkdown` — `cmark-gfm 0.29.0.gfm.12`)**: Full GFM extensions (`table`, `strikethrough`, `autolink`, `tagfilter`, `tasklist`), strict Content-Security-Policy, omitted `CMARK_OPT_UNSAFE`, JavaScript disabled in `WKWebView`, external link delegation, plus mobile-first `<meta name="viewport">`, `@media (max-width: 600px)`, and horizontally contained scrollable tables.
- **AST Symbol Outline (`Sources/CTreeSitter` — `tree-sitter 0.27.2`)**: Parallel incremental AST extraction across 7 bundled MIT grammars (`Swift`, `C/C++`, `Python`, `JavaScript/TypeScript`, `Lua`, `JSON`, `Rust`) with `OutlineGroup`-free Catalina UI (`SymbolOutlineSidebar`) and `SCI_ENSUREVISIBLEENFORCEPOLICY` jump-to-line navigation.
- **Sandboxed Lua 5.5.1 + Extensions (`Sources/CLuaExtensions` — `LPeg 1.1.0`, `luautf8 0.3.0`)**: Preloaded into `package.preload` (`require("lpeg")`, `require("luautf8")`) without `luaopen_utf8` symbol collisions and with `lfs` omitted for strict sandbox isolation.
- **Native Spelling & Git CLI Gutter**: AppKit `NSSpellChecker` with dynamic `NSMenuDelegate` right-click suggestions + UTF-8 byte translation, plus timeout-guarded async `/usr/bin/git` CLI (`diff --unified=0`, `symbolic-ref --short HEAD`) without `libgit2` overhead.

---

## 2. Tab Design & macOS 10.15 Catalina UI Architecture

- **Attached NotepadNext-Inspired Tab Strip (`NotepadTabBar.swift`)**:
  - Custom `TopRoundedRectangle` and `TabThreeSidedBorder` shapes draw `6 pt` circular corners on the **top two corners only**, keeping bottom corners square so the active tab merges directly into the editor pane.
  - The active `2 pt` top accent `Capsule()` is inset inside `[radius + 2, width - radius - 2]` so accent color never bleeds onto rounded corners.
  - Resting inactive tabs are borderless and separated by clean `1 pt x 14 pt` vertical dividers; tab height is locked at `30 pt`.
- **Catalina Backwards-Compatibility Shims (`CatalinaCompat.swift`)**:
  - `CatalinaAppRunner` boots an `NSWindow` + `NSHostingController(rootView: MainEditorView())`, native `NSMenu`, and wires `AppDelegate.attach(documentManager:)` on macOS 10.15 while `NotepadMacApp` (`SwiftUI App`) runs on macOS 11.0+.
  - `CompatSymbol`, `CompatTextEditor`, `CompatColorPicker`, `CompatMenuButton`, `CompatProgressView`, and `CompatScrollContainer` provide smooth feature parity across macOS 10.15–26.

---

## 3. Localization, Dead-Code Cleanup, Security & IDE Hygiene

- **Full Bilingual Synchronization (261 EN / 261 ID Keys)**:
  - Synchronized across menus, editor context menu, status bar, preferences, tools hub (including newly wired localized `Base64 Encode (By Line)` / `Base64 Decode (By Line)`), and dialogs, verified via `scripts/check_i18n_parity.py`.
- **Dead-Code Elimination & C11/C++20 Hygiene**:
  - Removed dead Notification wrapper methods in `DocumentManager.swift` (`duplicateLine`, `deleteLine`, `makeUpperCase`, `makeLowerCase`, `capitalizeText`, `insertDateTime`), unused C bridge shims in `CLuaBridge.h` (`lua_registry_index`, `lua_pop_stack`, `lua_is_noneornil`), unused `@State` properties (`selectedSample` in `LuaConsoleSheet.swift`; `uuidCount`, `epochInput` in `ToolsDialogView.swift`), parameterized update dialog version strings (`CheckUpdateDialogView` / `LocalizationManager`), and wired `MimeTools.base64DecodeByLine(_:)` in UI and tests.
  - Eliminated CppCheck `cstyleCast` / `dangerousTypeCast` in `Sources/CPCRE2/src/CPCRE2Bridge.c` and enforced `const` discipline in `Sources/CMarkdown/src/CMarkdownBridge.c`.
  - Configured `.clangd` (separating `-xc -std=c17` vs `-xc++ -std=c++20` / `-xobjective-c++`), `.clang-tidy`, `.clang-format`, and `.vscode/{settings,c_cpp_properties}.json` (`sourcekit-lsp.disable`, `swift.disableSwiftPackageManagerIntegration`, `clangd.enable: false`, `c-cpp-flylint.enable: false`, `sonarlint.automaticAnalysis: false`, `trunk.autoInit: false`) so local IDE/Java/C++ daemons never overload macOS; heavy checks offload cleanly to the project VM via `vm-exec.sh` and GitHub Actions.
- **CWE Hardening & Static Supply Chain**:
  - **CWE-611**: `.nodeLoadExternalEntitiesNever` on `XMLDocument`.
  - **CWE-22**: Blocked path separators and relative traversal in `applyRenameDocument()`.
  - **CWE-798**: Removed fallback passphrases in encrypted HTML generation.
  - **CWE-190 / CodeQL `#1`–`#3`**: Hardened integer bounds in `Editor.cxx`, `XPM.cxx`, `language.h`, and `luautf8.c`.
  - **CI/CD & Supply-Chain Security**: Configured native macOS CI & release workflows (`ci.yml`, `ci-security.yml`, `ci-sbom.yml`, `codeql.yml`, `docs-lint.yml`, `release.yml`, `scheduled-security.yml`, `upstream-bump.yml`, `build-universal.yml`, `jekyll-gh-pages.yml`, `mega-linter.yml`) with SHA-pinned actions, `thirdparty/versions.lock`, CycloneDX/SPDX SBOMs, keyless Cosign digest signing, and strict SHA-256/`cmp` preservation of the committed `Resources/AppIcon.icns` (`2,494,270` B) across CI builds.

---

## 4. Distribution Artifacts & Verification (`v1.4.0`)

| Artifact                               | Architecture       | Min OS Target    | Purpose                                             |
| :------------------------------------- | :----------------- | :--------------- | :-------------------------------------------------- |
| `NotepadMac-1.4.0-macOS-Universal.dmg` | `x86_64` + `arm64` | `10.15` / `11.0` | Drag-and-drop macOS Disk Image (`hdiutil verify`)   |
| `NotepadMac-1.4.0-macOS-Universal.zip` | `x86_64` + `arm64` | `10.15` / `11.0` | Portable zipped `.app` bundle                       |
| `SHA256SUMS.txt` & `.sigstore.json`    | Platform-agnostic  | All              | SHA-256 digests + keyless Sigstore Cosign signature |
| `notepadmac-1.4.0.{cdx,spdx}.json`     | SBOMs              | All              | CycloneDX 1.5 & SPDX 2.3 static dependency BOMs     |

- `otool -L` verified in macOS CI: zero Homebrew or third-party dynamic library dependencies (`/usr/lib/` and `/System/Library/Frameworks/` only).
- `VERSION`, `AppMetadata.swift`, `Info.plist`, `sonar-project.properties`, and all Markdown documentation files enforced in sync at `1.4.0` by `scripts/check-version-sync.sh`.

---

## 5. `v1.4.0` Audit, Bug-Fix & Hardening Summary

- **Live Lua Editor Bridge & 64 MB Memory Cap**: Replaced `DocumentManager.editorGetSelection()` stub and append-only `editorReplaceSelection(_:)` with real `ScintillaEditorCoordinator` selection access, made main-thread Lua editor mutations synchronous, and added a custom overflow-safe **64 MB allocator cap** (`lua_new_sandbox_state` / `lua_close_sandbox_state` in `CLuaBridge.h`) against OOM exhaustion.
- **Scintilla, Regex & Lexer Fixes**: Fixed backwards wrap-around search in `ScintillaView.mm` (`SCI_SEARCHPREV`), aligned forward/backward PCRE2 regex stepping to UTF-8 codepoint boundaries (`BADUTFOFFSET`), removed unreachable `countMatches` regex branch, stripped trailing `\r` on CRLF copy-marked-lines, and replaced substring shebang checks with exact interpreter parsing (`wish`/`ssh`).
- **Recovery, Security & Tooling Fixes**: Pruned tampered SHA-256 snapshots on disk (`AutosaveRecoveryManager`), enforced `0700` on existing recovery folders, preserved IANA encoding names across recovery, blocked overwriting or Lua-mutating `isReadOnly` documents, hardened `CheckUpdateDialogView` release URL validation (`https`, exact `github.com`, no userinfo, `standardized.path`) and failure icon state, refreshed Git gutter on save, zeroized PBKDF2 derived key memory in `CryptoTools.swift`, marshaled `NSSpellChecker.closeSpellDocument` to main thread, fixed uppercase `0X` hex parsing, JWT invalid Base64 errors, and `quotedPrintableDecode` combining scalars, wired `ToolsDialogView` placeholder/Base64 padding/indent/UUID controls and `LuaConsoleSheet` running guard, clarified `tree-sitter-c` grammar scope for C-family outlines, expanded `CatalinaAppRunner` menus (including localized Help title) and `Shift_JIS`/`Windows-1252` encoding menus, raised CI macOS job timeouts to `45m`, and bumped `softprops/action-gh-release` to `v3.1.1`.

---

## 6. Third-Party Credits & Acknowledgments

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, ALSYUNDAWY IT SOLUTION.
- **Scintilla (v5.7.0) & Lexilla (v5.6.0)** — Neil Hodgson & Contributors (HPND License).
- **Lua Programming Language (v5.5.1)** — Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo / PUC-Rio (MIT License).
- **NotepadNext** — Alexey Shcherbakov & Contributors (GPLv3) for attached tab strip inspiration.
- **SparkNotePad / Notepad++ / Notepad-- / Notepad2 / Notepad3 / Notepad4** — UI ergonomics & editor inspirations.
- **Apple Inc.** — AppKit, SwiftUI, CryptoKit, WebKit, and macOS Platform SDKs.
