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
            // Left Status
            if let doc = documentManager.activeDocument {
                HStack(spacing: 6) {
                    Circle()
                        .fill(doc.isModified ? Color.orange : Color.green)
                        .frame(width: 6, height: 6)
                    Text(doc.isModified ? loc("modified") : loc("ready"))
                        .font(.system(size: 11))
                        .foregroundColor(secondaryTextColor)

                    Text("•")
                        .foregroundColor(separatorColor)

                    Text("\(doc.lineCount) \(loc("lines"))")
                        .font(.system(size: 11))
                        .foregroundColor(secondaryTextColor)

                    Text("•")
                        .foregroundColor(separatorColor)

                    Text(doc.fileSizeDescription)
                        .font(.system(size: 11))
                        .foregroundColor(secondaryTextColor)

                    if let branch = doc.gitBranch, !branch.isEmpty {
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
            } else {
                Text(loc("ready"))
                    .font(.system(size: 11))
                    .foregroundColor(secondaryTextColor)
            }

            Spacer()

            // Right Status (Cursor & Encoding & Lexer)
            if let doc = documentManager.activeDocument {
                HStack(spacing: 12) {
                    // Line & Column
                    Text("\(loc("line_short")) \(doc.cursorLine), \(loc("col_short")) \(doc.cursorColumn)")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(secondaryTextColor)

                    if doc.selectionLength > 0 {
                        Text("(\(doc.selectionLength) \(loc("selected_short")))")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(theme.isDark ? .blue : Color(hex: "#0969da"))
                    }

                    Divider()
                        .frame(height: 12)
                        .background(theme.borderSwiftUIColor)

                    // Line Ending Menu
                    CompatMenuButton(items: {
                        LineEnding.allCases.map { ending in
                            .action(title: ending.rawValue, checked: doc.lineEnding == ending) {
                                documentManager.setLineEnding(ending)
                            }
                        }
                    }) {
                        Text(doc.lineEnding.rawValue)
                            .font(.system(size: 11))
                            .foregroundColor(secondaryTextColor)
                    }

                    Divider()
                        .frame(height: 12)
                        .background(theme.borderSwiftUIColor)

                    // Encoding Menu
                    CompatMenuButton(items: {
                        [
                            .action(title: "UTF-8", checked: doc.encoding == .utf8) {
                                documentManager.setEncoding(.utf8)
                            },
                            .action(title: "UTF-16", checked: doc.encoding == .utf16) {
                                documentManager.setEncoding(.utf16)
                            },
                            .action(title: "ASCII", checked: doc.encoding == .ascii) {
                                documentManager.setEncoding(.ascii)
                            },
                            .action(title: "ISO-Latin-1", checked: doc.encoding == .isoLatin1) {
                                documentManager.setEncoding(.isoLatin1)
                            }
                        ]
                    }) {
                        Text(doc.encodingName)
                            .font(.system(size: 11))
                            .foregroundColor(secondaryTextColor)
                    }

                    Divider()
                        .frame(height: 12)
                        .background(theme.borderSwiftUIColor)

                    // Lexer Language Menu
                    CompatMenuButton(items: {
                        var menuItems: [CompatMenuItem] = [
                            .action(
                                title: LexerRegistry.shared.plainTextLanguage.displayName,
                                checked: doc.language.id == LexerRegistry.shared.plainTextLanguage.id
                            ) {
                                doc.language = LexerRegistry.shared.plainTextLanguage
                            },
                            .divider
                        ]
                        for group in LexerRegistry.shared.alphabeticalGroups {
                            let sub = group.languages.map { lang in
                                CompatMenuItem.action(
                                    title: lang.displayName,
                                    checked: doc.language.id == lang.id
                                ) {
                                    doc.language = lang
                                }
                            }
                            menuItems.append(.submenu(title: group.letter, items: sub))
                        }
                        return menuItems
                    }) {
                        HStack(spacing: 4) {
                            Text(doc.language.displayName)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(primaryTextColor)
                            CompatSymbol("chevron.up.chevron.down", size: 8)
                                .foregroundColor(secondaryTextColor)
                        }
                    }

                    Divider()
                        .frame(height: 12)
                        .background(theme.borderSwiftUIColor)

                    // Quick Find & Replace Icons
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

                    // Word Wrap Toggle Icon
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

                    // Zoom Controls & Icons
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
                            let zoomPercent = max(10, 100 + doc.zoomOffset * 10)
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
