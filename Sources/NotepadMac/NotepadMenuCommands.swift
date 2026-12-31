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

import SwiftUI
import AppKit

@available(macOS 11.0, *)
struct AppMenuCommands: Commands {
    @ObservedObject private var localization = LocalizationManager.shared

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button(loc("about")) {
                NotificationCenter.default.post(
                    name: .notepadShowAbout,
                    object: nil
                )
            }

            Button(loc("check_updates")) {
                NotificationCenter.default.post(
                    name: .notepadShowCheckUpdate,
                    object: nil
                )
            }

            Divider()

            Button(loc("preferences") + "...") {
                NotificationCenter.default.post(
                    name: .notepadShowPreferences,
                    object: nil
                )
            }
            .keyboardShortcut(",", modifiers: .command)
        }
    }
}

@available(macOS 11.0, *)
struct FileMenuCommands: Commands {
    @ObservedObject private var localization = LocalizationManager.shared

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button(localization.localized("new_document")) {
                NotificationCenter.default.post(name: .notepadNewDocument, object: nil)
            }
            .keyboardShortcut("n", modifiers: .command)

            Button(localization.localized("open_file")) {
                NotificationCenter.default.post(name: .notepadOpenDocument, object: nil)
            }
            .keyboardShortcut("o", modifiers: .command)

            Divider()

            Button(localization.localized("close_tab")) {
                NotificationCenter.default.post(name: .notepadCloseTab, object: nil)
            }
            .keyboardShortcut("w", modifiers: .command)

            Button(localization.localized("close_all_tabs")) {
                NotificationCenter.default.post(name: .notepadCloseAllTabs, object: nil)
            }
            .keyboardShortcut("w", modifiers: [.command, .option])

            Button(localization.localized("rename_tab") + "...") {
                NotificationCenter.default.post(name: .notepadRenameTab, object: nil)
            }
            .keyboardShortcut("r", modifiers: [.command, .shift])

            Divider()

            Button(localization.localized("save")) {
                NotificationCenter.default.post(name: .notepadSaveDocument, object: nil)
            }
            .keyboardShortcut("s", modifiers: .command)

            Button(localization.localized("save_as")) {
                NotificationCenter.default.post(name: .notepadSaveAsDocument, object: nil)
            }
            .keyboardShortcut("s", modifiers: [.command, .shift])

            Button(localization.localized("save_all")) {
                NotificationCenter.default.post(name: .notepadSaveAllDocuments, object: nil)
            }
            .keyboardShortcut("s", modifiers: [.command, .option])

            Divider()

            Button(localization.localized("page_setup")) {
                NotificationCenter.default.post(name: .notepadPageSetup, object: nil)
            }
            .keyboardShortcut("p", modifiers: [.command, .shift])

            Button(localization.localized("print")) {
                NotificationCenter.default.post(name: .notepadPrint, object: nil)
            }
            .keyboardShortcut("p", modifiers: .command)
        }
    }
}

@available(macOS 11.0, *)
struct EditMenuCommands: Commands {
    @ObservedObject private var localization = LocalizationManager.shared

