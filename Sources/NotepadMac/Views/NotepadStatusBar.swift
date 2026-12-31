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

public struct NotepadStatusBar: View {
    @ObservedObject var documentManager: DocumentManager

    public init(documentManager: DocumentManager) {
        self.documentManager = documentManager
    }

    private var theme: Theme {
        documentManager.activeTheme
    }

    private var secondaryTextColor: Color {
        theme.isDark ? Color(white: 0.7) : Color(hex: "#57606a")
    }

    private var primaryTextColor: Color {
        theme.isDark ? Color(white: 0.9) : Color(hex: "#24292f")
    }

    private var separatorColor: Color {
        theme.isDark ? Color.white.opacity(0.2) : Color.black.opacity(0.2)
    }

    public var body: some View {
        HStack(spacing: 12) {
            if let doc = documentManager.activeDocument {
                StatusBarLeftDocumentInfo(
                    document: doc,
                    theme: theme,
                    secondaryTextColor: secondaryTextColor,
                    separatorColor: separatorColor
                )
            } else {
                Text(loc("ready"))
                    .font(.system(size: 11))
                    .foregroundColor(secondaryTextColor)
            }

            Spacer()

            if let doc = documentManager.activeDocument {
                StatusBarRightDocumentInfo(
                    document: doc,
                    documentManager: documentManager,
                    theme: theme,
                    primaryTextColor: primaryTextColor,
                    secondaryTextColor: secondaryTextColor
                )
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(theme.statusBarBgSwiftUIColor)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(theme.borderSwiftUIColor),
            alignment: .top
        )
    }
}

private struct StatusBarLeftDocumentInfo: View {
    @ObservedObject var document: EditorDocument
    let theme: Theme
    let secondaryTextColor: Color
    let separatorColor: Color

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(document.isModified ? Color.orange : Color.green)
                .frame(width: 6, height: 6)
            Text(document.isModified ? loc("modified") : loc("ready"))
                .font(.system(size: 11))
                .foregroundColor(secondaryTextColor)

            Text("•")
                .foregroundColor(separatorColor)

            Text("\(document.lineCount) \(loc("lines"))")
                .font(.system(size: 11))
                .foregroundColor(secondaryTextColor)

            Text("•")
                .foregroundColor(separatorColor)

            Text(document.fileSizeDescription)
                .font(.system(size: 11))
                .foregroundColor(secondaryTextColor)

            if let branch = document.gitBranch, !branch.isEmpty {
                Text("•")
                    .foregroundColor(separatorColor)

                HStack(spacing: 3) {
                    CompatSymbol("arrow.branch", size: 10)
                        .foregroundColor(theme.isDark ? .green : Color(hex: "#1a7f37"))
                    Text(branch)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(secondaryTextColor)
                        .lineLimit(1)
                }
            }
        }
    }
}

private struct StatusBarRightDocumentInfo: View {
    @ObservedObject var document: EditorDocument
    @ObservedObject var documentManager: DocumentManager
    let theme: Theme
    let primaryTextColor: Color
    let secondaryTextColor: Color

