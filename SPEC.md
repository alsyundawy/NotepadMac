# Specification: NotepadMac

## 1. Objective

NotepadMac is a production-ready, high-performance native macOS text editor combining the power of the Scintilla Cocoa 5.7.0 editing engine + Lexilla 5.6.0 syntax highlighters with a modern SwiftUI chrome, NotepadNext-style attached tabs, and embedded Lua 5.5.1 scripting.

Target audience: Developers, sysadmins, writers, and power users who want a lightweight, lightning-fast, native macOS alternative to Notepad++ and NotepadNext with zero Electron overhead.

## 2. Tech Stack & Requirements

- **Version**: 1.2.0 (`Build 2026.12`)
- **Platform**: macOS 10.15 (Catalina) and later (`x86_64` 10.15+ / `arm64` 11.0+)
- **Architecture**: Universal binary (`arm64` Apple Silicon + `x86_64` Intel)
- **Language**: Swift 5.9+ / 6.x, Objective-C++ (C++20), Static C11 (`CLua`, `CLuaExtensions`, `CPCRE2`, `CMarkdown`, `CTreeSitter`) & C++ (`CUchardet`)
- **Editor Core**: Scintilla 5.7.0 (Cocoa port) + Lexilla 5.6.0
- **Enhancement Engines**: `uchardet 0.0.8`, `PCRE2 10.45` (ReDoS-bounded), `Differ 1.4.6`, `cmark-gfm 0.29.0.gfm.12`, `LPeg 1.1.0` + `luautf8 0.3.0`, `tree-sitter 0.27.2` (Swift, C/C++, Python, JS, Lua, JSON, Rust), Apple `NSSpellChecker`, and async `/usr/bin/git` CLI
- **Scripting Engine**: Embedded Lua 5.5.1 via native `CLua` + `CLuaExtensions`
- **UI Framework**: SwiftUI (Chrome, Toolbar, NotepadNext-style Tab Bar, Status Bar, Preferences, Lua Console, Compare View, Symbol Outline, Markdown Preview) + AppKit (`NSViewRepresentable` / `WKWebView` bridge)
- **Build System**: Swift Package Manager + Shell packaging scripts for universal `.app` bundle, `.zip`, and `.dmg`

## 3. Supported Languages & Lexers (94 Languages)

1. **Core Languages (31)**: Plain Text (`null`), Lua 5.5.1 (`lua` with `global` & multi-set builtins), Python 3.13/3.14 (`python` with PEP 701/750 & decorator attributes), Swift (`cpp`), C / C++ (`cpp`), Objective-C / C++ (`cpp`), Rust (`rust`), Go (`cpp`), Zig (`zig`), JavaScript (`cpp`), TypeScript (`cpp`), HTML (`hypertext`), CSS / SCSS / Less (`css`), PHP (`hypertext`), Ruby (`ruby`), Perl (`perl`), Shell / Bash / Zsh (`bash`), PowerShell (`powershell`), Batch (`batch`), Java (`cpp`), C# (`cpp`), SQL (`sql`), XML / Plist / SVG (`xml`), JSON / JSON5 / JSONC (`json`), YAML (`yaml`), TOML (`toml`), Markdown (`markdown`), Diff / Patch (`diff`), Makefile (`makefile`), CMake (`cmake`), Properties / INI / Env (`props`).
2. **Extended & Modern Lexilla 5.6.0 Profiles (63)**: Ada (`ada`), AsciiDoc (`asciidoc`), Assembly (`asm`), BibTeX (`bib`), Clojure (`lisp`), COBOL (`COBOL`), CoffeeScript (`coffeescript`), Apache / Nginx Config (`conf`), Crontab (`nncrontab`), Csound (`csound`), D (`d`), Dart (`dart`), Dockerfile (`bash`), Eiffel (`eiffel`), Elixir (`ruby`), Erlang (`erlang`), Error Log (`errorlist`), Forth (`forth`), Fortran (`fortran`), FreeBASIC (`freebasic`), F# (`fsharp`), GDScript (`gdscript` native lexer), Gettext PO (`po`), GLSL / HLSL / WGSL (`cpp`), GraphQL (`python`), Groovy (`cpp`), Haskell (`haskell`), Haxe (`cpp`), Inno Setup (`inno`), Julia (`julia`), Kotlin (`cpp`), LaTeX (`latex`), Common Lisp / Scheme (`lisp`), MATLAB (`matlab`), Mojo (`python`), MSSQL T-SQL (`mssql`), MySQL (`mysql`), Nim (`nim`), Nix (`nix`), NSIS (`nsis`), OCaml (`caml`), GNU Octave (`octave`), Pascal / Delphi (`pascal`), PostScript (`ps`), POV-Ray (`pov`), Protobuf (`cpp`), PureBASIC (`purebasic`), R (`r`), Raku (`raku`), Windows Registry (`registry`), Scala (`cpp`), Smalltalk (`smalltalk`), Standard ML (`SML`), Solidity (`cpp`), SystemVerilog (`verilog`), Tcl / Tk (`tcl`), Terraform / HCL (`nix`), TeX (`tex`), txt2tags (`txt2tags`), Verilog HDL (`verilog`), VHDL (`vhdl`), Visual Basic / VBScript (`vb`), Visual Prolog (`visualprolog`).