    var body: some Commands {
        CommandGroup(replacing: .undoRedo) {
            Button(localization.localized("undo")) {
                NotificationCenter.default.post(name: .notepadUndo, object: nil)
            }
            .keyboardShortcut("z", modifiers: .command)

            Button(localization.localized("redo")) {
                NotificationCenter.default.post(name: .notepadRedo, object: nil)
            }
            .keyboardShortcut("z", modifiers: [.command, .shift])
        }

        CommandGroup(replacing: .pasteboard) {
            Button(localization.localized("cut")) {
                NotificationCenter.default.post(name: .notepadCut, object: nil)
            }
            .keyboardShortcut("x", modifiers: .command)

            Button(localization.localized("copy_action")) {
                NotificationCenter.default.post(name: .notepadCopy, object: nil)
            }
            .keyboardShortcut("c", modifiers: .command)

            Button(localization.localized("paste")) {
                NotificationCenter.default.post(name: .notepadPaste, object: nil)
            }
            .keyboardShortcut("v", modifiers: .command)

            Button(localization.localized("duplicate_line")) {
                NotificationCenter.default.post(name: .notepadDuplicateLine, object: nil)
            }
            .keyboardShortcut("d", modifiers: .command)

            Button(localization.localized("delete_line")) {
                NotificationCenter.default.post(name: .notepadDeleteLine, object: nil)
            }
            .keyboardShortcut("k", modifiers: [.command, .shift])

            Button(localization.localized("select_all")) {
                NotificationCenter.default.post(name: .notepadSelectAll, object: nil)
            }
            .keyboardShortcut("a", modifiers: .command)

            Button(localization.localized("date_time")) {
                NotificationCenter.default.post(name: .notepadInsertDateTime, object: nil)
            }
            .keyboardShortcut(KeyEquivalent("\u{F708}"), modifiers: [])

            Divider()

            Button(localization.localized("check_spelling_while_typing")) {
                NotificationCenter.default.post(name: .notepadToggleSpellCheck, object: nil)
            }
            .keyboardShortcut(";", modifiers: [.command, .option])
        }

        CommandMenu(localization.localized("find")) {
            Button {
                NotificationCenter.default.post(name: .notepadShowFindDialog, object: nil)
            } label: {
                Label(localization.localized("find_dots"), systemImage: "magnifyingglass")
            }
            .keyboardShortcut("f", modifiers: .command)

            Button {
                NotificationCenter.default.post(name: .notepadShowReplaceDialog, object: nil)
            } label: {
                Label(localization.localized("replace_dots"), systemImage: "arrow.triangle.2.circlepath")
            }
            .keyboardShortcut("f", modifiers: [.command, .option])

            Button {
                NotificationCenter.default.post(name: .notepadShowMarkDialog, object: nil)
            } label: {
                Label(localization.localized("mark") + "...", systemImage: "bookmark.fill")
            }
            .keyboardShortcut("m", modifiers: [.command, .shift])

            Button {
                NotificationCenter.default.post(name: .notepadToggleFind, object: nil)
            } label: {
                Label(localization.localized("find_bar"), systemImage: "character.magnifyingglass")
            }
            .keyboardShortcut("f", modifiers: [.command, .shift])

            Divider()

            Button(localization.localized("find_next")) {
                NotificationCenter.default.post(name: .notepadFindNext, object: nil)
            }
            .keyboardShortcut("g", modifiers: .command)

            Button(localization.localized("find_prev")) {
                NotificationCenter.default.post(name: .notepadFindPrevious, object: nil)
            }
            .keyboardShortcut("g", modifiers: [.command, .shift])

            Button(localization.localized("use_selection_for_find")) {
                NotificationCenter.default.post(name: .notepadUseSelectionForFind, object: nil)
            }
            .keyboardShortcut("e", modifiers: .command)

            Button(localization.localized("go_to_line")) {
                NotificationCenter.default.post(name: .notepadPromptGoToLine, object: nil)
            }
            .keyboardShortcut("l", modifiers: .command)
        }
    }
}

@available(macOS 11.0, *)
struct FormatMenuCommands: Commands {
    @ObservedObject private var localization = LocalizationManager.shared

    var body: some Commands {
        CommandMenu(localization.localized("format")) {
            Menu(localization.localized("convert_case")) {
                Button(localization.localized("uppercase")) {
                    NotificationCenter.default.post(name: .notepadMakeUpperCase, object: nil)
                }
                .keyboardShortcut("u", modifiers: [.command, .shift])

                Button(localization.localized("lowercase")) {
                    NotificationCenter.default.post(name: .notepadMakeLowerCase, object: nil)
                }
                .keyboardShortcut("u", modifiers: [.option, .command])

                Button(localization.localized("capitalize")) {
                    NotificationCenter.default.post(name: .notepadCapitalize, object: nil)
                }

                Button(localization.localized("invert_case")) {
                    NotificationCenter.default.post(name: .notepadInvertCase, object: nil)
                }
            }

            Divider()

            Button {
                NotificationCenter.default.post(name: .notepadToggleWordWrap, object: nil)
            } label: {
                Label(localization.localized("word_wrap"), systemImage: "text.word.spacing")
            }
            .keyboardShortcut("z", modifiers: .option)

            Divider()

            Menu(localization.localized("font_size_menu")) {
                Button {
                    NotificationCenter.default.post(name: .notepadZoomIn, object: nil)
                } label: {
                    Label(localization.localized("bigger"), systemImage: "plus.magnifyingglass")
                }

                Button {
                    NotificationCenter.default.post(name: .notepadZoomOut, object: nil)
                } label: {
                    Label(localization.localized("smaller"), systemImage: "minus.magnifyingglass")
                }

                Button {
                    NotificationCenter.default.post(name: .notepadResetZoom, object: nil)
                } label: {
                    Label(localization.localized("default_size"), systemImage: "equal.circle")
                }
            }

            Divider()

            lineEndingsMenu
            encodingMenu
        }
    }

