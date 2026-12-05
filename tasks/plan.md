# Implementation Plan: NotepadMac

## Architecture Overview (v1.1.0)

NotepadMac is structured in three clear architectural layers:

1. **Core Engine Layer (C++20 / Objective-C++)**:
   - `ScintillaCocoa`: Official Scintilla 5.7.0 Cocoa engine (`ScintillaView`, `ScintillaCocoa`, `PlatCocoa`, `CellBuffer`, `Editor`, etc.) compiled with C++20 targeting macOS 10.15+ (`x86_64`) and macOS 11.0+ (`arm64`).
   - `Lexilla`: Official Lexilla 5.6.0 syntax lexers (125 lexer sources, 139 canonical factories across `LexCPP`, `LexRust`, `LexZig`, `LexPython`, `LexMarkdown`, `LexGDScript`, `LexRaku`, etc.).
   - `CLua`: Official embedded Lua 5.5.1 C runtime.
   - Clean Objective-C++ bridging header exposing `ScintillaView`, `ScintillaCreateLexer`, and `ScintillaSetLexer` to Swift.
2. **Bridge, Styling & Scripting Layer (Swift 5.9+ / 6.x)**:
   - `ScintillaEditorRepresentable` & `ScintillaEditorRepresentable+SyntaxStyling`: `NSViewRepresentable` wrapping `ScintillaView` with lexer-aware `LexerSyntaxStyleMap` (`SciLexer.h` slots, bold/italic/underline/eolfill) and multi-set keyword/property assignment.
   - `ScintillaEditorCoordinator`: Delegate coordinator managing Scintilla notifications, search/mark, keyboard shortcuts, autocomplete, and document sync.
   - `LuaEngine`: Sandboxed Lua 5.5.1 service exposing `editor.*` automation APIs.
   - `LexerRegistry`: 94 language profiles across Core, Data/Web, Extended, and Modern Lexilla/compiler ecosystems with path-basename and shebang detection.
   - `Theme`: 15 built-in dark and light developer themes with Scintilla BGR color conversion.
3. **User Interface Chrome (SwiftUI + AppKit / macOS 10.15 Catalina+)**:
   - `DocumentManager` & `AppMetadata`: Observable state handling open tabs, reorder actions, rename/coloring, unsaved-change guards, and centralized version metadata (`1.1.0`, `macOS 10.15`).
   - `NotepadToolbar`: Permanent dark `#21252b` toolbar with productivity actions and tooltips.
   - `NotepadTabBar`: Refined NotepadNext-style attached tabs (top two corners smoothly curved `6pt` via circular arcs, clean resting dividers, uniform `30pt` height, animation-free switching), custom tab colors, quick-actions Open Tabs switcher, double-click new tab, and tab reorder actions.
   - `FindReplaceBar` & `FindReplaceDialogView`: Inline and modal search, replace, regex, and Mark hub.
   - `ToolsDialogView`: Hash, MIME, Converter, AES-256-GCM Crypto, and HTML/CSS/JS/JSON Developer Tools.
   - `NotepadStatusBar`, `PreferencesView`, `AboutView`, `LuaConsoleSheet`, `CrashRecoverySheet`, `RenameTabSheet`, `CheckUpdateDialogView`.

## Execution Order (v1.1.0 Upgrade & Catalina Compatibility)

1. Configure `Package.swift`, `Resources/Info.plist`, and throttled (`-j 2`) build scripts to C++20 and macOS 10.15 Catalina+ (`x86_64` 10.15+ & `arm64` 11.0+).
2. Sync Scintilla 5.7.0 & Lexilla 5.6.0 into `Sources/ScintillaCocoa/` preserving Cocoa dark chrome, `columnSelToMultiEdit`, wheel snap/accel, and macOS delete shortcuts while adding macOS 10.15 runtime fallbacks and eliminating dead code.
3. Centralize version constants in `AppMetadata.swift` (`1.1.0`, Build `2026.12`, `macOS 10.15`) and add `CatalinaCompat.swift` + `CatalinaAppRunner`.
4. Upgrade `LexerRegistry` (94 profiles, Lua 5.5.1 `global`, native `gdscript`, `typescript`, `bibtex`, Lexilla 5.6.0 properties) and implement `LexerSyntaxStyleMap`.
5. Refine `NotepadTabBar.swift` with attached top-two-corner rounded NotepadNext tabs (`6pt` arc curve, clean resting tabs, zero stiff animations) and quick-actions switcher + tab reorder support.
6. Update all documentation, metadata references, unit tests, and run live engine verification, linters, and universal builds.
