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
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest"><img src="https://img.shields.io/badge/Rilis-v1.4.0-2ea44f?style=for-the-badge&logo=github&logoColor=white" alt="Rilis Terbaru v1.4.0"></a>
  <a href="https://github.com/alsyundawy/NotepadMac"><img src="https://img.shields.io/badge/Platform-macOS%2010.15%E2%80%9326.x%20(Universal)-000000?style=for-the-badge&logo=apple&logoColor=white" alt="Platform macOS Didukung"></a>
  <a href="https://swift.org"><img src="https://img.shields.io/badge/Standar-Swift%205.9%2B%20%7C%20ISO%20C%2B%2B20-00599C?style=for-the-badge&logo=swift&logoColor=white" alt="Standar Swift dan C++20"></a>
  <a href="https://developer.apple.com/xcode/swiftui/"><img src="https://img.shields.io/badge/Framework-SwiftUI%20%2B%20AppKit-F05138?style=for-the-badge&logo=apple&logoColor=white" alt="SwiftUI dan AppKit"></a>
  <a href="https://www.scintilla.org"><img src="https://img.shields.io/badge/Engine-Scintilla%205.7.0%20%2B%20Lexilla%205.6.0-8957e5?style=for-the-badge" alt="Scintilla 5.7.0 + Lexilla 5.6.0 (161 Bahasa / 139 Lexer)"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/Lisensi-GPL--3.0-blue?style=for-the-badge" alt="Lisensi GPL-3.0"></a>
  <a href="https://github.com/alsyundawy/NotepadMac/actions"><img src="https://img.shields.io/badge/CI%2FCD-Build%20%7C%20Keamanan%20%7C%20SBOM%20%7C%20CodeQL-success?style=for-the-badge&logo=githubactions&logoColor=white" alt="Status CI/CD"></a>
</p>

<p align="center">
  <b>NotepadMac</b> adalah editor teks dan kode sumber native macOS yang cepat, ringan, dan diperkuat keamanannya menggunakan SwiftUI, AppKit, serta engine akselerasi perangkat keras <b>Scintilla Cocoa 5.7.0 / Lexilla 5.6.0</b> (<b>161 bahasa pemrograman</b> yang mencakup seluruh <b>139 / 139 lexer terkompilasi Lexilla</b>, <b>15 tema pengembang</b>) dengan tab membulat atas bergaya <code>NotepadNext</code> tanpa beban Electron ataupun peramban.
</p>

<p align="center">
  Dirancang agar berjalan penuh secara offline di macOS, aplikasi ini mencakup pembukaan berkas langsung dari Finder &amp; Seret-Lepas, deteksi encoding statistik <code>uchardet 0.0.8</code>, regex <code>PCRE2 10.45</code> berbatas ReDoS, pembanding dokumen berdampingan <code>Differ 1.4.6</code>, pratinjau langsung Markdown <code>cmark-gfm</code> dengan CSP ketat, kerangka simbol AST <code>tree-sitter 0.27.2</code> (7 gramatika MIT), scripting <b>Lua 5.5.1</b> dengan <code>LPeg 1.1.0</code> + <code>luautf8 0.3.0</code>, pemeriksa ejaan native <code>NSSpellChecker</code>, indikator gutter <code>/usr/bin/git</code> asinkron, utilitas AES-256-GCM, serta lokalisasi dwibahasa Inggris &amp; Indonesia (261 kunci).
</p>

