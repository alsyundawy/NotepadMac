<!-- markdownlint-disable-file MD013 MD022 MD026 MD032 MD033 MD041 MD060 -->

<p align="center">
  <a href="https://github.com/alsyundawy/NotepadMac">
    <img src="Resources/AppIcon.iconset/icon_256x256.png" width="128" height="128" alt="Ikon Aplikasi Native macOS NotepadMac" />
  </a>
</p>

<h1 align="center">NotepadMac</h1>

<p align="center">
  <b>NotepadMac — Editor teks dan kode sumber native macOS yang cepat dan ringan berbasis SwiftUI, AppKit, Scintilla Cocoa 5.7.0 &amp; Lexilla 5.6.0.</b><br>
  <i>Dibangun sebagai Universal Mach-O binary (<code>arm64</code> Apple Silicon 11.0+ &amp; <code>x86_64</code> Intel 10.15 Catalina+) tanpa dependensi <code>.dylib</code> eksternal serta dilengkapi Lua 5.5.1 terisolasi</i>
</p>

<p align="center">
  <a href="README.md"><b>English</b></a> &nbsp;|&nbsp; <b>Bahasa Indonesia</b>
</p>

<p align="center">
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest"><img src="https://img.shields.io/badge/Rilis-v1.2.0-2ea44f?style=for-the-badge&logo=github&logoColor=white" alt="Rilis Terbaru v1.2.0"></a>
  <a href="https://github.com/alsyundawy/NotepadMac"><img src="https://img.shields.io/badge/Platform-macOS%2010.15%E2%80%9326.x%20(Universal)-000000?style=for-the-badge&logo=apple&logoColor=white" alt="Platform macOS Didukung"></a>
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Standar-Swift%205.9%2B%20%7C%20ISO%20C%2B%2B20-00599C?style=for-the-badge&logo=swift&logoColor=white" alt="Standar Swift dan C++20"></a>
  <a href="https://developer.apple.com/xcode/swiftui/"><img src="https://img.shields.io/badge/Framework-SwiftUI%20%2B%20AppKit-F05138?style=for-the-badge&logo=apple&logoColor=white" alt="SwiftUI dan AppKit"></a>
  <a href="https://www.scintilla.org"><img src="https://img.shields.io/badge/Engine-Scintilla%205.7.0%20%2B%20Lexilla%205.6.0-8957e5?style=for-the-badge" alt="Scintilla 5.7.0 + Lexilla 5.6.0 (94 Bahasa)"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/Lisensi-GPL--3.0-blue?style=for-the-badge" alt="Lisensi GPL-3.0"></a>
  <a href="https://github.com/alsyundawy/NotepadMac/actions"><img src="https://img.shields.io/badge/CI%2FCD-Build%20%7C%20CodeQL%20%7C%20MegaLinter-success?style=for-the-badge&logo=githubactions&logoColor=white" alt="Status CI/CD"></a>
</p>

<p align="center">
  <b>NotepadMac</b> adalah editor teks dan kode sumber native macOS yang cepat dan aman, memadukan engine <b>Scintilla Cocoa 5.7.0</b> serta <b>Lexilla 5.6.0</b> (<b>94 bahasa pemrograman</b>, <b>15 tema pengembang</b>) dengan antarmuka SwiftUI / AppKit dan tab membulat atas bergaya <code>NotepadNext</code> — tanpa beban Electron atau editor berbasis peramban.
</p>

<p align="center">
  Dikompilasi statis dengan deteksi encoding <code>uchardet 0.0.8</code>, regex <code>PCRE2 10.45</code> berbatas ReDoS, pembanding dokumen berdampingan <code>Differ 1.4.6</code>, pratinjau langsung Markdown <code>cmark-gfm</code> terisolasi, kerangka simbol AST <code>tree-sitter 0.27.2</code> (7 gramatika), scripting <b>Lua 5.5.1</b> dengan <code>LPeg 1.1.0</code> + <code>luautf8 0.3.0</code>, pemeriksa ejaan native <code>NSSpellChecker</code>, indikator gutter <code>/usr/bin/git</code> asinkron, utilitas kriptografi AES-256-GCM, serta lokalisasi penuh Bahasa Inggris &amp; Bahasa Indonesia (259 kunci).
