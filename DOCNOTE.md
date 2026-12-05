# NotepadMac Engineering & Architecture Release Notes (`DOCNOTE.md`)

**Version**: `1.1.0` (Build `2026.12`)
**Release Date**: `2026-12-05`
**Architecture**: Universal Mach-O Binary — Apple Silicon (`arm64`, macOS 11.0+) & Intel (`x86_64`, **macOS 10.15 Catalina+**)

---

## 1. Engine Upgrades (`Scintilla 5.7.0` + `Lexilla 5.6.0` + `Lua 5.5.1`)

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

## 3. Localization, Accessibility, Security & Reliability Hardening (`v1.1.0`)

- **Full Bilingual Synchronization (226 EN / 226 ID Keys)**:
  - Menus (`NotepadMenuCommands.swift`, `CatalinaAppRunner`), right-click context menu (`ScintillaEditorCoordinator+ContextMenu.swift`), `MainEditorView`, `NotepadStatusBar`, `PreferencesView`, `AboutView`, `LuaConsoleSheet`, `CrashRecoverySheet`, `CheckUpdateDialogView`, `FindReplaceDialogView`, and `ToolsDialogView` react immediately via `LocalizationManager.shared`.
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
  - **CWE-190 / CodeQL `#1` & `#2` (`ScintillaCocoa`)**: Cast `Sci::Line` and `size_t` operands prior to multiplication in `Editor.cxx` (`PositionUpOrDown`) and `XPM.cxx` (`XPM::Init`, `Draw`, `PixelAt`, `RGBAImage::SetPixel`), adding explicit pixel-count limits and row-length clamping.
- **VoiceOver Accessibility**:
  - Added `.accessibility(addTraits: .isButton)` and icon `.accessibility(label:)` / `.accessibility(hidden: true)` annotations compatible with macOS 10.15+.

## 4. Build Artifacts, Checksums & Tooling Health (`v1.1.0`)

| Artifact                                     | Architecture       | Min OS Target    | Size     | SHA-256                                                            |
| :------------------------------------------- | :----------------- | :--------------- | :------- | :----------------------------------------------------------------- |
| `build/NotepadMac-1.1.0-macOS-Universal.dmg` | `x86_64` + `arm64` | `10.15` / `11.0` | `5.9 MB` | `38df4de714aa3e53b4000b11e84c07d9c3ec83fc46b69b1eb95d3606920cea27` |
| `build/NotepadMac-1.1.0-macOS-Universal.zip` | `x86_64` + `arm64` | `10.15` / `11.0` | `5.1 MB` | `89c20cf0aa676c71e24b48aa9cf5eff0df54441481edb006d22ecfcf6189ff28` |

- `otool -L` verified: zero Homebrew or third-party dynamic library dependencies (`/usr/lib/` and `/System/Library/Frameworks/` only).
- `hdiutil verify`: `VALID` CRC32 disk image verification.
- `compile_commands.json` regenerated with all 209 active `.cxx`, `.mm`, and `.c` compilation units (`-std=c++20`, `/usr/bin/clang++`), zero stale references, paired with `.yamllint.yml` and exact SonarLint standalone globs in `.vscode/settings.json`.

## 5. Third-Party Credits & Acknowledgments

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, ALSYUNDAWY IT SOLUTION.
- **Scintilla (v5.7.0) & Lexilla (v5.6.0)** — Neil Hodgson & Contributors (HPND License).
- **Lua Programming Language (v5.5.1)** — Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo / PUC-Rio (MIT License).
- **NotepadNext** — Alexey Shcherbakov & Contributors (GPLv3) for attached tab strip inspiration.
- **SparkNotePad / Notepad++ / Notepad-- / Notepad2 / Notepad3 / Notepad4** — UI ergonomics & editor inspirations.
- **Apple Inc.** — AppKit, SwiftUI, CryptoKit, and macOS Platform SDKs.
