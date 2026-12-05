# Third-Party Notices & Open-Source Attribution (`NotepadMac`)

NotepadMac is licensed under the **GNU General Public License v3.0 or later (`GPL-3.0-or-later`)**; see [LICENSE](LICENSE). All bundled third-party C, C++, and Swift components compile statically into the application binary with zero external Homebrew or third-party dynamic library dependencies.

---

## Bundled Core & `v1.2.0` Static Modules

Each component below compiles statically into `NotepadMac` (zero third-party runtime `.dylib` dependencies), uses a `GPL-3.0-or-later`-compatible license, and supports macOS 10.15 Catalina (`x86_64`) and macOS 11.0+ (`arm64`):

| Module / Component       | Upstream Library                                                         | Version           | License                           | Upstream Attribution                                                                                 |
| :----------------------- | :----------------------------------------------------------------------- | :---------------- | :-------------------------------- | :--------------------------------------------------------------------------------------------------- |
| `Sources/ScintillaCocoa` | **Scintilla (Cocoa)**                                                    | `5.7.0`           | HPND                              | Neil Hodgson & Contributors (<https://www.scintilla.org>)                                            |
| `Sources/ScintillaCocoa` | **Lexilla**                                                              | `5.6.0`           | HPND                              | Neil Hodgson & Contributors (<https://www.scintilla.org/Lexilla.html>)                               |
| `Sources/CLua`           | **Lua**                                                                  | `5.5.1`           | MIT                               | Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo / PUC-Rio (<https://www.lua.org>) |
| `Sources/CUchardet`      | **uchardet**                                                             | `0.0.8`           | MPL-1.1 / GPL-2.0+ / LGPL-2.1+    | Freemake / Bygfoot / freedesktop.org uchardet Contributors                                           |
| `Sources/CPCRE2`         | **PCRE2** (8-bit UTF-8 / UCP)                                            | `10.45`           | BSD-3-Clause with PCRE2 exception | Philip Hazel (<https://github.com/PCRE2Project/pcre2>)                                               |
| SwiftPM (`Differ`)       | **Differ**                                                               | `1.4.6`           | MIT                               | Tony Arnold (<https://github.com/tonyarnold/Differ>)                                                 |
| `Sources/CMarkdown`      | **cmark-gfm**                                                            | `0.29.0.gfm.12`   | BSD-2-Clause + MIT                | John MacFarlane & GitHub (<https://github.com/github/cmark-gfm>)                                     |
| `Sources/CLuaExtensions` | **LPeg** & **luautf8**                                                   | `1.1.0` / `0.3.0` | MIT                               | Roberto Ierusalimschy (PUC-Rio) & Xavier Wang (`starwing/luautf8`)                                   |
| `Sources/CTreeSitter`    | **tree-sitter** + 7 MIT grammars (C, JS, JSON, Lua, Python, Rust, Swift) | `0.27.2`          | MIT                               | Max Brunsfeld, Tree-sitter Org & Alex Pinkus (`tree-sitter-swift` `0.7.4`)                           |

Native system integrations with zero extra bundled binaries:

- **Spell Checking**: Apple `AppKit` `NSSpellChecker` (Scintilla Indicator `9` squiggles + right-click suggestions).
- **Git Diff Gutter & Branch**: Asynchronous `/usr/bin/git` CLI (`diff --unified=0`, `symbolic-ref --short HEAD`) rendered in Scintilla Margin `3` and Status Bar.
