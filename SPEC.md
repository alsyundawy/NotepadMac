<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

# Specification: NotepadMac

## 1. Objective

NotepadMac is a production-ready, high-performance native macOS text editor combining the power of the Scintilla Cocoa 5.7.0 editing engine + Lexilla 5.6.0 syntax highlighters with a modern SwiftUI chrome, NotepadNext-style attached tabs, Finder external file association, and embedded Lua 5.5.1 scripting.

Target audience: Developers, sysadmins, writers, and power users who want a lightweight, lightning-fast, native macOS alternative to Notepad++ and NotepadNext with zero Electron overhead.

## 2. Tech Stack & Requirements

- **Version**: `1.4.0` (`Build 2027.01`, canonical `VERSION` file enforced by `scripts/check-version-sync.sh`)
- **Platform**: macOS 10.15 (Catalina) and later (`x86_64` 10.15+ / `arm64` 11.0+)
- **Architecture**: Universal binary (`arm64` Apple Silicon + `x86_64` Intel)
- **Language**: Swift 5.9+ / 6.x, Objective-C++ (C++20), Static C17 (`CLua`, `CLuaExtensions`, `CPCRE2`, `CMarkdown`, `CTreeSitter`) & C++ (`CUchardet`)
- **Editor Core**: Scintilla 5.7.0 (Cocoa port) + Lexilla 5.6.0
- **Enhancement Engines**: `uchardet 0.0.8`, `PCRE2 10.45` (ReDoS-bounded), `Differ 1.4.6`, `cmark-gfm 0.29.0.gfm.12`, `LPeg 1.1.0` + `luautf8 0.3.0`, `tree-sitter 0.27.2` (Swift, C/C++, Python, JS, Lua, JSON, Rust), Apple `NSSpellChecker`, and async `/usr/bin/git` CLI
- **Scripting Engine**: Embedded Lua 5.5.1 via native `CLua` (custom 64 MB memory-capped sandbox allocator + `2M` instruction hook) + `CLuaExtensions`
- **UI Framework**: SwiftUI (Chrome, Toolbar, NotepadNext-style Tab Bar, Status Bar, Preferences, Lua Console, Compare View, Symbol Outline, Markdown Preview) + AppKit (`NSViewRepresentable` / `WKWebView` bridge / `NSApplicationDelegate` Finder open queue)
- **Build System**: Swift Package Manager + Shell packaging scripts for universal `.app` bundle, `.zip`, and `.dmg`, verified via CycloneDX 1.5 / SPDX 2.3 SBOMs and keyless Cosign digests

## 3. Supported Languages & Lexers (161 Languages Covering All 139 / 139 Native Lexilla Lexers)