</p>

<p align="center">
  <a href="#unduhan--katalog-artefak">
    <img src="https://img.shields.io/badge/Unduh_Artefak-v1.2.0-238636?style=for-the-badge&logo=cloudsmith&logoColor=white" alt="Unduh Artefak">
  </a>
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest">
    <img src="https://img.shields.io/badge/Rilis_%26_Changelog-GitHub-0284c7?style=for-the-badge&logo=github&logoColor=white" alt="Rilis dan Changelog">
  </a>
  <a href="https://www.scintilla.org">
    <img src="https://img.shields.io/badge/Warisan_Engine-Scintilla_%26_Lexilla-orange?style=for-the-badge&logo=cplusplus&logoColor=white" alt="Engine Scintilla">
  </a>
  <a href="WIKI.md">
    <img src="https://img.shields.io/badge/Dokumentasi-Wiki_Proyek-6f42c1?style=for-the-badge&logo=gitbook&logoColor=white" alt="Wiki Proyek">
  </a>
  <a href="https://github.com/alsyundawy/NotepadMac/issues">
    <img src="https://img.shields.io/badge/Laporkan_Masalah-GitHub_Issues-red?style=for-the-badge&logo=github&logoColor=white" alt="Laporkan Masalah">
  </a>
</p>

---

> Pengembang Utama &amp; Pemelihara:<br>
> **[`HARRY DERTIN SUTISNA ALSYUNDAWY (@alsyundawy)`](https://github.com/alsyundawy)** — [`ALSYUNDAWY IT SOLUTION`](https://alsyundawy.com)<br>
>
> 🍏 **[`Rilis Terbaru (v1.2.0)`](https://github.com/alsyundawy/NotepadMac/releases/latest)** &nbsp;|&nbsp;
> 📚 **[`Wiki Proyek (WIKI.md)`](WIKI.md)** &nbsp;|&nbsp;
> 📘 **[`Panduan Pengguna (GUIDE.md)`](GUIDE.md)** &nbsp;|&nbsp;
> 📖 **[`Catatan Rilis Teknis (DOCNOTE.md)`](DOCNOTE.md)** &nbsp;|&nbsp;
> 🛠️ **[`Spesifikasi Teknis (SPEC.md)`](SPEC.md)** &nbsp;|&nbsp;
> 📜 **[`Changelog (CHANGELOG.md)`](CHANGELOG.md)** &nbsp;|&nbsp;
> 🧾 **[`Atribusi Pihak Ketiga (THIRD_PARTY_NOTICES.md)`](THIRD_PARTY_NOTICES.md)** &nbsp;|&nbsp;
> 🐛 **[`Pelacak Isu`](https://github.com/alsyundawy/NotepadMac/issues)** &nbsp;|&nbsp;
> 💖 **[`Dukungan via PayPal`](https://www.paypal.me/alsyundawy)**

---

> [!IMPORTANT]
>
> ### ⚠️ Warisan Arsitektur, Invarian Engine & Pemberitahuan Hukum
>
> **Invarian Engine Penyuntingan**<br>
> NotepadMac terikat secara native pada **Scintilla Cocoa 5.7.0** dan **Lexilla 5.6.0** melalui [ScintillaBridge.mm](Sources/ScintillaCocoa/cocoa/ScintillaBridge.mm) serta tidak akan pernah mengganti buffer editor native dengan Electron, Chromium, ataupun kontrol teks berbasis WebView.
>
> **Arsitektur macOS Native Mandiri**<br>
> NotepadMac terinspirasi dari [SparkNotePad](https://github.com/alsyundawy/SparkNotePad), NotepadNext, Notepad++, Notepad--, dan Notepad2/3/4, lalu dibangun dengan arsitektur murni **SwiftUI + AppKit** (`CatalinaCompat` + `CatalinaAppRunner` untuk macOS 10.15+) beserta modul C11 / C++20 statis tanpa ketergantungan `.dylib` pihak ketiga.
>
> **Pemberitahuan Hukum**<br>
> NotepadMac merupakan perangkat lunak sumber terbuka independen di bawah lisensi **GNU General Public License v3.0 or later (`GPL-3.0-or-later`)**; lihat [LICENSE](LICENSE).

---

## 📜 Warisan Arsitektur, Penguatan Keamanan & Evolusi

### Arsitektur Native SwiftUI + Scintilla (`v1.0.0` -> `v1.2.0`)

NotepadMac menggabungkan ergonomi UI AppKit / SwiftUI dengan engine C/C++ terkompilasi statis memakai Apple Clang (`/usr/bin/clang` / `/usr/bin/clang++` standar `-std=c++20` dan C11), menghasilkan biner Universal dual-arsitektur (`arm64` minOS `11.0` dan `x86_64` minOS `10.15 Catalina`).

### Penguatan Keamanan Proaktif (0 Alert CodeQL Terbuka)

1. **Isolasi Sandbox Lua 5.5.1 ([LuaEngine.swift](Sources/NotepadMac/Lua/LuaEngine.swift))**: Menghapus `os.execute`, `io`, `debug`, `dofile`, `loadfile`, serta meniadakan `LuaFileSystem (lfs)` sambil memuat `lpeg` dan `luautf8` aman dengan batas eksekusi instruksi.
2. **Mitigasi ReDoS PCRE2 ([PCRE2RegexEngine.swift](Sources/NotepadMac/Editor/PCRE2RegexEngine.swift))**: Menetapkan `match_limit = 50,000` dan `depth_limit = 250` pada pencarian dan penggantian regex UTF-8/UCP.
3. **Pratinjau Markdown Terisolasi ([MarkdownPreviewRenderer.swift](Sources/NotepadMac/Tools/MarkdownPreviewRenderer.swift))**: Menerapkan header Content-Security-Policy ketat, meniadakan `CMARK_OPT_UNSAFE`, menonaktifkan JavaScript di `WKWebView`, dan memvalidasi tautan eksternal.
4. **Perlindungan XXE, Path Traversal & Kriptografi**: Mengaktifkan `.nodeLoadExternalEntitiesNever` pada `XMLDocument` (CWE-611), menolak pemisah direktori saat mengganti nama file tab (CWE-22), memvalidasi URL `https` pada dialog pembaruan (`CheckUpdateDialogView`), menyediakan enkripsi **AES-256-GCM + PBKDF2-HMAC-SHA256** (`100.000` iterasi, format `NPMENC01:`), dan menyimpan snapshot pemulihan atomik berchecksum SHA-256 (`0700` dir / `0600` file).
5. **Verifikasi Keamanan CodeQL C/C++ (Alert `#1`–`#3` Selesai)**: Memperbaiki aritmetika integer di `Editor.cxx` & `XPM.cxx` serta membatasi iterasi `TSSymbol` pada [language.h](Sources/CTreeSitter/src/runtime/language.h).

---

## 🧭 Navigasi

- [Warisan Arsitektur, Penguatan Keamanan & Evolusi](#-warisan-arsitektur-penguatan-keamanan--evolusi)
- [Wiki Proyek & Pusat Dokumentasi](#-wiki-proyek--pusat-dokumentasi)
- [Ringkasan & Keunggulan Utama](#ringkasan--keunggulan-utama)
- [Matriks Fitur & Kemampuan Utama](#matriks-fitur--kemampuan-utama)
- [15 Tema Pengembang Bawaan](#15-tema-pengembang-bawaan)
- [Arsitektur Sistem & Topologi Komponen](#arsitektur-sistem--topologi-komponen)
- [Unduhan & Katalog Artefak](#unduhan--katalog-artefak)
- [Menghapus Karantina Gatekeeper macOS](#menghapus-karantina-gatekeeper-macos)
- [Pengaturan Pengembang, Build & Verifikasi CI](#pengaturan-pengembang-build--verifikasi-ci)
- [Changelog](#changelog)
- [Atribusi & Kredit Proyek Hulu](#atribusi--kredit-proyek-hulu)
- [Pertanyaan yang Sering Diajukan (FAQ)](#pertanyaan-yang-sering-diajukan-faq)
- [📬 Pengelola & Kontak](#-pengelola--kontak)
- [💖 Dukungan & Donasi](#-dukungan--donasi)
- [Lisensi](#lisensi)

---

## 📚 Wiki Proyek & Pusat Dokumentasi

Seluruh dokumen rekayasa, panduan, spesifikasi, dan catatan rilis tersedia langsung di repositori serta GitHub Pages (`jekyll-gh-pages.yml`):

| Bagian | Dokumen                                                                    | Cakupan & Fokus                                                           |
| :----: | :------------------------------------------------------------------------- | :------------------------------------------------------------------------ |
| **01** | [Wiki Proyek (`WIKI.md`)](WIKI.md)                                         | Lapisan arsitektur, matriks build, kualitas CI, tautan ringkas            |
| **02** | [Panduan Pengguna & Pengembang (`GUIDE.md`)](GUIDE.md)                     | Tabel pintasan papan ketik, 15 tema, API Lua 5.5.1 + LPeg, Tools Hub      |
| **03** | [Catatan Rilis Teknis (`DOCNOTE.md`)](DOCNOTE.md)                          | Rincian modul statis, penguatan CWE, checksum SHA-256, `compile_commands` |
| **04** | [Spesifikasi Teknis (`SPEC.md`)](SPEC.md)                                  | 94 bahasa Lexilla, geometri tab, batas & invarian antarmuka               |
| **05** | [Changelog (`CHANGELOG.md`)](CHANGELOG.md)                                 | Riwayat versi lengkap `1.0.0`, `1.1.0`, dan `1.2.0`                       |
| **06** | [Atribusi Pihak Ketiga (`THIRD_PARTY_NOTICES.md`)](THIRD_PARTY_NOTICES.md) | Pustaka statis C/C++/Swift dan lisensi kompatibel GPL                     |

---

## Ringkasan & Keunggulan Utama

1. **Performa Native macOS Sejati**: Dibangun langsung di atas Swift, AppKit, dan Scintilla C++20 tanpa beban RAM Chromium atau Electron.
2. **Nol Ketergantungan `.dylib` Eksternal**: Seluruh modul pihak ketiga tertanam statis ke dalam biner aplikasi (`otool -L` hanya memuat framework sistem Apple).
3. **Kompatibilitas macOS Luas (`10.15–26.x`)**: Mendukung macOS Intel `10.15 Catalina+` (`CatalinaCompat` + `CatalinaAppRunner`) serta Apple Silicon (`arm64` `11.0+`) dalam satu paket Universal.
4. **Alat Keamanan & Developer Offline**: Penghitungan hash, konversi MIME/basis bilangan, dekoder JWT, enkripsi AES-256-GCM, komparasi dokumen, kerangka AST, dan skrip Lua berjalan penuh secara lokal tanpa telemetri.

---

## Matriks Fitur & Kemampuan Utama

| Fitur                                      | Deskripsi Kemampuan                                                                                                             |              Pintasan               |
| :----------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------ | :---------------------------------: |
| **Scintilla 5.7.0 & Lexilla 5.6.0**        | Penyuntingan akselerasi perangkat keras, multi-seleksi, folding, smart highlight, pencocokan kurung di **94 bahasa**            |         Pemilih Status Bar          |
| **Tab Strip Bergaya `NotepadNext`**        | `TopRoundedRectangle` (`6 pt` hanya sudut atas), garis aksen atas `2 pt`, tinggi seragam `30 pt`, dan warna tab kustom          |         `⌘N` / `⌘W` / `⇧⌘R`         |
| **Deteksi Encoding Otomatis**              | Pengenalan charset statistik via `uchardet 0.0.8` + BOM cepat (Shift_JIS, EUC-KR, Big5, GB18030, ISO-8859-1, UTF-8)             |       Buka File / Status Bar        |
| **Pencarian & Mark Regex PCRE2 10.45**     | Find, Replace, Count, Mark All, bookmark Margin `1` berbasis PCRE2 UTF-8/UCP dengan batas ReDoS (`50k` match / `250` depth)     |    `⌘F` / `⌥⌘F` / `⇧⌘M` / `⇧⌘F`     |
| **Pembanding Dokumen Berdampingan**        | Diff baris via `Differ 1.4.6` (`DocumentCompareView`) dengan cache `@State`, filter `Hanya Perubahan`, dan tukar sisi           |       `Bandingkan Dokumen...`       |
| **Pratinjau Langsung Markdown Terisolasi** | Panel GFM (`cmark-gfm`) untuk tabel, daftar tugas, coretan, tautan otomatis, sinkron CSS tema, CSP ketat, tanpa JavaScript      |                `⌥⌘M`                |
| **Kerangka Simbol AST Tree-Sitter**        | Ekstraksi AST paralel pada 7 gramatika MIT (**Swift, C/C++, Python, JS/TS, Lua, JSON, Rust**) lengkap dengan pencarian & lompat |                `⌥⌘O`                |
| **Lua 5.5.1 + `LPeg` & `luautf8`**         | Sandbox otomasi Lua (`package.preload`) memanipulasi buffer aktif secara aman tanpa akses shell/sistem berkas                   |                `⌥⌘L`                |
| **Pemeriksa Ejaan (`NSSpellChecker`)**     | Garis bawah ejaan Indikator `9` yang mengabaikan underscore/URL/camelCase, terjemahan byte UTF-8, dan saran klik kanan          |                `⌥⌘;`                |
| **Git Gutter & Badge Cabang Asinkron**     | Eksekusi asinkron `/usr/bin/git` berbatas timeout untuk penanda baris tambah/ubah/hapus (Margin `3`) dan cabang pada status bar |              Otomatis               |
| **Hub Alat Developer & Keamanan**          | MD5/SHA-1/256/384/512/CRC32, pembanding checksum berkas, AES-256-GCM PBKDF2, Base64/URL/MIME, JSON/XML/HTML/CSS/JS, JWT, UUID   | `⌃⌘T` / `H` / `M` / `C` / `E` / `D` |
| **Pemulihan Crash & Penjaga Tutup Tab**    | Konfirmasi simpan saat menutup tab/keluar serta snapshot atomik berkala SHA-256 (`0700`/`0600`) dengan dialog pemulihan         |         Otomatis (`10 dtk`)         |
| **Antarmuka Dwibahasa (`EN` & `ID`)**      | Terjemahan reaktif penuh di **259 kunci sinkron Inggris & Indonesia** (menu, status bar, preferensi, dialog, alat developer)    |          Preferensi (`⌘,`)          |

---

## 15 Tema Pengembang Bawaan

NotepadMac menyediakan **15 tema gelap dan terang bawaan** pada [Theme.swift](Sources/NotepadMac/Themes/Theme.swift):

```text
SparkNotePad Light   SparkNotePad Dark    One Dark Pro        Dracula            Monokai
GitHub Light         Solarized Light      Catppuccin Mocha    Catppuccin Latte   Tokyo Night
Nord Dark            Gruvbox Dark         GitHub Dark         Solarized Dark     Ayu Dark
```

Seluruh warna RGB diterjemahkan ke nilai BGR Scintilla (`scintillaColorRef` / `BBGGRR`) di seluruh margin, kursor, seleksi, panduan indentasi, serta 94 profil bahasa Lexilla pada [ScintillaEditorRepresentable+SyntaxStyling.swift](Sources/NotepadMac/Editor/ScintillaEditorRepresentable+SyntaxStyling.swift).

---

## Arsitektur Sistem & Topologi Komponen

```text
┌────────────────────────────────────────────────────────────────────────────┐
│                           Aplikasi NotepadMac                              │
│                                                                            │
│  ┌────────────────────────────────┐  ┌──────────────────────────────────┐  │
│  │ Antarmuka SwiftUI & Catalina   │  │   ScintillaCocoa (Engine Inti)   │  │
│  │ - TabBar, Toolbar, StatusBar   │  │   - Scintilla 5.7.0 (Cocoa C++20)│  │
│  │ - CatalinaAppRunner (10.15+)   │  │   - Lexilla 5.6.0 (94 Bahasa)    │  │
│  └───────────────┬────────────────┘  └────────────────┬─────────────────┘  │
│                  ▼                                    ▼                    │
│  ┌──────────────────────────────────────────────────────────────────────┐  │
│  │               Layanan Statis C / C++20 / Swift                       │  │
│  │  - CLua 5.5.1 + CLuaExtensions (LPeg 1.1.0, luautf8 0.3.0)          │  │
│  │  - CUchardet (uchardet 0.0.8)    - CPCRE2 (PCRE2 10.45 aman ReDoS)   │  │
│  │  - CMarkdown (cmark-gfm CSP)     - CTreeSitter (0.27.2, 7 gramatika) │  │
│  │  - DocumentDiffService (Differ)  - GitGutterService (/usr/bin/git)   │  │
│  │  - SpellCheckService (AppKit)    - CryptoKit AES-256-GCM / Recovery  │  │
│  └──────────────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────────────┘
```

---

## Unduhan & Katalog Artefak

Paket biner Universal macOS resmi untuk **v1.2.0** tersedia di [GitHub Releases](https://github.com/alsyundawy/NotepadMac/releases/tag/v1.2.0):

| Platform             | Target Arsitektur                   | Format | Berkas Artefak                                                                                                                                 | Ukuran     | Checksum SHA-256                                                   |
| :------------------- | :---------------------------------- | :----: | :--------------------------------------------------------------------------------------------------------------------------------------------- | :--------- | :----------------------------------------------------------------- |
| **macOS Universal**  | `arm64` (11.0+) + `x86_64` (10.15+) | `.dmg` | [NotepadMac-1.2.0-macOS-Universal.dmg](https://github.com/alsyundawy/NotepadMac/releases/download/v1.2.0/NotepadMac-1.2.0-macOS-Universal.dmg) | `11.2 MiB` | `b7ebaf485b10401bdc43599e8b1de626dfa67015d9746a5d14ba461fefbfb30d` |
| **macOS Universal**  | `arm64` (11.0+) + `x86_64` (10.15+) | `.zip` | [NotepadMac-1.2.0-macOS-Universal.zip](https://github.com/alsyundawy/NotepadMac/releases/download/v1.2.0/NotepadMac-1.2.0-macOS-Universal.zip) | `10.1 MiB` | `7ad4ec42737710aa082fb19107b33c3bfaff0832695f0b820788dd9ed47a478f` |
| **macOS App Bundle** | `arm64` + `x86_64`                  | `.app` | `NotepadMac.app`                                                                                                                               | —          | Universal Mach-O Fat Binary (`x86_64 arm64`)                       |

---

## Menghapus Karantina Gatekeeper macOS

Karena paket sumber terbuka menggunakan penandatanganan ad-hoc lokal (`codesign --force --deep --sign -`), saat pertama kali membuka aplikasi klik-kanan `NotepadMac.app` -> **Open**, atau hapus atribut karantina melalui Terminal:

```bash
xattr -cr /Applications/NotepadMac.app
```

---

## Pengaturan Pengembang, Build & Verifikasi CI

### Prasyarat Build

- **macOS** dengan Xcode atau Apple Command Line Tools (`/usr/bin/clang`, `/usr/bin/clang++`, `swift`)
- Generator ikon & linter opsional: Python 3 (`Pillow`), `swiftlint`, `shellcheck`, `shfmt`, `yamllint`, `actionlint`, `trunk`

### Kompilasi dari Sumber & Verifikasi

```bash
# 1. Klon repositori
git clone https://github.com/alsyundawy/NotepadMac.git
cd NotepadMac

# 2. Jalankan uji empiris & verifikasi engine (94 bahasa Lexilla + seluruh bridge)
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=1 ./scripts/test-runner.sh

# 3. Bangun Universal .app (arm64 11.0+ & x86_64 10.15+) serta .zip
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=1 ./scripts/build-app.sh

# 4. Kemas Disk Image .dmg Universal (terverifikasi via hdiutil verify)
./scripts/build-dmg.sh

# 5. Jalankan pemeriksaan kualitas kode & linter
swiftlint lint --strict
trunk check --all --ci
```

---

## Changelog

Riwayat rilis kronologis lengkap terdokumentasi di [CHANGELOG.md](CHANGELOG.md).

### `[v1.2.0]` — Ekspansi Toolchain Statis Tanpa `.dylib` & Audit CodeQL (`2026-12-06`)

- Menambahkan `CUchardet` (`uchardet 0.0.8`), `CPCRE2` (`PCRE2 10.45`), `Differ 1.4.6` Document Compare, `CMarkdown` (`cmark-gfm` CSP preview), `CTreeSitter` (`tree-sitter 0.27.2` + 7 gramatika MIT), `CLuaExtensions` (`LPeg 1.1.0` + `luautf8 0.3.0`), `NSSpellChecker`, dan `/usr/bin/git` CLI gutter + badge cabang.
- Memperbaiki Alert CodeQL `#3` di `language.h`, edge case token underscore pada `SpellCheckService`, caching diff `@State` di `DocumentCompareView`, validasi URL `https` pembaruan, menu Catalina `10.15`, **259** kunci dwibahasa EN/ID, `compile_commands.json` (`346` entri), dan seluruh workflow GitHub CI (`Build Universal`, `CodeQL`, `MegaLinter`, `Deploy Jekyll`) lulus penuh.

### `[v1.1.0]` — Scintilla 5.7.0, Lexilla 5.6.0, 94 Bahasa & Dukungan Catalina 10.15 (`2026-12-05`)

- Memutakhirkan Scintilla Cocoa (`5.7.0`) dan Lexilla (`5.6.0`), memodularisasi **94 bahasa**, menurunkan syarat minimum Intel ke **macOS 10.15 Catalina** via `CatalinaCompat`, merapikan tab membulat atas, dan menutup Alert CodeQL `#1` & `#2`.

### `[v1.0.0]` — Rilis Awal Native Universal macOS (`2025-11`)

- Peluncuran editor native SwiftUI + Scintilla Cocoa lengkap dengan Lua 5.5.1 terisolasi, Find/Replace/Mark, Tools Keamanan AES-256-GCM, pemulihan crash SHA-256, ganti nama/warna tab, dan antarmuka dwibahasa EN/ID.

---

## Atribusi & Kredit Proyek Hulu

- **Harry Dertin Sutisna Alsyundawy (@alsyundawy)** — Lead Developer, Architect & Maintainer, [ALSYUNDAWY IT SOLUTION](https://alsyundawy.com).
- **Scintilla (`5.7.0`) & Lexilla (`5.6.0`)** — Neil Hodgson & Contributors (Lisensi HPND).
- **Lua (`5.5.1`), `LPeg` (`1.1.0`), `luautf8` (`0.3.0`)** — PUC-Rio & Xavier Wang (`starwing/luautf8`) (Lisensi MIT).
- **`uchardet`, `PCRE2`, `Differ`, `cmark-gfm`, `tree-sitter` + 7 Gramatika MIT** — Pengembang hulu terkait ([THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)).
- **SparkNotePad / NotepadNext / Notepad++ / Notepad-- / Notepad2 / Notepad3 / Notepad4** — Inspirasi ergonomi dan fitur editor desktop sumber terbuka.
- **Apple Inc.** — AppKit, SwiftUI, CryptoKit, WebKit, dan macOS Platform SDK.

---

## Pertanyaan yang Sering Diajukan (FAQ)

### Mengapa memilih NotepadMac dibanding editor berbasis Electron?

NotepadMac ditulis murni dengan Swift, AppKit, dan Scintilla C++20 tanpa membundel runtime Chromium atau Node.js, sehingga terbuka cepat dengan ukuran `.dmg` ringkas (`11.2 MiB`) dan nol `.dylib` pihak ketiga.

### Apakah NotepadMac mendukung macOS 10.15 Catalina Intel sekaligus Apple Silicon?

Ya. Potongan biner `x86_64` menargetkan minimum `macOS 10.15` (`CatalinaAppRunner` dan `CatalinaCompat`), sementara `arm64` menargetkan `macOS 11.0+` dalam satu berkas Universal.

### Apakah NotepadMac mendukung Dark Mode dan tema pengembang?

Ya. NotepadMac mengikuti mode terang/gelap sistem macOS serta menyediakan **15 tema pengembang bawaan** yang dapat dipilih langsung dari Status Bar maupun **Preferensi (`⌘,`)**.

---

## 📬 Pengelola & Kontak

- **Pengelola Utama**: **HARRY DERTIN SUTISNA ALSYUNDAWY** — [`ALSYUNDAWY IT SOLUTION`](https://alsyundawy.com)
- **Situs Resmi**: [`https://alsyundawy.com`](https://alsyundawy.com)
- **Profil GitHub**: [`https://github.com/alsyundawy`](https://github.com/alsyundawy)
- **Email**: [`alsyundawy@gmail.com`](mailto:alsyundawy@gmail.com)
- **Telegram / X (Twitter)**: [`@alsyundawy`](https://t.me/alsyundawy) &nbsp;|&nbsp; [`@alsyundawy`](https://x.com/alsyundawy)
- **Repositori**: [`https://github.com/alsyundawy/NotepadMac`](https://github.com/alsyundawy/NotepadMac)

---

## 💖 Dukungan & Donasi

Jika **NotepadMac** membantu produktivitas Anda di macOS, pertimbangkan untuk mendukung pengembangannya:

### 💳 Donasi Internasional: PayPal

[![Donasi via PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://www.paypal.me/alsyundawy)

- **Tautan PayPal**: [`https://www.paypal.me/alsyundawy`](https://www.paypal.me/alsyundawy)

### 🇮🇩 Donasi Domestik (Indonesia): QRIS

Pindai kode batang QRIS menggunakan aplikasi perbankan Indonesia (BCA, Mandiri, BRI, BNI, BSI, CIMB Niaga, Permata) atau dompet digital (GoPay, OVO, DANA, LinkAja, ShopeePay):

![Kode Batang Donasi QRIS - ALSYUNDAWY](https://github.com/user-attachments/assets/a0126f28-6dde-43da-ba14-d7c9a27de0df)

- **Merchant**: **ALSYUNDAWY**
- **NMID**: **`ID1020021153676`**

---

## Lisensi

Program ini adalah perangkat lunak bebas; Anda dapat mendistribusikan ulang dan/atau memodifikasinya di bawah ketentuan **GNU General Public License v3.0 (GPL-3.0-or-later)** sebagaimana dipublikasikan oleh Free Software Foundation. Teks lisensi lengkap tersedia pada [LICENSE](LICENSE).

```text
NotepadMac
Copyright (C) 2025-2026 Harry Dertin Sutisna Alsyundawy (@alsyundawy)
ALSYUNDAWY IT SOLUTION <https://alsyundawy.com>

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU General Public License for more details.
```