<p align="center">
  <a href="#unduhan--katalog-artefak">
    <img src="https://img.shields.io/badge/Unduh_Artefak-v1.4.0-238636?style=for-the-badge&logo=cloudsmith&logoColor=white" alt="Unduh Artefak">
  </a>
  <a href="https://github.com/alsyundawy/NotepadMac/releases/latest">
    <img src="https://img.shields.io/badge/Rilis_%26_Changelog-GitHub-0284c7?style=for-the-badge&logo=github&logoColor=white" alt="Rilis dan Changelog">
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
> 🍏 **[`Rilis Terbaru (v1.4.0)`](https://github.com/alsyundawy/NotepadMac/releases/latest)** &nbsp;|&nbsp;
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
> NotepadMac berbagi ergonomi desain bersama saudara proyeknya [SparkNotePad](https://github.com/alsyundawy/SparkNotePad) serta terinspirasi NotepadNext, Notepad++, Notepad--, dan Notepad2/3/4, lalu dibangun dengan arsitektur murni **SwiftUI + AppKit** (`CatalinaCompat` + `CatalinaAppRunner` untuk macOS 10.15+) beserta modul C17 / C++20 statis tanpa ketergantungan `.dylib` pihak ketiga.
>
> **Pemberitahuan Hukum**<br>
> NotepadMac merupakan perangkat lunak sumber terbuka independen di bawah lisensi **GNU General Public License v3.0 or later (`GPL-3.0-or-later`)**; lihat [LICENSE](LICENSE).

---

## 📜 Asal-Usul Proyek, Warisan Arsitektur & Evolusi

### Evolusi Native SwiftUI + Scintilla (`v1.0.0` -> `v1.4.0`)

NotepadMac menggabungkan ergonomi UI AppKit / SwiftUI dengan engine C/C++ terkompilasi statis memakai Apple Clang (`/usr/bin/clang` / `/usr/bin/clang++` standar `-std=c++20` dan C17), menghasilkan biner Universal dual-arsitektur (`arm64` minOS `11.0` dan `x86_64` minOS `10.15 Catalina`).

### Penguatan Keamanan Proaktif (0 Alert CodeQL Terbuka)

1. **Isolasi Sandbox Lua 5.5.1 ([LuaEngine.swift](Sources/NotepadMac/Lua/LuaEngine.swift))**: Menghapus `os.execute`, `io`, `debug`, `dofile`, `loadfile`, serta meniadakan `LuaFileSystem (lfs)` sambil memuat `lpeg` dan `luautf8` aman dengan batas eksekusi instruksi (`2 juta` op) dan **batas alokator memori 64 MB** (`lua_new_sandbox_state`).
2. **Mitigasi ReDoS PCRE2 ([PCRE2RegexEngine.swift](Sources/NotepadMac/Editor/PCRE2RegexEngine.swift))**: Menetapkan `match_limit = 50,000` dan `depth_limit = 250` pada pencarian dan penggantian regex UTF-8/UCP.
3. **Pratinjau Markdown Responsif Terisolasi ([MarkdownPreviewRenderer.swift](Sources/NotepadMac/Tools/MarkdownPreviewRenderer.swift))**: Menerapkan header CSP ketat (`default-src 'none'; style-src 'unsafe-inline'; img-src data:;`), meniadakan `CMARK_OPT_UNSAFE`, menonaktifkan JavaScript di `WKWebView`, memvalidasi tautan eksternal, dan menyertakan `<meta name="viewport">` beserta tabel gulir horizontal yang adaptif di layar sempit.
4. **Perlindungan XXE, Path Traversal, Finder Launch & Kriptografi**: Mengaktifkan `.nodeLoadExternalEntitiesNever` pada `XMLDocument` (CWE-611), menolak pemisah direktori saat mengganti nama file tab (CWE-22), menjaga pembukaan URL Finder/CLI dari direktori/berkas raksasa, memvalidasi tautan `https` pada pembaruan, menyediakan enkripsi **AES-256-GCM + PBKDF2-HMAC-SHA256** (`100.000` iterasi, format `NPMENC01:`), dan menyimpan snapshot pemulihan atomik SHA-256 (`0700` dir / `0600` file).
5. **Gerbang Keamanan Rantai Pasok CI/CD**: Integrasi otomatis CodeQL (`actions`, `c-cpp`, `python`, `swift`), Trivy (`HIGH,CRITICAL`), Semgrep, Gitleaks, CycloneDX 1.5 / SPDX 2.3 SBOM (`scripts/generate_sbom.sh`), dan verifikasi tanda tangan Cosign tanpa kunci.

---

## 🧭 Navigasi

- [Asal-Usul Proyek, Warisan Arsitektur & Evolusi](#-asal-usul-proyek-warisan-arsitektur--evolusi)
- [Pusat Dokumentasi & Wiki](#-pusat-dokumentasi--wiki)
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

## 📚 Pusat Dokumentasi & Wiki

Seluruh dokumen rekayasa, panduan, spesifikasi, dan catatan rilis dijaga sinkron pada `VERSION = 1.4.0` (`scripts/check-version-sync.sh`):

| Bagian | Dokumen                                                                    | Cakupan & Fokus                                                               |
| :----: | :------------------------------------------------------------------------- | :---------------------------------------------------------------------------- |
| **01** | [Wiki Proyek (`WIKI.md`)](WIKI.md)                                         | Lapisan arsitektur, matriks build, kualitas CI, tautan ringkas                |
| **02** | [Panduan Pengguna & Pengembang (`GUIDE.md`)](GUIDE.md)                     | Tabel pintasan, 15 tema, alur Finder, API Lua 5.5.1 + LPeg, Tools Hub         |
| **03** | [Catatan Rilis Teknis (`DOCNOTE.md`)](DOCNOTE.md)                          | Modul statis, bridge Lua langsung, 161 bahasa / 139 lexer, audit & CWE        |
| **04** | [Spesifikasi Teknis (`SPEC.md`)](SPEC.md)                                  | Seluruh 161 bahasa Lexilla (`139` lexer unik), geometri tab, batas & invarian |
| **05** | [Changelog (`CHANGELOG.md`)](CHANGELOG.md)                                 | Riwayat versi lengkap `1.0.0`, `1.1.0`, `1.2.0`, `1.3.0`, dan `1.4.0`         |
| **06** | [Atribusi Pihak Ketiga (`THIRD_PARTY_NOTICES.md`)](THIRD_PARTY_NOTICES.md) | Pustaka statis C/C++/Swift dan lisensi kompatibel GPL                         |

---

## Ringkasan & Keunggulan Utama

1. **Performa Native macOS Sejati**: Dibangun langsung di atas Swift, AppKit, dan Scintilla C++20 tanpa beban RAM Chromium, Electron, maupun telemetri.
2. **Nol Ketergantungan `.dylib` Eksternal**: Seluruh modul pihak ketiga tertanam statis ke dalam biner aplikasi (`otool -L` hanya memuat framework sistem Apple).
3. **Integrasi Finder & Kompatibilitas macOS Luas (`10.15–26.x`)**: Mendukung macOS Intel `10.15 Catalina+` (`CatalinaCompat` + `CatalinaAppRunner`) sekaligus Apple Silicon (`arm64` `11.0+`) dengan pembukaan berkas Finder langsung tanpa tab kosong tersisa.
4. **Alat Keamanan & Developer Offline**: Penghitungan hash, konversi MIME/basis bilangan, dekoder JWT, enkripsi AES-256-GCM, komparasi dokumen, kerangka AST, dan skrip Lua berjalan penuh secara lokal.

---

## Matriks Fitur & Kemampuan Utama

| Fitur                                       | Deskripsi Kemampuan                                                                                                                  |              Pintasan               |
| :------------------------------------------ | :----------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------: |
| **Scintilla 5.7.0 & Lexilla 5.6.0**         | Penyuntingan akselerasi perangkat keras, multi-seleksi, folding, smart highlight di **161 bahasa (`139 / 139` lexer Lexilla 5.6.0)** |         Pemilih Status Bar          |
| **Pembukaan Berkas Langsung dari Finder**   | Membuka file dari Finder, Seret-Lepas, dan CLI dengan penggantian tab kosong awal secara bersih tanpa jendela kosong ganda           |      Finder / Dock / `open -a`      |
| **Tab Strip Bergaya `NotepadNext`**         | `TopRoundedRectangle` (`6 pt` hanya sudut atas), garis aksen atas `2 pt`, tinggi seragam `30 pt`, dan warna tab kustom               |         `⌘N` / `⌘W` / `⇧⌘R`         |
| **Deteksi Encoding Otomatis**               | Pengenalan charset statistik via `uchardet 0.0.8` + BOM cepat (Shift_JIS, EUC-KR, Big5, GB18030, ISO-8859-1, UTF-8)                  |       Buka File / Status Bar        |
| **Pencarian & Mark Regex PCRE2 10.45**      | Find, Replace, Count, Mark All, bookmark Margin `1` berbasis PCRE2 UTF-8/UCP dengan batas ReDoS (`50k` match / `250` depth)          |    `⌘F` / `⌥⌘F` / `⇧⌘M` / `⇧⌘F`     |
| **Pembanding Dokumen Berdampingan**         | Diff baris via `Differ 1.4.6` (`DocumentCompareView`) dengan cache `@State`, filter `Hanya Perubahan`, dan tukar sisi                |       `Bandingkan Dokumen...`       |
| **Pratinjau Markdown Responsif Terisolasi** | Panel GFM (`cmark-gfm`) dengan tabel gulir, daftar tugas, viewport seluler, CSS sinkron tema, CSP ketat, tanpa JavaScript            |                `⌥⌘M`                |
| **Kerangka Simbol AST Tree-Sitter**         | Ekstraksi AST paralel pada 7 gramatika MIT (**Swift, C/C++, Python, JS/TS, Lua, JSON, Rust**) lengkap dengan pencarian & lompat      |                `⌥⌘O`                |
| **Lua 5.5.1 + `LPeg` & `luautf8`**          | Sandbox otomasi Lua (`package.preload`) memanipulasi buffer aktif secara aman tanpa akses shell/sistem berkas                        |                `⌥⌘L`                |
| **Pemeriksa Ejaan (`NSSpellChecker`)**      | Garis bawah ejaan Indikator `9` yang mengabaikan underscore/URL/camelCase, terjemahan byte UTF-8, dan saran klik kanan               |                `⌥⌘;`                |
| **Git Gutter & Badge Cabang Asinkron**      | Eksekusi asinkron `/usr/bin/git` berbatas timeout untuk penanda baris tambah/ubah/hapus (Margin `3`) dan cabang pada status bar      |              Otomatis               |
| **Hub Alat Developer & Keamanan**           | MD5/SHA-1/256/384/512/CRC32, pembanding berkas, AES-256-GCM PBKDF2, Base64 (penuh & per baris encode/decode), URL/MIME, JWT, UUID    | `⌃⌘T` / `H` / `M` / `C` / `E` / `D` |
| **Pemulihan Crash & Penjaga Tutup Tab**     | Konfirmasi simpan saat menutup tab/keluar serta snapshot atomik berkala SHA-256 (`0700`/`0600`) dengan dialog pemulihan              |         Otomatis (`10 dtk`)         |
| **Antarmuka Dwibahasa (`EN` & `ID`)**       | Terjemahan reaktif penuh di **261 kunci sinkron Inggris & Indonesia** (menu, status bar, preferensi, dialog, alat developer)         |          Preferensi (`⌘,`)          |

---

## 15 Tema Pengembang Bawaan

NotepadMac menyediakan **15 tema gelap dan terang bawaan** pada [Theme.swift](Sources/NotepadMac/Themes/Theme.swift):

```text
SparkNotePad Light   SparkNotePad Dark    One Dark Pro        Dracula            Monokai
GitHub Light         Solarized Light      Catppuccin Mocha    Catppuccin Latte   Tokyo Night
Nord Dark            Gruvbox Dark         GitHub Dark         Solarized Dark     Ayu Dark
```

Seluruh warna RGB diterjemahkan ke nilai BGR Scintilla (`scintillaColorRef` / `BBGGRR`) di seluruh margin, kursor, seleksi, panduan indentasi, serta 139 profil lexer Lexilla unik pada [ScintillaEditorRepresentable+SyntaxStyling.swift](Sources/NotepadMac/Editor/ScintillaEditorRepresentable+SyntaxStyling.swift) dan [LexerSyntaxStyleMap+Specialized.swift](Sources/NotepadMac/Editor/LexerSyntaxStyleMap+Specialized.swift).

---

## Arsitektur Sistem & Topologi Komponen

```text
┌────────────────────────────────────────────────────────────────────────────┐
│                           Aplikasi NotepadMac                              │
│                                                                            │
│  ┌────────────────────────────────┐  ┌──────────────────────────────────┐  │
│  │ Antarmuka SwiftUI & Catalina   │  │   ScintillaCocoa (Engine Inti)   │  │
│  │ - TabBar, Toolbar, StatusBar   │  │   - Scintilla 5.7.0 (Cocoa C++20)│  │
│  │ - Antrean Buka Finder AppDeleg │  │   - Lexilla 5.6.0 (161 Bahasa /  │  │
│  │ - CatalinaAppRunner (10.15+)   │  │     139 Lexer Unik — 100%)       │  │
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

Paket biner Universal macOS resmi untuk **v1.4.0** tersedia di [GitHub Releases](https://github.com/alsyundawy/NotepadMac/releases/tag/v1.4.0):

| Platform              | Target Arsitektur                   | Format  | Berkas Artefak                                                                                                                                 | Verifikasi                                |
| :-------------------- | :---------------------------------- | :-----: | :--------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------------- |
| **macOS Universal**   | `arm64` (11.0+) + `x86_64` (10.15+) | `.dmg`  | [NotepadMac-1.4.0-macOS-Universal.dmg](https://github.com/alsyundawy/NotepadMac/releases/download/v1.4.0/NotepadMac-1.4.0-macOS-Universal.dmg) | Pemasang Seret-Lepas (`hdiutil verify`)   |
| **macOS Universal**   | `arm64` (11.0+) + `x86_64` (10.15+) | `.zip`  | [NotepadMac-1.4.0-macOS-Universal.zip](https://github.com/alsyundawy/NotepadMac/releases/download/v1.4.0/NotepadMac-1.4.0-macOS-Universal.zip) | Arsip `.app` Universal Portabel           |
| **Checksum Rilis**    | Bundel SHA-256 + Sigstore Cosign    | `.txt`  | [`SHA256SUMS.txt`](https://github.com/alsyundawy/NotepadMac/releases/download/v1.4.0/SHA256SUMS.txt) + `SHA256SUMS.txt.sigstore.json`          | `shasum -a 256 -c` & `cosign verify-blob` |
| **Rantai Pasok SBOM** | Manifes CycloneDX 1.5 & SPDX 2.3    | `.json` | `notepadmac-1.4.0.cdx.json` / `notepadmac-1.4.0.spdx.json`                                                                                     | Seluruh 11 Modul Statis C/C++/Swift       |

---

## Menghapus Karantina Gatekeeper macOS

Karena paket sumber terbuka menggunakan penandatanganan ad-hoc lokal (`codesign --force --deep --sign -`), saat pertama kali membuka aplikasi klik-kanan `NotepadMac.app` -> **Open**, atau hapus atribut karantina melalui Terminal:

```bash
xattr -cr /Applications/NotepadMac.app
```

---

## Pengaturan Pengembang, Build & Verifikasi CI

### Prasyarat Build

- **Host Build macOS / GitHub `macos-latest`**: Xcode atau Apple Command Line Tools (`/usr/bin/clang`, `/usr/bin/clang++`, `swift`), Python 3, `swiftlint`
- **Host Verifikasi Statis / Linux**: `trunk`, `shellcheck`, `shfmt`, `yamllint`, `cppcheck`, `ruff`

### Kompilasi dari Sumber & Verifikasi

```bash
# 1. Klon repositori
git clone https://github.com/alsyundawy/NotepadMac.git
cd NotepadMac

# 2. Verifikasi sinkronisasi versi, pin hulu & paritas dwibahasa EN/ID
bash scripts/check-version-sync.sh
python3 scripts/check_upstream_versions.py --pinned-check
python3 scripts/check_i18n_parity.py

# 3. Jalankan uji empiris & verifikasi engine di macOS (161 profil bahasa / 139 lexer + buka Finder)
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=2 ./scripts/test-runner.sh

# 4. Bangun Universal .app (arm64 11.0+ & x86_64 10.15+) serta .zip di macOS
CC=/usr/bin/clang CXX=/usr/bin/clang++ SWIFT_BUILD_JOBS=2 ./scripts/build-app.sh

# 5. Kemas Disk Image .dmg Universal (terverifikasi via hdiutil verify)
./scripts/build-dmg.sh

# 6. Jalankan seluruh linter repository off-laptop via VM
bash ~/.gemini/config/scripts/vm-exec.sh lint --all
```

---

## Changelog

Riwayat rilis kronologis lengkap terdokumentasi di [CHANGELOG.md](CHANGELOG.md).

### `[v1.4.0]` — Audit 38 Pilar Penuh, Bridge Seleksi Lua Langsung, Alokator Sandbox 64 MB, Perbaikan UTF-8/Search/Recovery & Paritas Menu Catalina (`2027-01-01`)

- Mengganti stub `editorGetSelection()` dan bug append-only `editorReplaceSelection(_:)` dengan bridge seleksi Scintilla langsung (`ScintillaEditorCoordinator`) serta mutasi Lua sinkron di main thread (`editor.setText` / `editor.insertText` / `editor.clear`).
- Menambahkan **batas alokator memori 64 MB** (`lua_new_sandbox_state` / `lua_close_sandbox_state` pada `CLuaBridge.h`) untuk mencegah serangan OOM `string.rep`, serta zeroization buffer kunci PBKDF2 di `CryptoTools.swift`.
- Memperbaiki wrap-around Find Previous (`ScintillaView.mm` `SCI_SEARCHPREV`), batas UTF-8 multi-byte pada navigasi regex PCRE2 (`BADUTFOFFSET`), deteksi interpreter shebang (`wish`/`ssh`), penutupan `NSSpellChecker` di main thread, penghapusan snapshot korup SHA-256 + pemulihan encoding, proteksi simpan dan mutasi Lua pada berkas read-only, validasi ketat URL rilis GitHub + ikon galat pada `CheckUpdateDialogView`, prefix heksadesimal `0X`, galat Base64URL JWT, pelestarian karakter combining pada `quotedPrintableDecode`, penghapusan `\r` pada salin baris ditandai, kontrol placeholder/padding/indent/UUID `ToolsDialogView`, guard eksekusi `LuaConsoleSheet`, paritas menu `CatalinaAppRunner` (termasuk judul Bantuan terlokalisasi), opsi encoding `Shift_JIS`/`Windows-1252`, serta pembaruan timeout CI dan `action-gh-release v3.1.1`.

### `[v1.3.0]` — Perbaikan Buka Berkas Finder, Cakupan Penuh 139/139 Lexer Lexilla (`161` Bahasa), Pembersihan Dead-Code & Pengamanan IDE (`2026-12-24`)

- Memperbaiki bug pembukaan berkas kosong dari Finder / Seret-Lepas / CLI melalui `AppDelegate` (`open:urls`, `openFile:`, `openFiles:`), antrean cold-launch, `.onOpenURL` + `.handlesExternalEvents`, penggantian tab kosong awal bersih, dan perluasan `Info.plist`.
- Memperluas cakupan Lexilla 5.6.0 menjadi **seluruh `139 / 139` lexer native terkompilasi** (**`161` profil bahasa**) lengkap dengan pemetaan `SciLexer.h` (`LexerSyntaxStyleMap+Specialized.swift`) dan properti Lexilla 5.6.0 pada Rust, Python, Perl, Raku, F#, Julia, Haskell, Bash, SQL, R, GDScript, serta ESCSEQ.
- Menghapus dead code (`DocumentManager`, `CLuaBridge.h`, `@State` tak terpakai), menghubungkan `MimeTools.base64DecodeByLine`, membuat string versi dialog pembaruan dinamis, menghapus generator ikon sintetis di `scripts/generate_app_icon.py` agar build CI/rilis selalu mempertahankan `Resources/AppIcon.icns` asli, mengamankan `.vscode/settings.json` (`sourcekit-lsp.disable`, `swift.disableSwiftPackageManagerIntegration`), menambahkan `.clangd`/`.clang-tidy`/`.clang-format`, serta mengintegrasikan workflow CI, CodeQL, SBOM, dan Cosign.

### `[v1.2.0]` — Tumpukan Engine Statis Tanpa `.dylib`: `uchardet`, `PCRE2`, `Differ`, `cmark-gfm`, `tree-sitter`, `LPeg`/`luautf8`, Ejaan & Git Gutter (`2026-12-06`)

- Menambahkan modul statis `uchardet 0.0.8`, `PCRE2 10.45`, `Differ 1.4.6`, pratinjau Markdown `cmark-gfm`, kerangka AST `tree-sitter 0.27.2`, `LPeg 1.1.0` + `luautf8 0.3.0`, pemeriksa ejaan `NSSpellChecker`, dan indikator gutter `/usr/bin/git`.

### `[v1.1.0]` — Scintilla 5.7.0, Lexilla 5.6.0, Dukungan Catalina 10.15 & Audit 38 Pilar (`2026-12-05`)

- Memutakhirkan Scintilla Cocoa (`5.7.0`) dan Lexilla (`5.6.0`), menurunkan syarat minimum Intel ke **macOS 10.15 Catalina** via `CatalinaCompat`, merapikan tab membulat atas, dan menutup Alert CodeQL `#1` & `#2`.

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

NotepadMac ditulis murni dengan Swift, AppKit, dan Scintilla C++20 tanpa membundel runtime Chromium atau Node.js, sehingga terbuka cepat dengan ukuran `.dmg` ringkas dan nol `.dylib` pihak ketiga.

### Apakah NotepadMac mendukung macOS 10.15 Catalina Intel sekaligus Apple Silicon?

Ya. Potongan biner `x86_64` menargetkan minimum `macOS 10.15` (`CatalinaAppRunner` dan `CatalinaCompat`), sementara `arm64` menargetkan `macOS 11.0+` dalam satu berkas Universal.

### Mengapa sebelumnya membuka berkas dari Finder menghasilkan dokumen kosong, dan bagaimana solusinya?

Sebelumnya `WindowGroup` maupun `AppDelegate` belum menangani event URL eksternal AppKit/SwiftUI (`application(_:open:)`, `.onOpenURL`, `.handlesExternalEvents`), sehingga tab kosong awal `"New 1"` tetap aktif. Kini `NotepadMac` mengantrekan pembukaan Finder baik saat cold launch maupun saat aplikasi berjalan, memvalidasi akses security-scoped, serta mengganti tab `"New 1"` yang masih kosong secara otomatis.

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