1. **Core Languages (31)**: Plain Text (`null`), Lua 5.5.1 (`lua` with `global` & multi-set builtins), Python 3.13/3.14 (`python` with PEP 701/750 `t`-strings & decorator attributes), Swift (`cpp`), C / C++ (`cpp`), Objective-C / C++ (`cpp`), Rust (`rust`), Go (`cpp`), Zig (`zig`), JavaScript (`cpp`), TypeScript (`cpp`), HTML (`hypertext`), CSS / SCSS / Less (`css`), PHP (`hypertext`), Ruby (`ruby`), Perl (`perl`), Shell / Bash / Zsh (`bash`), PowerShell (`powershell`), Batch (`batch`), Java (`cpp`), C# (`cpp`), SQL (`sql`), XML / Plist / SVG (`xml`), JSON / JSON5 / JSONC (`json`), YAML (`yaml`), TOML (`toml`), Markdown (`markdown`), Diff / Patch (`diff`), Makefile (`makefile`), CMake (`cmake`), Properties / INI / Env (`props`).
2. **Extended, Modern & Specialized Lexilla 5.6.0 Profiles (130)**: Ada (`ada`), AsciiDoc (`asciidoc`), Assembly (`asm`), ASN.1 (`asn1`), Asymptote (`asy`), AutoIt v3 (`au3`), AviSynth (`avs`), BibTeX (`bib`), BlitzBasic (`blitzbasic`), Clarion (`clarion`), Clarion Case-Insensitive (`clarionnocase`), Clojure (`lisp`), COBOL (`COBOL`), CoffeeScript (`coffeescript`), C/C++ Case-Insensitive (`cppnocase`), .NET CIL / MSIL (`cil`), Apache / Nginx Config (`conf`), Crontab (`nncrontab`), Csound (`csound`), D (`d`), Dart (`dart`), DataFlex (`dataflex`), Dockerfile (`bash`), ECL (`ecl`), Eiffel (`eiffel`, `eiffelkw`), Elixir (`ruby`), Erlang (`erlang`), Error Log (`errorlist`), Forth (`forth`), Fortran (`fortran`), Fortran 77 (`f77`), FreeBASIC (`freebasic`), F# (`fsharp`), GDScript (`gdscript`), Gettext PO (`po`), GLSL / HLSL / WGSL (`cpp`), GNU Assembler (`as`), GraphQL (`python`), Groovy (`cpp`), Haskell (`haskell`), Haxe (`cpp`), IEC 61131 Structured Text (`fcST`), Inno Setup (`inno`), Intel HEX (`ihex`), Julia (`julia`), KiXtart (`kix`), Kotlin (`cpp`), LaTeX (`latex`), Common Lisp / Scheme (`lisp`), Literate Haskell (`literatehaskell`), MATLAB (`matlab`), Modula-2/3 (`modula`), Mojo (`python`), MSSQL (`mssql`), MySQL (`mysql`), Nim (`nim`), Nix (`nix`), NSIS (`nsis`), OCaml (`caml`), GNU Octave (`octave`), Pascal / Delphi (`pascal`), PostScript (`ps`), POV-Ray (`pov`), Progress / OpenEdge ABL (`abl`), Protobuf (`cpp`), PureBASIC (`purebasic`), R (`r`), Raku (`raku`), REBOL (`rebol`), Windows Registry (`registry`), SAS (`sas`), Scala (`cpp`), Smalltalk (`smalltalk`), SPICE (`spice`), Standard ML (`SML`), Solidity (`cpp`), Stata (`stata`), SystemVerilog (`verilog`), Tcl / Tk (`tcl`), Terraform / HCL (`nix`), TeX (`tex`), troff / Man Page (`troff`), txt2tags (`txt2tags`), VBScript (`vbscript`), Verilog HDL (`verilog`), VHDL (`vhdl`), Visual Basic .NET (`vb`), Visual Prolog (`visualprolog`), plus all specialized industrial & retro Lexilla 5.6.0 lexers (`a68k`, `abaqus`, `apdl`, `ave`, `baan`, `bullant`, `DMAP`, `DMIS`, `edifact`, `escript`, `escseq`, `flagship`, `gap`, `gui4cli`, `hollywood`, `indent`, `kvirc`, `lot`, `lout`, `magiksf`, `maxima`, `metapost`, `mmixal`, `nimrod`, `opal`, `oscript`, `phpscript`, `PL/M`, `powerbasic`, `powerpro`, `scriptol`, `sinex`, `sorcins`, `specman`, `srec`, `TACL`, `tads3`, `TAL`, `tcmd`, `tehex`, `x12`).

## 4. Built-in Editor Themes (15 Themes)

1. **SparkNotePad Light** (`#fafbfc`)
2. **SparkNotePad Dark** (`#1e1e2e`)
3. **Catppuccin Mocha**, **Catppuccin Latte**, **Tokyo Night**, **Nord Dark**, **Gruvbox Dark**
4. **One Dark Pro** (`#282c34`, default dark), **Dracula**, **Monokai**, **Ayu Dark**
5. **GitHub Dark**, **GitHub Light**, **Solarized Dark**, **Solarized Light**