    private var lineEndingsMenu: some View {
        Menu(localization.localized("line_endings")) {
            Button("Unix (LF)") {
                NotificationCenter.default.post(
                    name: .notepadSetLineEnding,
                    object: nil,
                    userInfo: ["ending": LineEnding.unixLF]
                )
            }
            Button("Windows (CRLF)") {
                NotificationCenter.default.post(
                    name: .notepadSetLineEnding,
                    object: nil,
                    userInfo: ["ending": LineEnding.windowsCRLF]
                )
            }
            Button("Classic Mac (CR)") {
                NotificationCenter.default.post(
                    name: .notepadSetLineEnding,
                    object: nil,
                    userInfo: ["ending": LineEnding.macCR]
                )
            }
        }
    }

    private var encodingMenu: some View {
        Menu(localization.localized("file_encoding")) {
            Button("UTF-8") {
                NotificationCenter.default.post(
                    name: .notepadSetEncoding,
                    object: nil,
                    userInfo: ["encoding": String.Encoding.utf8]
                )
            }
            Button("UTF-16") {
                NotificationCenter.default.post(
                    name: .notepadSetEncoding,
                    object: nil,
                    userInfo: ["encoding": String.Encoding.utf16]
                )
            }
            Button("ASCII") {
                NotificationCenter.default.post(
                    name: .notepadSetEncoding,
                    object: nil,
                    userInfo: ["encoding": String.Encoding.ascii]
                )
            }
            Button("ISO-Latin-1") {
                NotificationCenter.default.post(
                    name: .notepadSetEncoding,
                    object: nil,
                    userInfo: ["encoding": String.Encoding.isoLatin1]
                )
            }
            Button("Windows-1252") {
                NotificationCenter.default.post(
                    name: .notepadSetEncoding,
                    object: nil,
                    userInfo: ["encoding": String.Encoding.windowsCP1252]
                )
            }
            Button("Shift_JIS") {
                NotificationCenter.default.post(
                    name: .notepadSetEncoding,
                    object: nil,
                    userInfo: ["encoding": String.Encoding.shiftJIS]
                )
            }
        }
    }
}

@available(macOS 11.0, *)
struct ViewMenuCommands: Commands {
    @ObservedObject private var localization = LocalizationManager.shared

    var body: some Commands {
        CommandMenu(localization.localized("view")) {
            Button(localization.localized("line_numbers")) {
                NotificationCenter.default.post(name: .notepadToggleLineNumbers, object: nil)
            }
            Button(localization.localized("code_folding")) {
                NotificationCenter.default.post(name: .notepadToggleFolding, object: nil)
            }
            Button(localization.localized("white_space")) {
                NotificationCenter.default.post(name: .notepadToggleWhiteSpace, object: nil)
            }
            Button(localization.localized("indent_guides")) {
                NotificationCenter.default.post(name: .notepadToggleIndentGuides, object: nil)
            }
            Button(localization.localized("markdown_preview")) {
                NotificationCenter.default.post(name: .notepadToggleMarkdownPreview, object: nil)
            }
            .keyboardShortcut("m", modifiers: [.command, .option])

            Button(localization.localized("symbol_outline")) {
                NotificationCenter.default.post(name: .notepadToggleSymbolOutline, object: nil)
            }
            .keyboardShortcut("o", modifiers: [.command, .option])

            Divider()

            Button {
                NotificationCenter.default.post(name: .notepadZoomIn, object: nil)
            } label: {
                Label(localization.localized("zoom_in"), systemImage: "plus.magnifyingglass")
            }
            .keyboardShortcut("+", modifiers: .command)

            Button {
                NotificationCenter.default.post(name: .notepadZoomOut, object: nil)
            } label: {
                Label(localization.localized("zoom_out"), systemImage: "minus.magnifyingglass")
            }
            .keyboardShortcut("-", modifiers: .command)

            Button {
                NotificationCenter.default.post(name: .notepadResetZoom, object: nil)
            } label: {
                Label(localization.localized("reset_zoom"), systemImage: "equal.circle")
            }
            .keyboardShortcut("0", modifiers: .command)
        }
    }
}