    var body: some View {
        HStack(spacing: 12) {
            Text("\(loc("line_short")) \(document.cursorLine), \(loc("col_short")) \(document.cursorColumn)")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(secondaryTextColor)

            if document.selectionLength > 0 {
                Text("(\(document.selectionLength) \(loc("selected_short")))")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(theme.isDark ? .blue : Color(hex: "#0969da"))
            }

            Divider()
                .frame(height: 12)
                .background(theme.borderSwiftUIColor)

            CompatMenuButton(items: {
                LineEnding.allCases.map { ending in
                    .action(title: ending.rawValue, checked: document.lineEnding == ending) {
                        documentManager.setLineEnding(ending)
                    }
                }
            }) {
                Text(document.lineEnding.rawValue)
                    .font(.system(size: 11))
                    .foregroundColor(secondaryTextColor)
            }

            Divider()
                .frame(height: 12)
                .background(theme.borderSwiftUIColor)

            CompatMenuButton(items: {
                [
                    .action(title: "UTF-8", checked: document.encoding == .utf8) {
                        documentManager.setEncoding(.utf8)
                    },
                    .action(title: "UTF-16", checked: document.encoding == .utf16) {
                        documentManager.setEncoding(.utf16)
                    },
                    .action(title: "ASCII", checked: document.encoding == .ascii) {
                        documentManager.setEncoding(.ascii)
                    },
                    .action(title: "ISO-8859-1", checked: document.encoding == .isoLatin1) {
                        documentManager.setEncoding(.isoLatin1)
                    },
                    .action(title: "Windows-1252", checked: document.encoding == .windowsCP1252) {
                        documentManager.setEncoding(.windowsCP1252)
                    },
                    .action(title: "Shift_JIS", checked: document.encoding == .shiftJIS) {
                        documentManager.setEncoding(.shiftJIS)
                    }
                ]
            }) {
                Text(document.encodingName)
                    .font(.system(size: 11))
                    .foregroundColor(secondaryTextColor)
            }

            Divider()
                .frame(height: 12)
                .background(theme.borderSwiftUIColor)

            CompatMenuButton(items: {
                var menuItems: [CompatMenuItem] = [
                    .action(
                        title: LexerRegistry.shared.plainTextLanguage.displayName,
                        checked: document.language.id == LexerRegistry.shared.plainTextLanguage.id
                    ) {
                        document.language = LexerRegistry.shared.plainTextLanguage
                    },
                    .divider
                ]
                for group in LexerRegistry.shared.alphabeticalGroups {
                    let sub = group.languages.map { lang in
                        CompatMenuItem.action(
                            title: lang.displayName,
                            checked: document.language.id == lang.id
                        ) {
                            document.language = lang
                        }
                    }
                    menuItems.append(.submenu(title: group.letter, items: sub))
                }
                return menuItems
            }) {
                HStack(spacing: 4) {
                    Text(document.language.displayName)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(primaryTextColor)
                    CompatSymbol("chevron.up.chevron.down", size: 8)
                        .foregroundColor(secondaryTextColor)
                }
            }

            Divider()
                .frame(height: 12)
                .background(theme.borderSwiftUIColor)

            HStack(spacing: 6) {
                Button(action: {
                    documentManager.findDialogTab = 0
                    documentManager.isFindReplaceDialogPresented = true
                }) {
                    CompatSymbol("magnifyingglass", size: 11)
                        .foregroundColor(secondaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
                .compatHelp("\(loc("find_dots")) (⌘F)")

                Button {
                    documentManager.findDialogTab = 1
                    documentManager.isFindReplaceDialogPresented = true
                } label: {
                    CompatSymbol("arrow.triangle.2.circlepath", size: 11)
                        .foregroundColor(secondaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
                .compatHelp("\(loc("replace_dots")) (⌥⌘F)")

                Button {
                    documentManager.findDialogTab = 2
                    documentManager.isFindReplaceDialogPresented = true
                } label: {
                    CompatSymbol("bookmark.fill", size: 11)
                        .foregroundColor(secondaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
                .compatHelp("\(loc("mark"))... (⇧⌘M)")
            }

            Divider()
                .frame(height: 12)
                .background(theme.borderSwiftUIColor)

            Button {
                documentManager.isWordWrapEnabled.toggle()
            } label: {
                HStack(spacing: 3) {
                    CompatSymbol("text.word.spacing", size: 10)
                    Text(documentManager.isWordWrapEnabled ? loc("word_wrap_short") : loc("no_wrap_short"))
                        .font(.system(size: 11))
                }
                .foregroundColor(
                    documentManager.isWordWrapEnabled
                        ? (theme.isDark ? .blue : Color(hex: "#0969da"))
                        : secondaryTextColor
                )
            }
            .buttonStyle(PlainButtonStyle())
            .compatHelp("\(loc("toggle_word_wrap")) (⌥Z)")

            Divider()
                .frame(height: 12)
                .background(theme.borderSwiftUIColor)

            HStack(spacing: 4) {
                Button {
                    documentManager.zoomOut()
                } label: {
                    CompatSymbol("minus.magnifyingglass", size: 10)
                        .foregroundColor(secondaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
                .compatHelp("\(loc("zoom_out")) (⌘-)")

                Button {
                    documentManager.resetZoom()
                } label: {
                    let zoomPercent = max(10, 100 + document.zoomOffset * 10)
                    Text("\(zoomPercent)%")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(primaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
                .compatHelp("\(loc("reset_zoom")) (⌘0)")

                Button {
                    documentManager.zoomIn()
                } label: {
                    CompatSymbol("plus.magnifyingglass", size: 10)
                        .foregroundColor(secondaryTextColor)
                }
                .buttonStyle(PlainButtonStyle())
                .compatHelp("\(loc("zoom_in")) (⌘+)")
            }
        }
    }
}