## 5. UI Architecture & Components

- **Toolbar**: Permanent dark toolbar (`#21252b`) with productivity actions, zoom controls, Lua Console, and Tools Hub triggers.
- **Tab Bar (`NotepadTabBar`)**: Refined NotepadNext-inspired attached top-rounded tabs (`TopRoundedRectangle` + `TabThreeSidedBorder` with smooth `6pt` circular arc on top two corners only, clean borderless resting inactive tabs with vertical hairlines, uniform `30pt` height), `2pt` top accent stripe, subtle tint gradient on custom-colored tabs, quick-actions Open Tabs switcher, double-click new tab, tab reorder left/right, and zero-focus-ring close buttons.
- **Finder & External Launch Routing (`NotepadMacApp`, `AppDelegate`, `DocumentManager`)**: Handles cold & warm Finder opens via `application(_:open:)`, `application(_:openFile:)`, `application(_:openFiles:)`, SwiftUI `.onOpenURL`, `.handlesExternalEvents`, and CLI arguments; validates security-scoped access, rejects directories/oversized files safely, deduplicates canonical symlinks, and replaces untouched initial blank `"New 1"` tabs cleanly.
- **Editor Area**: `NSViewRepresentable` (`ScintillaView` 5.7.0) with lexer-aware syntax styling (`LexerSyntaxStyleMap`), line numbers, code folding margin, Git CLI diff gutter (Margin `3`), `NSSpellChecker` red squiggles (Indicator `9`) + right-click suggestions, PCRE2 regex find/replace, multi-selection, and native context menu.
- **Sidebars & Split Panes**: Tree-sitter AST Document Symbol Outline (`⌥⌘O`), responsive CSP-hardened `cmark-gfm` `WKWebView` Markdown Live Preview (`⌥⌘M`), and side-by-side `Differ` Document Compare (`Compare Documents...`).
- **Status Bar**: Live cursor position, selection length, line count, Git branch indicator, encoding, line endings (LF/CRLF/CR), lexer switcher (`161` languages), and theme picker (`15` themes).
- **Lua Scripting Console & Tools Hub**: Interactive Lua 5.5.1 sheet (`⌥⌘L`) + Hash, MIME (including `base64EncodeByLine` & `base64DecodeByLine`), Converter, AES-256-GCM Crypto, and Developer formatting/encryption tools (`⌃⌘T`).

## 6. Commands

- Build Debug / Release: `swift build` / `swift build -c release`
- Run Live Engine & Unit Verification: `./scripts/test-runner.sh`
- Build Universal Binary (`arm64` + `x86_64`), App Bundle & ZIP: `./scripts/build-app.sh`
- Package Universal DMG Disk Image: `./scripts/build-dmg.sh`
- Verify Parity & SBOMs: `bash scripts/check-version-sync.sh`, `python3 scripts/check_i18n_parity.py`, `python3 scripts/check_upstream_versions.py --pinned-check`, `bash scripts/generate_sbom.sh`

## 7. Boundaries & Invariants

- **Always**: Verify C++20 compilation with zero warnings, verify every `LexerRegistry` language against live `ScintillaCreateLexer` and `LexerSyntaxStyleMap`, validate inputs and snapshots with SHA-256 (pruning tampered files), run linters/tests on VM or CI before committing, and maintain single-source `VERSION = 1.4.0` parity.
- **Never**: Embed Electron/WebViews for editing, spawn heavy local Java/C/C++ linters on macOS, or block the main thread during file I/O or network update queries.
- **Success Criteria**: Clean universal binary (`arm64` for macOS 11.0+ + `x86_64` for macOS 10.15+), zero SwiftLint/ShellCheck/cppcheck/compiler errors, zero dead code, Finder open fixed end-to-end, and all 161 language profiles (`139 / 139` unique Lexilla 5.6.0 lexers) verified live.
