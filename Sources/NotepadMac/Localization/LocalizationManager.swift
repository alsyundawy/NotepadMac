/*
 *
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * https://github.com/alsyundawy/NotepadMac
 * ALSYUNDAWY IT SOLUTION <https://alsyundawy.com>
 *
 * NotepadMac is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * NotepadMac is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with NotepadMac.  If not, see <https://www.gnu.org/licenses/>.
 */

import Foundation
import SwiftUI

public enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case indonesian = "id"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .english:
            return "English"
        case .indonesian:
            return "Bahasa Indonesia"
        }
    }

    public var flag: String {
        switch self {
        case .english:
            return "🇺🇸"
        case .indonesian:
            return "🇮🇩"
        }
    }
}

public final class LocalizationManager: ObservableObject {
    public static let shared = LocalizationManager()

    private let userDefaultsKey = "notepad_app_language"

    @Published public var currentLanguage: AppLanguage {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: userDefaultsKey)
        }
    }

    private init() {
        if let saved = UserDefaults.standard.string(forKey: userDefaultsKey),
           let lang = AppLanguage(rawValue: saved) {
            self.currentLanguage = lang
        } else {
            // Default to Indonesian if system language starts with "id", else English
            let preferred = Locale.preferredLanguages.first ?? "en"
            self.currentLanguage = preferred.hasPrefix("id") ? .indonesian : .english
        }
    }

    public func localized(_ key: String) -> String {
        if let translation = translations[currentLanguage]?[key] {
            return translation
        }
        if let fallback = translations[.english]?[key] {
            return fallback
        }
        return key
    }

    // Comprehensive Dictionary for UI, Menus, Dialogs, Toolbar, Tabs, Preferences, and Tools
    private let translations: [AppLanguage: [String: String]] = [
        .english: [
            // App & General
            "ready": "Ready",
            "modified": "Modified",
            "unsaved_changes": "Unsaved changes",
            "done": "Done",
            "cancel": "Cancel",
            "ok": "OK",
            "apply": "Apply",
            "copy": "Copy",
            "copied": "Copied to clipboard!",
            "close": "Close",
            "preferences": "Preferences",
            "about": "About NotepadMac",
            "check_updates": "Check for Updates...",
            "keyboard_shortcuts": "Keyboard Shortcuts",
            "quit": "Quit NotepadMac",
            "file_menu": "File",
            "edit_menu": "Edit",
            "format": "Format",
            "language_menu": "Language",
            "theme_menu": "Theme",
            "notepad_help": "NotepadMac Help",

            // Tabs & Files
            "new_tab": "New Tab",
            "new_document": "New Document",
            "open_file": "Open File...",
            "save": "Save",
            "save_as": "Save As...",
            "save_all": "Save All",
            "save_changes_title": "Do you want to save the changes made to the document “%@”?",
            "save_changes_message": "Your changes will be lost if you don't save them.",
            "dont_save": "Don't Save",
            "close_tab": "Close Tab",
            "close_other_tabs": "Close Other Tabs",
            "close_tabs_to_right": "Close Tabs to the Right",
            "close_all_tabs": "Close All Tabs",
            "copy_full_path": "Copy Full Path",
            "reveal_in_finder": "Reveal in Finder",
            "page_setup": "Page Setup...",
            "print": "Print...",

            // Edit & History
            "undo": "Undo",
            "redo": "Redo",
            "cut": "Cut",
            "copy_action": "Copy",
            "paste": "Paste",
            "select_all": "Select All",
            "duplicate_line": "Duplicate Line",
            "delete_line": "Delete Line",
            "date_time": "Time/Date",
            "convert_case": "Convert Case",
            "uppercase": "UPPERCASE",
            "lowercase": "lowercase",
            "capitalize": "Capitalize",
            "invert_case": "Invert Case",
            "sentence_case": "Sentence case",

            // Search & Find
            "find": "Find",
            "find_dots": "Find...",
            "replace": "Replace",
            "replace_dots": "Replace...",
            "mark": "Mark",
            "find_bar": "Toggle Find Bar",
            "find_next": "Find Next",
            "find_prev": "Find Previous",
            "replace_next": "Replace Next",
            "replace_all": "Replace All",
            "find_replace_hub": "Find & Replace Hub",
            "find_what": "Find what:",
            "replace_with": "Replace with:",
            "mark_what": "Mark what:",
            "mark_all": "Mark All",
            "clear_all_marks": "Clear All Marks",
            "copy_marked_text": "Copy Marked Text",
            "bookmark_line": "Bookmark Line",
            "purge_for_each_search": "Purge for each search",
            "search_options": "Search Options",
            "direction": "Direction",
            "down": "Down",
            "up": "Up",
            "ready_to_search": "Ready to search",
            "count_matches": "Count Matches",
            "match_case": "Match Case",
            "whole_word": "Whole Word",
            "regex": "Regular Expression",
            "wrap_around": "Wrap Around",
            "search_field_placeholder": "Text to find...",
            "replace_field_placeholder": "Replace with...",
            "no_matches_found": "No matches found",
            "use_selection_for_find": "Use Selection for Find",
            "go_to_line": "Go to Line...",
            "line_number": "Line number:",

            // View & Formatting
            "view": "View",
            "line_numbers": "Toggle Line Numbers",
            "code_folding": "Toggle Code Folding",
            "white_space": "Toggle White Space & EOL",
            "indent_guides": "Toggle Indentation Guides",
            "word_wrap": "Word Wrap",
            "toggle_word_wrap": "Toggle Word Wrap",
            "word_wrap_short": "Wrap",
            "no_wrap_short": "No Wrap",
            "zoom": "Zoom",
            "zoom_in": "Zoom In",
            "zoom_out": "Zoom Out",
            "reset_zoom": "Reset Zoom (100%)",
            "font_size_menu": "Font Size",
            "bigger": "Bigger",
            "smaller": "Smaller",
            "default_size": "Default Size",
            "line_endings": "Line Endings",
            "file_encoding": "File Encoding",
            "insert_date_time": "Insert Date / Time",
            "no_document_open": "No Document Open",
            "create_new_document": "Create New Document",
            "mark_attributes": "MARK ATTRIBUTES",
            "mark_help_text": "Highlights matching occurrences and optionally bookmarks lines in the margin.",

            // Tools Menu & Hub
            "tools": "Tools",
            "tools_hub": "Tools Hub (Hash, MIME, Crypto, DevTools)...",
            "hash_tools": "Hash & Checksums",
            "mime_tools": "MIME & Encoding",
            "converter": "Converter",
            "encryption": "Encryption & Decryption",
            "developer_tools": "Developer Tools",
            "lua_console": "Lua Scripting Console",

            // Specific Tools Actions
            "generate_hash": "Generate Hash Digest",
            "file_checksum": "File Checksum",
            "text_hash": "Text Hash",
            "choose_file": "Choose File...",
            "compare_file": "Compare with File...",
            "html_minify": "Minify HTML",
            "html_format": "Format HTML",
            "css_minify": "Minify CSS",
            "css_format": "Format CSS",
            "js_minify": "Minify JS",
            "js_format": "Format JS",
            "html_encrypt": "Encrypt HTML",
            "html_decrypt": "Decrypt HTML",
            "hash_algorithm": "Algorithm",
            "base64_encode": "Base64 Encode",
            "base64_encode_by_line": "Base64 Encode (By Line)",
            "base64_decode": "Base64 Decode",
            "base64_decode_by_line": "Base64 Decode (By Line)",
            "url_encode": "URL Encode (RFC 3986)",
            "url_decode": "URL Decode",
            "html_entity_encode": "HTML Entity Encode",
            "html_entity_decode": "HTML Entity Decode",
            "quoted_printable_encode": "Quoted-Printable Encode",
            "quoted_printable_decode": "Quoted-Printable Decode",
            "ascii_to_hex": "ASCII to HEX",
            "hex_to_ascii": "HEX to ASCII",
            "encrypt_aes": "AES-256 Encrypt",
            "decrypt_aes": "AES-256 Decrypt",
            "passphrase": "Secret Passphrase",
            "format_json": "Format / Prettify JSON",
            "minify_json": "Minify JSON",
            "format_xml": "Format XML",
            "minify_xml": "Minify XML",
            "jwt_decoder": "Decode JWT Token",
            "generate_uuid": "Generate UUID v4",
            "apply_to_active_doc": "Apply to Active Document",
            "from_active_document": "From Active Document",
            "input_label": "Input:",
            "computed_digest": "Computed Digest",
            "verify_hash": "Verify Hash:",
            "convert_btn": "Convert",
            "converted_output": "Converted Output:",
            "crypto_output": "Cryptographic Output:",
            "processed_output": "Processed Output:",
            "now_epoch": "Now Epoch",
            "strength_label": "Strength:",
            "lua_console_header": "Lua Scripting Console (Lua 5.5.1)",
            "sample_scripts": "Sample Scripts ▾",
            "script_editor": "Script Editor",
            "execution_log": "Execution Log / Output",
            "run_script": "Run Script",
            "reset_engine": "Reset Engine",
            "clear_output": "Clear Output",

            // Preferences
            "general": "General",
            "themes": "Themes",
            "tab_lua_scripting": "Lua Scripting",
            "app_language": "Application Language",
            "language_restart_note": "Language changes apply immediately throughout the application.",
            "editor_font": "Editor Monospaced Font",
            "font_size": "Font Size",
            "indentation_spacing": "Indentation & Spacing",
            "tab_size": "Tab Indent Size",
            "spaces_unit": "spaces",
            "insert_spaces": "Indent with spaces instead of tabs",
            "appearance_options": "Editor Appearance & Margins",
            "select_editor_theme": "Select Editor Theme",
            "autocompletion": "Code Auto-Completion",
            "autocompletion_desc": "Show suggestions while typing keywords",
            "about_tab": "About",
            "credits_sources_tab": "Credits & Sources",
            "license_tab": "GPLv3 License",

            // Status Bar
            "lines": "lines",
            "line_short": "Ln",
            "col_short": "Col",
            "selected_short": "sel",

            // Update Dialog
            "update_check_title": "Check for Updates",
            "current_version": "Current Version",
            "checking_for_updates": "Checking for updates from GitHub...",
            "up_to_date": "You are using the latest version of NotepadMac!",
            "new_release_available": "New release %@ is available on GitHub!",
            "update_check_failed": "Unable to reach GitHub right now. You are running v1.2.0.",
            "check_again": "Check Again",
            "visit_releases": "Visit GitHub Releases",

            // Crash Recovery
            "crash_recovery_title": "Document Recovery",
            "crash_recovery_subtitle": "Unsaved document snapshots found from a previous session.",
            "crash_recovery_info": (
                "NotepadMac detected unsaved documents before the previous exit. " +
                "You can restore or discard them below."
            ),
            "recover_all": "Recover All",
            "recover_selected": "Recover Selected",
            "discard_all": "Discard All",
            "discard_selected": "Discard Selected",
            "recovered_badge": "Auto-Snapshot",
            "untitled_document": "Untitled Document",
            "content_preview": "Content Preview",
            "sha256_verified": "SHA-256 Verified",

            // Tab Management & Coloring
            "rename_tab": "Rename Tab",
            "rename_tab_title": "Rename Tab",
            "document_name": "Document Name",
            "tab_color": "Tab Color",
            "custom_color": "Custom Color",
            "no_color": "No Color",
            "move_tab_left": "Move Tab Left",
            "move_tab_right": "Move Tab Right",
            "open_tabs": "Open Tabs",
            "file_rename_warning": "Renaming this tab will also rename the file on your disk.",
            "title_empty_error": "Document name cannot be empty.",
            "invalid_filename_error": "Document name cannot contain path separators.",
            "file_exists_error": "A file with this name already exists in this folder.",
            "rename_failed_error": "Failed to rename file: %@",

            // Document Compare (v1.2.0)
            "compare_documents": "Compare Documents",
            "compare_with_active_tab": "Compare With Active Tab",
            "left_document": "Left",
            "right_document": "Right",
            "swap_sides": "Swap Documents",
            "only_changes": "Only Changes",
            "added_label": "added",
            "removed_label": "removed",
            "modified_label": "modified",
            "no_differences_found": "No differences between selected documents",
            "markdown_preview": "Markdown Preview",
            "symbol_outline": "Symbol Outline",
            "filter_symbols": "Filter symbols...",
            "no_symbols_found": "No symbols found in this document",
            "unsupported_outline_language": "Symbol outline is available for Swift, C/C++, Python, JavaScript, Lua, JSON, and Rust",
            "check_spelling_while_typing": "Check Spelling While Typing",
            "ignore_spelling": "Ignore Spelling",
            "learn_spelling": "Learn Spelling",

            // Preferences & Lua API Documentation
            "gplv3_macos_subtitle": "GPLv3 Open Source • Designed for macOS",
            "lua_api_header": "Lua Automation API (Lua 5.5.1 • LPeg • luautf8)",
            "lua_api_subtitle": "Write scripts in Lua Console (⌥⌘L) using 'editor', 'lpeg', and 'utf8':",
            "lua_doc_get_text": "Returns the full text content of active document.",
            "lua_doc_set_text": "Replaces document text with the given string.",
            "lua_doc_get_selection": "Returns currently selected text.",
            "lua_doc_replace_selection": "Replaces current selection with the given string.",
            "lua_doc_get_line_count": "Returns total line count.",
            "lua_doc_get_current_line": "Returns 1-indexed line where cursor is located.",
            "lua_doc_insert_text": "Inserts text at specified character offset.",
            "lua_doc_clear": "Clears the document buffer.",
            "lua_doc_zoom": "Adjusts font zoom level.",
            "lua_doc_print": "Prints output to the Lua Console log.",
            "lua_doc_lpeg": "Matches Parsing Expression Grammars via Lua LPeg.",
            "lua_doc_utf8": "Performs Unicode-aware UTF-8 operations via luautf8."
        ],
        .indonesian: [
            // App & General
            "ready": "Siap",
            "modified": "Diubah",
            "unsaved_changes": "Perubahan belum disimpan",
            "done": "Selesai",
            "cancel": "Batal",
            "ok": "OK",
            "apply": "Terapkan",
            "copy": "Salin",
            "copied": "Berhasil disalin ke papan klip!",
            "close": "Tutup",
            "preferences": "Preferensi",
            "about": "Tentang NotepadMac",
            "check_updates": "Periksa Pembaruan...",
            "keyboard_shortcuts": "Pintasan Keyboard",
            "quit": "Keluar dari NotepadMac",
            "file_menu": "Berkas",
            "edit_menu": "Sunting",
            "format": "Format",
            "language_menu": "Bahasa",
            "theme_menu": "Tema",
            "notepad_help": "Bantuan NotepadMac",

            // Tabs & Files
            "new_tab": "Tab Baru",
            "new_document": "Dokumen Baru",
            "open_file": "Buka Berkas...",
            "save": "Simpan",
            "save_as": "Simpan Sebagai...",
            "save_all": "Simpan Semua",
            "save_changes_title": "Apakah Anda ingin menyimpan perubahan pada dokumen “%@”?",
            "save_changes_message": "Perubahan Anda akan hilang jika Anda tidak menyimpannya.",
            "dont_save": "Jangan Simpan",
            "close_tab": "Tutup Tab",
            "close_other_tabs": "Tutup Tab Lainnya",
            "close_tabs_to_right": "Tutup Tab di Sebelah Kanan",
            "close_all_tabs": "Tutup Semua Tab",
            "copy_full_path": "Salin Jalur Lengkap",
            "reveal_in_finder": "Tampilkan di Finder",
            "page_setup": "Tata Letak Halaman...",
            "print": "Cetak...",

            // Edit & History
            "undo": "Urungkan",
            "redo": "Ulangi",
            "cut": "Potong",
            "copy_action": "Salin",
            "paste": "Tempel",
            "select_all": "Pilih Semua",
            "duplicate_line": "Duplikasi Baris",
            "delete_line": "Hapus Baris",
            "date_time": "Waktu/Tanggal",
            "convert_case": "Ubah Huruf Besar/Kecil",
            "uppercase": "HURUF BESAR",
            "lowercase": "huruf kecil",
            "capitalize": "Huruf Awal Kapital",
            "invert_case": "Balik Huruf Besar/Kecil",
            "sentence_case": "Huruf kalimat",

            // Search & Find
            "find": "Cari",
            "find_dots": "Cari...",
            "replace": "Ganti",
            "replace_dots": "Ganti...",
            "mark": "Tandai",
            "find_bar": "Bilah Pencarian",
            "find_next": "Cari Berikutnya",
            "find_prev": "Cari Sebelumnya",
            "replace_next": "Ganti Berikutnya",
            "replace_all": "Ganti Semua",
            "find_replace_hub": "Pusat Cari, Ganti & Tandai",
            "find_what": "Temukan:",
            "replace_with": "Ganti dengan:",
            "mark_what": "Teks ditandai:",
            "mark_all": "Tandai Semua",
            "clear_all_marks": "Hapus Semua Tanda",
            "copy_marked_text": "Salin Teks Ditandai",
            "bookmark_line": "Tandai Baris (Bookmark)",
            "purge_for_each_search": "Bersihkan tiap pencarian",
            "search_options": "Opsi Pencarian",
            "direction": "Arah",
            "down": "Ke Bawah",
            "up": "Ke Atas",
            "ready_to_search": "Siap mencari",
            "count_matches": "Hitung Kecocokan",
            "match_case": "Cocokkan Huruf Besar/Kecil",
            "whole_word": "Hanya Kata Utuh",
            "regex": "Ekspresi Reguler (Regex)",
            "wrap_around": "Ulang dari Awal",
            "search_field_placeholder": "Teks yang dicari...",
            "replace_field_placeholder": "Ganti dengan...",
            "no_matches_found": "Tidak ada kecocokan ditemukan",
            "use_selection_for_find": "Gunakan Pilihan untuk Pencarian",
            "go_to_line": "Lompat ke Baris...",
            "line_number": "Nomor baris:",

            // View & Formatting
            "view": "Tampilan",
            "line_numbers": "Nomor Baris",
            "code_folding": "Lipatan Kode",
            "white_space": "Spasi & Akhir Baris (EOL)",
            "indent_guides": "Panduan Indentasi",
            "word_wrap": "Lipat Teks (Word Wrap)",
            "toggle_word_wrap": "Aktifkan/Matikan Lipat Teks",
            "word_wrap_short": "Lipat",
            "no_wrap_short": "Tanpa Lipat",
            "zoom": "Pembesaran",
            "zoom_in": "Perbesar",
            "zoom_out": "Perkecil",
            "reset_zoom": "Atur Ulang Zoom (100%)",
            "font_size_menu": "Ukuran Font",
            "bigger": "Lebih Besar",
            "smaller": "Lebih Kecil",
            "default_size": "Ukuran Bawaan",
            "line_endings": "Akhir Baris (EOL)",
            "file_encoding": "Pengkodean Berkas",
            "insert_date_time": "Sisipkan Tanggal / Waktu",
            "no_document_open": "Tidak Ada Dokumen Terbuka",
            "create_new_document": "Buat Dokumen Baru",
            "mark_attributes": "ATRIBUT PENANDAAN",
            "mark_help_text": "Menyorot hasil yang cocok dan menandai baris di margin secara opsional.",

            // Tools Menu & Hub
            "tools": "Alat",
            "tools_hub": "Pusat Alat (Hash, MIME, Kripto, DevTools)...",
            "hash_tools": "Hash & Checksum",
            "mime_tools": "Alat MIME & Enkode",
            "converter": "Pengonversi",
            "encryption": "Enkripsi & Dekripsi",
            "developer_tools": "Alat Pengembang",
            "lua_console": "Konsol Skrip Lua",

            // Specific Tools Actions
            "generate_hash": "Buat Ringkasan Hash",
            "file_checksum": "Checksum Berkas",
            "text_hash": "Hash Teks",
            "choose_file": "Pilih Berkas...",
            "compare_file": "Bandingkan Berkas...",
            "html_minify": "Minifikasi HTML",
            "html_format": "Format HTML",
            "css_minify": "Minifikasi CSS",
            "css_format": "Format CSS",
            "js_minify": "Minifikasi JS",
            "js_format": "Format JS",
            "html_encrypt": "Enkripsi HTML",
            "html_decrypt": "Dekripsi HTML",
            "hash_algorithm": "Algoritma",
            "base64_encode": "Enkode Base64",
            "base64_encode_by_line": "Enkode Base64 (Per Baris)",
            "base64_decode": "Dekode Base64",
            "base64_decode_by_line": "Dekode Base64 (Per Baris)",
            "url_encode": "Enkode URL (RFC 3986)",
            "url_decode": "Dekode URL",
            "html_entity_encode": "Enkode Entitas HTML",
            "html_entity_decode": "Dekode Entitas HTML",
            "quoted_printable_encode": "Enkode Quoted-Printable",
            "quoted_printable_decode": "Dekode Quoted-Printable",
            "ascii_to_hex": "ASCII ke HEX",
            "hex_to_ascii": "HEX ke ASCII",
            "encrypt_aes": "Enkripsi AES-256",
            "decrypt_aes": "Dekripsi AES-256",
            "passphrase": "Kata Sandi Rahasia",
            "format_json": "Format / Percantik JSON",
            "minify_json": "Minimalkan JSON",
            "format_xml": "Format XML",
            "minify_xml": "Minimalkan XML",
            "jwt_decoder": "Dekode Token JWT",
            "generate_uuid": "Buat UUID v4",
            "apply_to_active_doc": "Terapkan ke Dokumen Aktif",
            "from_active_document": "Dari Dokumen Aktif",
            "input_label": "Masukan:",
            "computed_digest": "Hasil Digest",
            "verify_hash": "Verifikasi Hash:",
            "convert_btn": "Konversi",
            "converted_output": "Hasil Konversi:",
            "crypto_output": "Hasil Kriptografi:",
            "processed_output": "Hasil Pemrosesan:",
            "now_epoch": "Epoch Sekarang",
            "strength_label": "Kekuatan:",
            "lua_console_header": "Konsol Skrip Lua (Lua 5.5.1)",
            "sample_scripts": "Contoh Skrip ▾",
            "script_editor": "Editor Skrip",
            "execution_log": "Log Eksekusi / Keluaran",
            "run_script": "Jalankan Skrip",
            "reset_engine": "Muat Ulang Mesin",
            "clear_output": "Bersihkan Log",

            // Preferences
            "general": "Umum",
            "themes": "Tema",
            "tab_lua_scripting": "Skrip Lua",
            "app_language": "Bahasa Aplikasi",
            "language_restart_note": "Perubahan bahasa langsung berlaku di seluruh aplikasi secara otomatis.",
            "editor_font": "Font Monospace Editor",
            "font_size": "Ukuran Font",
            "indentation_spacing": "Indentasi & Spasi",
            "tab_size": "Ukuran Indentasi Tab",
            "spaces_unit": "spasi",
            "insert_spaces": "Gunakan spasi daripada karakter tab",
            "appearance_options": "Tampilan & Margin Editor",
            "select_editor_theme": "Pilih Tema Editor",
            "autocompletion": "Penyelesaian Kode Otomatis",
            "autocompletion_desc": "Tampilkan saran kata saat mengetik kata kunci",
            "about_tab": "Tentang",
            "credits_sources_tab": "Kredit & Sumber",
            "license_tab": "Lisensi GPLv3",

            // Status Bar
            "lines": "baris",
            "line_short": "Brs",
            "col_short": "Kol",
            "selected_short": "terpilih",

            // Update Dialog
            "update_check_title": "Periksa Pembaruan",
            "current_version": "Versi Saat Ini",
            "checking_for_updates": "Memeriksa pembaruan dari GitHub...",
            "up_to_date": "Anda menggunakan versi NotepadMac paling baru!",
            "new_release_available": "Rilis baru %@ tersedia di GitHub!",
            "update_check_failed": "Tidak dapat menghubungi GitHub saat ini. Anda menjalankan v1.2.0.",
            "check_again": "Periksa Lagi",
            "visit_releases": "Kunjungi Rilis GitHub",

            // Crash Recovery
            "crash_recovery_title": "Pemulihan Dokumen",
            "crash_recovery_subtitle": "Draf dokumen belum disimpan ditemukan dari sesi sebelumnya.",
            "crash_recovery_info": (
                "NotepadMac mendeteksi dokumen yang belum tersimpan sebelum keluar. " +
                "Anda dapat memulihkan atau membuangnya di bawah ini."
            ),
            "recover_all": "Pulihkan Semua",
            "recover_selected": "Pulihkan Terpilih",
            "discard_all": "Buang Semua",
            "discard_selected": "Buang Terpilih",
            "recovered_badge": "Draf Otomatis",
            "untitled_document": "Dokumen Tanpa Judul",
            "content_preview": "Pratinjau Konten",
            "sha256_verified": "Terverifikasi SHA-256",

            // Tab Management & Coloring
            "rename_tab": "Ganti Nama Tab",
            "rename_tab_title": "Ganti Nama Tab",
            "document_name": "Nama Dokumen",
            "tab_color": "Warna Tab",
            "custom_color": "Warna Kustom",
            "no_color": "Tanpa Warna",
            "move_tab_left": "Geser Tab ke Kiri",
            "move_tab_right": "Geser Tab ke Kanan",
            "open_tabs": "Tab Terbuka",
            "file_rename_warning": "Mengganti nama tab ini juga akan mengubah nama berkas di penyimpanan disk Anda.",
            "title_empty_error": "Nama dokumen tidak boleh kosong.",
            "invalid_filename_error": "Nama berkas tidak boleh mengandung pemisah jalur.",
            "file_exists_error": "Berkas dengan nama tersebut sudah ada di folder ini.",
            "rename_failed_error": "Gagal mengganti nama berkas: %@",

            // Document Compare (v1.2.0)
            "compare_documents": "Bandingkan Dokumen",
            "compare_with_active_tab": "Bandingkan dengan Tab Aktif",
            "left_document": "Kiri",
            "right_document": "Kanan",
            "swap_sides": "Tukar Sisi Dokumen",
            "only_changes": "Hanya Perubahan",
            "added_label": "ditambah",
            "removed_label": "dihapus",
            "modified_label": "diubah",
            "no_differences_found": "Tidak ada perbedaan antar dokumen yang dipilih",
            "markdown_preview": "Pratinjau Markdown",
            "symbol_outline": "Kerangka Simbol",
            "filter_symbols": "Saring simbol...",
            "no_symbols_found": "Tidak ada simbol ditemukan di dokumen ini",
            "unsupported_outline_language": "Kerangka simbol tersedia untuk Swift, C/C++, Python, JavaScript, Lua, JSON, dan Rust",
            "check_spelling_while_typing": "Periksa Ejaan Saat Mengetik",
            "ignore_spelling": "Abaikan Ejaan",
            "learn_spelling": "Pelajari Ejaan",

            // Preferences & Lua API Documentation
            "gplv3_macos_subtitle": "Sumber Terbuka GPLv3 • Dirancang untuk macOS",
            "lua_api_header": "API Otomasi Lua (Lua 5.5.1 • LPeg • luautf8)",
            "lua_api_subtitle": "Tulis skrip di Konsol Lua (⌥⌘L) memakai 'editor', 'lpeg', dan 'utf8':",
            "lua_doc_get_text": "Mengembalikan seluruh isi teks dari dokumen aktif.",
            "lua_doc_set_text": "Mengganti teks dokumen dengan string yang diberikan.",
            "lua_doc_get_selection": "Mengembalikan teks yang sedang dipilih.",
            "lua_doc_replace_selection": "Mengganti teks terpilih dengan string baru.",
            "lua_doc_get_line_count": "Mengembalikan total jumlah baris.",
            "lua_doc_get_current_line": "Mengembalikan nomor baris berbasis 1 di posisi kursor.",
            "lua_doc_insert_text": "Menyisipkan teks pada offset karakter tertentu.",
            "lua_doc_clear": "Mengosongkan buffer dokumen.",
            "lua_doc_zoom": "Mengatur tingkat perbesaran font.",
            "lua_doc_print": "Mencetak keluaran ke log Konsol Lua.",
            "lua_doc_lpeg": "Mencocokkan Parsing Expression Grammar melalui LPeg Lua.",
            "lua_doc_utf8": "Menjalankan operasi UTF-8 sadar Unicode melalui luautf8."
        ]
    ]
}

// Global shorthand for localization
public func loc(_ key: String) -> String {
    LocalizationManager.shared.localized(key)
}