## 4. Built-in Editor Themes (15 Themes)

1. **SparkNotePad Light** (`#fafbfc`)
2. **SparkNotePad Dark** (`#1e1e2e`)
3. **Catppuccin Mocha**, **Catppuccin Latte**, **Tokyo Night**, **Nord Dark**, **Gruvbox Dark**
4. **One Dark Pro** (`#282c34`, default dark), **Dracula**, **Monokai**, **Ayu Dark**
5. **GitHub Dark**, **GitHub Light**, **Solarized Dark**, **Solarized Light**

## 5. UI Architecture & Components

- **Toolbar**: Permanent dark toolbar (`#21252b`) with productivity actions, zoom controls, Lua Console, and Tools Hub triggers.
- **Tab Bar (`NotepadTabBar`)**: Refined NotepadNext-inspired attached top-rounded tabs (`TopRoundedRectangle` + `TabThreeSidedBorder` with smooth `6pt` circular arc on top two corners only, clean borderless resting inactive tabs with vertical hairlines, uniform `30pt` height without stiff animations or hover jitter), `2pt` sleek top accent stripe, subtle tint gradient on custom-colored tabs, quick-actions Open Tabs switcher, double-click new tab, tab reorder left/right, and zero-focus-ring close buttons.
- **Editor Area**: `NSViewRepresentable` (`ScintillaView` 5.7.0) with lexer-aware syntax styling (`LexerSyntaxStyleMap`), line numbers, code folding margin, Git CLI diff gutter (Margin `3`), `NSSpellChecker` red squiggles (Indicator `9`) + right-click suggestions, PCRE2 regex find/replace, multi-selection + column-to-multi-edit, and native context menu.
- **Sidebars & Split Panes**: Tree-sitter AST Document Symbol Outline (`⌥⌘O`), sandboxed `cmark-gfm` `WKWebView` Markdown Live Preview (`⌥⌘M`), and side-by-side `Differ` Document Compare (`Compare Documents...`).
- **Status Bar**: Live cursor position, selection length, line count, Git branch indicator, encoding, line endings (LF/CRLF/CR), lexer switcher, and theme picker.
- **Lua Scripting Console & Tools Hub**: Interactive Lua 5.5.1 sheet (`⌥⌘L`) + Hash, MIME, Converter, AES-256-GCM Crypto, and Web/JSON/HTML Formatter/Encryptor tools (`⌃⌘T`).

## 6. Commands

- Build Debug: `swift build`
- Build Release (Native): `swift build -c release`
- Run Live Engine & Unit Verification: `./scripts/test-runner.sh`
- Build Universal Binary (`arm64` + `x86_64`), App Bundle & ZIP: `./scripts/build-app.sh`
- Package Universal DMG Disk Image: `./scripts/build-dmg.sh`

## 7. Boundaries & Invariants

- **Always**: Verify C++20 compilation with zero warnings, verify every `LexerRegistry` language against live `ScintillaCreateLexer` and `LexerSyntaxStyleMap`, validate inputs and snapshots with SHA-256, and run linters/tests before committing.
- **Never**: Embed Electron/WebViews for editing or block the main thread during file I/O or network update queries.
- **Success Criteria**: Clean universal binary (`arm64` for macOS 11.0+ + `x86_64` for macOS 10.15+), zero SwiftLint/ShellCheck/compiler errors, zero dead code, and all 94 language profiles verified live against Lexilla 5.6.0.
