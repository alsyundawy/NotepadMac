<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

# NotepadMac User & Developer Guide

**Version**: `1.4.0` | **Platforms**: macOS `10.15` Catalina+ (`x86_64`) & Apple Silicon (`arm64`)

---

## 1. Getting Started & Finder Integration

1. Download **`NotepadMac-1.4.0-macOS-Universal.dmg`** (or `.zip`) from [GitHub Releases](https://github.com/alsyundawy/NotepadMac/releases).
2. Drag **`NotepadMac.app`** into **`/Applications`**.
3. On first launch (ad-hoc signed open-source binary), Control-click `NotepadMac.app` -> **Open** (or run `xattr -cr /Applications/NotepadMac.app`).
4. Double-click any text, source, script, JSON, YAML, Markdown, SQL, or config file in Finder -> **Open With -> NotepadMac** (or drag onto the Dock icon). NotepadMac opens the file cleanly into focus without leaving a blank `"New 1"` tab behind when launched cleanly.

> [!NOTE]
> NotepadMac builds cleanly from source with zero third-party `.dylib` dependencies:
>
> ```bash
> CC=/usr/bin/clang CXX=/usr/bin/clang++ ./scripts/build-app.sh
> ./scripts/build-dmg.sh
> ```

---

## 2. Tabs, Files & Encodings

- **Attached Tab Strip (`NotepadNext` Style)**: Top-two-corner curved active tab sits seamlessly flush with the code surface with a top accent capsule.
- **Tab Reordering & Context Menu**: Right-click any tab to **Rename Tab**, assign a **Tab Color** (10 presets or custom macOS color picker), **Move Tab Left / Right**, **Reveal in Finder**, **Copy Full Path**, **Close Other Tabs**, or **Close Tabs to the Right**.
- **Unsaved Protection & Crash Recovery**: Modified tabs display a red status badge, trigger save prompts on close/quit (`Save` / `Don't Save` / `Cancel`), and save atomic SHA-256-verified snapshots every 10 seconds under `~/Library/Application Support/NotepadMac/Recovery/` (`0700` dir / `0600` files).
- **Automatic Charset Decoding (`uchardet`)**: Files opened from disk are decoded automatically via statistical `uchardet 0.0.8` detection (UTF-8, UTF-16/32 BOM, Shift_JIS, EUC-KR, Big5, GB18030, ISO-8859-1, Windows-1252, and more) without silent empty truncation.
- **Compare Documents & Live Markdown Preview**: Right-click any tab (`Compare With Active Tab`) to open side-by-side line diffs, toggle responsive CSP-hardened Markdown Preview (`⌥⌘M`), or inspect hierarchical AST symbols (`⌥⌘O`).
- **Line Endings & Encoding Conversion**: Switch cleanly via **Format -> Line Endings / File Encoding** or the Status Bar menus (`Unix (LF)`, `Windows (CRLF)`, `Classic Mac (CR)`, `UTF-8`, `UTF-16`, `ASCII`, `ISO-Latin-1`, `Windows-1252`, `Shift_JIS`).

---

## 3. Keyboard Shortcuts Reference

| Category        | Action                                           | Shortcut                            |
| :-------------- | :----------------------------------------------- | :---------------------------------- |
| **File**        | New Document                                     | `⌘N`                                |
| **File**        | Open File                                        | `⌘O`                                |
| **File**        | Save / Save As / Save All                        | `⌘S` / `⇧⌘S` / `⌥⌘S`                |
| **File**        | Close Tab / Close All Tabs                       | `⌘W` / `⌥⌘W`                        |
| **File**        | Rename Tab                                       | `⇧⌘R`                               |
| **File**        | Page Setup / Print                               | `⇧⌘P` / `⌘P`                        |
| **Edit**        | Undo / Redo                                      | `⌘Z` / `⇧⌘Z`                        |
| **Edit**        | Cut / Copy / Paste / Select All                  | `⌘X` / `⌘C` / `⌘V` / `⌘A`           |
| **Edit**        | Duplicate Line / Delete Line                     | `⌘D` / `⇧⌘K`                        |
| **Edit**        | Check Spelling While Typing                      | `⌥⌘;`                               |
| **Edit**        | Insert Date / Time (`yyyy-MM-dd HH:mm:ss`)       | `F5`                                |
| **Search**      | Find / Replace / Mark Hub                        | `⌘F` / `⌥⌘F` / `⇧⌘M`                |
| **Search**      | Toggle Inline Find Bar                           | `⇧⌘F`                               |
| **Search**      | Find Next / Find Previous                        | `⌘G` / `⇧⌘G`                        |
| **Search**      | Use Selection for Find                           | `⌘E`                                |
| **Search**      | Go to Line                                       | `⌘L`                                |
| **Format**      | UPPERCASE / lowercase                            | `⇧⌘U` / `⌥⌘U`                       |
| **Format**      | Toggle Word Wrap                                 | `⌥Z`                                |
| **View**        | Markdown Preview / Symbol Outline                | `⌥⌘M` / `⌥⌘O`                       |
| **View**        | Zoom In / Zoom Out / Reset Zoom                  | `⌘+` / `⌘-` / `⌘0`                  |
| **Tools & Lua** | Tools Hub / Hash / MIME / Convert / Crypto / Dev | `⌃⌘T` / `H` / `M` / `C` / `E` / `D` |
| **Tools & Lua** | Lua Scripting Console                            | `⌥⌘L`                               |
| **Preferences** | Open Preferences                                 | `⌘,`                                |

---

## 4. Bilingual UI (`English` & `Bahasa Indonesia` — 261 Synchronized Keys)

1. Open **Preferences (`⌘,`) -> General**.
2. Choose **English (`🇺🇸`)** or **Bahasa Indonesia (`🇮🇩`)** under **Application Language**.
3. Menu bar commands, editor right-click context menus, status bar, dialogs, and Developer/Crypto Tools update reactively without restarting.

---

## 5. Preferences & Indentation

- **Fonts & Sizes**: Choose between `Menlo`, `SF Mono`, `Monaco`, or `Courier New` (`9–36 pt`).
- **Indentation & Spacing**: Select `2`, `4`, or `8` space widths and toggle space-vs-tab indentation (`SCI_SETTABWIDTH`, `SCI_SETINDENT`, `SCI_SETUSETABS`).
- **Themes (15 Built-in) & Languages (161 Profiles / 139 Lexers)**: Switch between `SparkNotePad Light`, `SparkNotePad Dark`, `One Dark Pro`, `Dracula`, `Monokai`, `GitHub Light`, `Solarized Light`, `Catppuccin Mocha`, `Catppuccin Latte`, `Tokyo Night`, `Nord Dark`, `Gruvbox Dark`, `GitHub Dark`, `Solarized Dark`, and `Ayu Dark`, and highlight across all 139 compiled Lexilla 5.6.0 lexers (161 language definitions).

---

## 6. Lua 5.5.1 Scripting Console (`⌥⌘L`)

NotepadMac embeds an isolated **Lua 5.5.1** scripting runtime (`CLua` + `CLuaExtensions` with **LPeg 1.1.0** and **luautf8 0.3.0**) bounded by a `2M` instruction limit and a **64 MB memory allocator cap** (`lfs` stays disabled for sandbox isolation):

```lua
-- Parse words with LPeg and inspect Unicode length via luautf8
local lpeg = require("lpeg")
local u8 = require("luautf8")
local text = editor.getText()
print("Codepoints:", u8.len(text), "Lines:", editor.getLineCount())
```

| Lua API                                | Description                                      |
| :------------------------------------- | :----------------------------------------------- |
| `editor.getText()`                     | Returns full active document text                |
| `editor.setText(text)`                 | Replaces full document text                      |
| `editor.getSelection()`                | Returns active `ScintillaView` selection string  |
| `editor.replaceSelection(text)`        | Replaces active selection via `SCI_REPLACESEL`   |
| `editor.getLineCount()`                | Returns 1-based line count                       |
| `editor.getCurrentLine()`              | Returns current 1-based cursor line              |
| `editor.insertText(pos, text)`         | Inserts text at clamped character offset         |
| `editor.clear()`                       | Clears active document text                      |
| `editor.zoomIn()` / `editor.zoomOut()` | Zooms editor view in/out                         |
| `print(...)`                           | Prints zero or more values to output log         |
| `lpeg.match(pattern, text)`            | Matches Parsing Expression Grammars via Lua LPeg |
| `utf8.len(str)` / `utf8.upper(str)`    | Unicode-aware UTF-8 operations via `luautf8`     |

---

## 7. Developer & Security Tools Hub (`⌃⌘T`)

- **Hash & Checksums**: `MD5`, `SHA-1`, `SHA-256`, `SHA-384`, `SHA-512`, `CRC32`, file checksum verification (`✓ MATCH`), and two-file byte comparison.
- **MIME & Encoding**: RFC 4648 Base64 (full & line-by-line encode/decode), RFC 3986 URL encode/decode, HTML Entities, Quoted-Printable.
- **Converters**: ASCII <-> HEX, Binary/Octal/Decimal/Hexadecimal base converter, Sentence & Invert case.
- **Encryption**: Password strength gauge + **AES-256-GCM** with **PBKDF2-HMAC-SHA256** (100,000 iterations, random 16-byte salt, `NPMENC01:` format).
- **Developer Tools**: JSON Pretty/Minify, XXE-hardened XML Format/Minify, HTML/CSS/JS Format/Minify, Base64URL-aware **JWT Decoder**, **UUID v4**, Epoch <-> ISO 8601, and standalone encrypted HTML generators.
