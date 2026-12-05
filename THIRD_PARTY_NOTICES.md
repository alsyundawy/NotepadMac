# Third-Party Notices & Open-Source Attribution (`NotepadMac`)

NotepadMac is licensed under the **GNU General Public License v3.0 or later (`GPL-3.0-or-later`)**; see [LICENSE](LICENSE). All bundled third-party C, C++, and Swift components compile statically into the application binary with zero external Homebrew or third-party dynamic library dependencies.

---

## Bundled Core Engines (Active)

| Component             | Version | License | Target / Directory               | Upstream Attribution                                                                                 |
| :-------------------- | :------ | :------ | :------------------------------- | :--------------------------------------------------------------------------------------------------- |
| **Scintilla (Cocoa)** | `5.7.0` | HPND    | `Sources/ScintillaCocoa`         | Neil Hodgson & Scintilla Contributors (<https://www.scintilla.org>)                                  |
| **Lexilla**           | `5.6.0` | HPND    | `Sources/ScintillaCocoa/lexilla` | Neil Hodgson & Lexilla Contributors (<https://www.scintilla.org/Lexilla.html>)                       |
| **Lua**               | `5.5.1` | MIT     | `Sources/CLua`                   | Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo / PUC-Rio (<https://www.lua.org>) |

---

## Planned / Integrated `v1.2.0` Static Modules

Each `v1.2.0` third-party module below uses a `GPL-3.0-or-later`-compatible license, supports macOS 10.15 Catalina (`x86_64`) and macOS 11.0+ (`arm64`), and builds statically into its dedicated SPM target:

| Module Target            | Upstream Library                 | License                           | Role in NotepadMac `v1.2.0`                           |
| :----------------------- | :------------------------------- | :-------------------------------- | :---------------------------------------------------- |
| `Sources/CUchardet`      | **uchardet**                     | MPL-1.1 / GPL-2.0+ / LGPL-2.1+    | Automatic file encoding / charset detection           |
| `Sources/CPCRE2`         | **PCRE2** (8-bit UTF-8 / UCP)    | BSD-3-Clause with PCRE2 exception | Perl-compatible regex find/replace with ReDoS bounds  |
| SwiftPM (`Differ`)       | **Differ** (`tonyarnold/Differ`) | MIT                               | Line-level diffing for side-by-side Document Compare  |
| `Sources/CMarkdown`      | **cmark-gfm**                    | BSD-2-Clause + MIT                | Sandboxed GitHub-Flavored Markdown HTML preview       |
| `Sources/CLuaExtensions` | **LPeg** & **luautf8**           | MIT                               | Lua 5.5.1 pattern matching and UTF-8 string utilities |
| `Sources/CTreeSitter`    | **tree-sitter** + MIT grammars   | MIT                               | Parallel incremental AST Document Symbol Outline      |