@available(macOS 11.0, *)
struct ExtraMenuCommands: Commands {
    @ObservedObject private var localization = LocalizationManager.shared

    var body: some Commands {
        CommandMenu(localization.localized("language_menu")) {
            Button(LexerRegistry.shared.plainTextLanguage.displayName) {
                NotificationCenter.default.post(
                    name: .notepadSelectLanguage,
                    object: nil,
                    userInfo: ["language": LexerRegistry.shared.plainTextLanguage]
                )
            }

            Divider()

            ForEach(LexerRegistry.shared.alphabeticalGroups) { group in
                Menu(group.letter) {
                    ForEach(group.languages) { lang in
                        Button(lang.displayName) {
                            NotificationCenter.default.post(
                                name: .notepadSelectLanguage,
                                object: nil,
                                userInfo: ["language": lang]
                            )
                        }
                    }
                }
            }
        }

        CommandMenu(localization.localized("theme_menu")) {
            ForEach(Theme.allThemes) { theme in
                Button(theme.name) {
                    NotificationCenter.default.post(
                        name: .notepadSelectTheme,
                        object: nil,
                        userInfo: ["theme": theme]
                    )
                }
            }
        }

        CommandMenu(localization.localized("tools")) {
            Button(localization.localized("tools_hub")) {
                NotificationCenter.default.post(
                    name: .notepadShowTools,
                    object: nil,
                    userInfo: ["tab": 0]
                )
            }
            .keyboardShortcut("t", modifiers: [.control, .command])

            Divider()

            Menu(localization.localized("hash_tools")) {
                Button(localization.localized("generate_hash") + " (SHA-256)...") {
                    NotificationCenter.default.post(
                        name: .notepadShowTools,
                        object: nil,
                        userInfo: ["tab": 0]
                    )
                }
                .keyboardShortcut("h", modifiers: [.control, .command])
            }

            Menu(localization.localized("mime_tools")) {
                Button(localization.localized("mime_tools") + " (Base64 / URL)...") {
                    NotificationCenter.default.post(
                        name: .notepadShowTools,
                        object: nil,
                        userInfo: ["tab": 1]
                    )
                }
                .keyboardShortcut("m", modifiers: [.control, .command])
            }

            Menu(localization.localized("converter")) {
                Button(localization.localized("converter") + " (HEX / Numbers)...") {
                    NotificationCenter.default.post(
                        name: .notepadShowTools,
                        object: nil,
                        userInfo: ["tab": 2]
                    )
                }
                .keyboardShortcut("c", modifiers: [.control, .command])
            }

            Menu(localization.localized("encryption")) {
                Button(localization.localized("encryption") + " (AES-256)...") {
                    NotificationCenter.default.post(
                        name: .notepadShowTools,
                        object: nil,
                        userInfo: ["tab": 3]
                    )
                }
                .keyboardShortcut("e", modifiers: [.control, .command])
            }

            Menu(localization.localized("developer_tools")) {
                Button(localization.localized("developer_tools") + " (JSON / XML / JWT)...") {
                    NotificationCenter.default.post(
                        name: .notepadShowTools,
                        object: nil,
                        userInfo: ["tab": 4]
                    )
                }
                .keyboardShortcut("d", modifiers: [.control, .command])
            }

            Divider()

            Button(localization.localized("lua_console")) {
                NotificationCenter.default.post(name: .notepadToggleLuaConsole, object: nil)
            }
            .keyboardShortcut("l", modifiers: [.command, .option])

            Button(localization.localized("compare_documents") + "...") {
                NotificationCenter.default.post(name: .notepadShowDocumentCompare, object: nil)
            }
        }

        CommandGroup(replacing: .help) {
            Button(localization.localized("notepad_help")) {
                if let url = URL(string: "https://github.com/alsyundawy/NotepadMac") {
                    NSWorkspace.shared.open(url)
                }
            }
            Button(localization.localized("about")) {
                NotificationCenter.default.post(name: .notepadShowAbout, object: nil)
            }
            Button(localization.localized("check_updates")) {
                NotificationCenter.default.post(name: .notepadShowCheckUpdate, object: nil)
            }
            Divider()
            Button(localization.localized("keyboard_shortcuts")) {
                NotificationCenter.default.post(name: .notepadShowPreferences, object: nil)
            }
        }
    }
}
