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

/// Refined NotepadNext-inspired attached document tab strip harmonized across all 15 NotepadMac themes.
public struct NotepadTabBar: View {
    @ObservedObject var documentManager: DocumentManager
    @State private var isAddHovering: Bool = false

    public init(documentManager: DocumentManager) {
        self.documentManager = documentManager
    }

    private var theme: Theme {
        documentManager.activeTheme
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            // Base bottom baseline line; active tab sits cleanly in front to merge into the editor
            Rectangle()
                .fill(theme.borderSwiftUIColor.opacity(0.75))
                .frame(height: 1)

            HStack(alignment: .bottom, spacing: 0) {
                CompatScrollContainer(activeID: documentManager.activeDocumentID) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(alignment: .bottom, spacing: 1) {
                            ForEach(Array(documentManager.documents.enumerated()), id: \.element.id) { index, doc in
                                let isActive = (doc.id == documentManager.activeDocumentID)
                                let nextDoc = index + 1 < documentManager.documents.count
                                    ? documentManager.documents[index + 1]
                                    : nil
                                let isNextActive = nextDoc?.id == documentManager.activeDocumentID

                                TabItemView(
                                    document: doc,
                                    isActive: isActive,
                                    theme: theme,
                                    canMoveLeft: index > 0,
                                    canMoveRight: index + 1 < documentManager.documents.count,
                                    showTrailingDivider: !isActive && !isNextActive,
                                    onSelect: {
                                        documentManager.activeDocumentID = doc.id
                                    },
                                    onRename: {
                                        documentManager.promptRenameDocument(doc)
                                    },
                                    onClose: {
                                        documentManager.closeDocument(id: doc.id)
                                    },
                                    onCloseOthers: {
                                        documentManager.closeOtherDocuments(except: doc.id)
                                    },
                                    onCloseToTheRight: {
                                        documentManager.closeTabsToTheRight(of: doc.id)
                                    },
                                    onMoveLeft: {
                                        documentManager.moveDocumentLeft(id: doc.id)
                                    },
                                    onMoveRight: {
                                        documentManager.moveDocumentRight(id: doc.id)
                                    },
                                    canCompareWithActive: !isActive && documentManager.documents.count >= 2,
                                    onCompareWithActive: {
                                        documentManager.openCompare(
                                            left: documentManager.activeDocumentID,
                                            right: doc.id
                                        )
                                    }
                                )
                                .id(doc.id)
                            }

                            addTabButton
                                .padding(.leading, 4)
                                .padding(.bottom, 4)

                            // Double-click blank area on the tab bar to open a new document
                            Color.clear
                                .frame(minWidth: 28, maxWidth: .infinity, minHeight: 28)
                                .contentShape(Rectangle())
                                .onTapGesture(count: 2) {
                                    documentManager.newDocument()
                                }
                        }
                        .padding(.leading, 6)
                        .padding(.top, 4)
                    }
                }

                quickActionsBar
                    .padding(.trailing, 8)
                    .padding(.bottom, 4)
            }
        }
        .frame(height: 34)
        .background(theme.tabBarBgSwiftUIColor)
    }

    private var addTabButton: some View {
        CompatSymbol("plus", size: 11, weight: .semibold)
            .foregroundColor(
                isAddHovering
                    ? theme.foregroundSwiftUIColor
                    : (theme.isDark ? Color(white: 0.68) : Color(hex: "#57606a"))
            )
            .frame(width: 24, height: 22)
            .background(
                RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                    .fill(
                        isAddHovering
                            ? theme.borderSwiftUIColor.opacity(0.42)
                            : Color.clear
                    )
            )
            .contentShape(Rectangle())
            .onHover { isAddHovering = $0 }
            .onTapGesture {
                documentManager.newDocument()
            }
            .accessibility(addTraits: .isButton)
            .compatHelp("\(loc("new_tab")) (⌘N)")
    }

    private var quickActionsBar: some View {
        HStack(spacing: 4) {
            Divider()
                .frame(height: 16)
                .padding(.horizontal, 3)

            CompatMenuButton(items: {
                var entries: [CompatMenuItem] = documentManager.documents.map { doc in
                    .action(
                        title: doc.isModified ? "● \(doc.title)" : doc.title,
                        checked: doc.id == documentManager.activeDocumentID
                    ) {
                        documentManager.activeDocumentID = doc.id
                    }
                }
                entries.append(.divider)
                entries.append(.action(title: loc("new_tab") + " (⌘N)") {
                    documentManager.newDocument()
                })
                return entries
            }) {
                HStack(spacing: 4) {
                    CompatSymbol("list.bullet", size: 10.5, weight: .medium)
                    Text("\(documentManager.documents.count)")
                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                }
                .foregroundColor(theme.isDark ? Color(white: 0.72) : Color(hex: "#57606a"))
                .padding(.horizontal, 6)
                .frame(height: 22)
                .background(
                    RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                        .fill(theme.isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.04))
                )
            }
            .fixedSize()
            .compatHelp(loc("open_tabs"))
        }
    }
}

// MARK: - Refined Attached Top-Rounded Tab Item View

public struct TabItemView: View {
    @ObservedObject var document: EditorDocument
    public let isActive: Bool
    public let theme: Theme
    public let canMoveLeft: Bool
    public let canMoveRight: Bool
    public let canCompareWithActive: Bool
    public let showTrailingDivider: Bool
    public let onSelect: () -> Void
    public let onRename: () -> Void
    public let onClose: () -> Void
    public let onCloseOthers: () -> Void
    public let onCloseToTheRight: () -> Void
    public let onMoveLeft: () -> Void
    public let onMoveRight: () -> Void
    public let onCompareWithActive: () -> Void

    @State private var isHovering: Bool = false
    @State private var isCloseHovering: Bool = false

    public init(
        document: EditorDocument,
        isActive: Bool,
        theme: Theme,
        canMoveLeft: Bool = false,
        canMoveRight: Bool = false,
        showTrailingDivider: Bool = false,
        onSelect: @escaping () -> Void,
        onRename: @escaping () -> Void,
        onClose: @escaping () -> Void,
        onCloseOthers: @escaping () -> Void,
        onCloseToTheRight: @escaping () -> Void,
        onMoveLeft: @escaping () -> Void = {},
        onMoveRight: @escaping () -> Void = {},
        canCompareWithActive: Bool = false,
        onCompareWithActive: @escaping () -> Void = {}
    ) {
        self.document = document
        self.isActive = isActive
        self.theme = theme
        self.canMoveLeft = canMoveLeft
        self.canMoveRight = canMoveRight
        self.canCompareWithActive = canCompareWithActive
        self.showTrailingDivider = showTrailingDivider
        self.onSelect = onSelect
        self.onRename = onRename
        self.onClose = onClose
        self.onCloseOthers = onCloseOthers
        self.onCloseToTheRight = onCloseToTheRight
        self.onMoveLeft = onMoveLeft
        self.onMoveRight = onMoveRight
        self.onCompareWithActive = onCompareWithActive
    }

    private static let topCornerRadius: CGFloat = 6

    private var topAccentColor: Color {
        if let hex = document.tagColorHex {
            return Color(hex: hex)
        }
        return theme.isDark ? Color(hex: "#ff9f43") : Color(hex: "#e67e22")
    }

    @ViewBuilder
    private var tabBackground: some View {
        if let tagHex = document.tagColorHex {
            let baseTag = Color(hex: tagHex)
            if isActive {
                LinearGradient(
                    colors: [
                        baseTag.opacity(theme.isDark ? 0.22 : 0.14),
                        theme.activeTabBgSwiftUIColor
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            } else if isHovering {
                baseTag.opacity(theme.isDark ? 0.16 : 0.11)
            } else {
                baseTag.opacity(theme.isDark ? 0.08 : 0.05)
            }
        } else if isActive {
            theme.activeTabBgSwiftUIColor
        } else if isHovering {
            theme.activeTabBgSwiftUIColor.opacity(theme.isDark ? 0.50 : 0.68)
        } else {
            Color.clear
        }
    }

    private var borderStrokeColor: Color {
        if let tagHex = document.tagColorHex {
            return Color(hex: tagHex).opacity(isActive ? 0.58 : (isHovering ? 0.35 : 0.0))
        }
        if isActive {
            return theme.borderSwiftUIColor.opacity(theme.isDark ? 0.88 : 0.78)
        }
        if isHovering {
            return theme.borderSwiftUIColor.opacity(0.32)
        }
        return Color.clear
    }

    private var titleColor: Color {
        if isActive {
            return theme.foregroundSwiftUIColor
        }
        if isHovering {
            return theme.foregroundSwiftUIColor.opacity(0.92)
        }
        return theme.isDark ? Color(white: 0.70) : Color(hex: "#57606a")
    }

    public var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 6) {
                CompatSymbol(fileIconInfo.name, size: 11, weight: .medium)
                    .foregroundColor(isActive ? fileIconInfo.color : fileIconInfo.color.opacity(0.76))

                if let tagHex = document.tagColorHex {
                    Circle()
                        .fill(Color(hex: tagHex))
                        .frame(width: 6, height: 6)
                }

                Text(document.title)
                    .font(.system(size: 11.5, weight: isActive ? .medium : .regular))
                    .foregroundColor(titleColor)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(minWidth: 44, maxWidth: 175, alignment: .leading)

                statusBadge
            }

            closeButton
        }
        .padding(.leading, 10)
        .padding(.trailing, 7)
        .padding(.top, 2)
        // Uniform attached height prevents vertical bounce when switching tabs; active tab merges over baseline
        .frame(height: 30)
        .background(tabBackground)
        .clipShape(TopRoundedRectangle(radius: Self.topCornerRadius))
        .overlay(
            TabThreeSidedBorder(radius: Self.topCornerRadius)
                .stroke(borderStrokeColor, lineWidth: 1)
        )
        .overlay(topAccentStrip, alignment: .top)
        .overlay(trailingSeparatorOverlay, alignment: .trailing)
        .zIndex(isActive ? 2 : (isHovering ? 1 : 0))
        .contentShape(TopRoundedRectangle(radius: Self.topCornerRadius))
        .onHover { isHovering = $0 }
        .onTapGesture {
            onSelect()
        }
        .accessibility(addTraits: .isButton)
        .simultaneousGesture(
            TapGesture(count: 2).onEnded {
                onRename()
            }
        )
        .contextMenu {
            tabContextMenu
        }
    }

    @ViewBuilder
    private var trailingSeparatorOverlay: some View {
        if showTrailingDivider && !isHovering {
            Rectangle()
                .fill(theme.borderSwiftUIColor.opacity(0.45))
                .frame(width: 1, height: 14)
        }
    }

    @ViewBuilder
    private var statusBadge: some View {
        if document.isModified {
            Circle()
                .fill(Color(hex: "#eb5757"))
                .frame(width: 6, height: 6)
                .compatHelp(loc("unsaved_changes"))
        }

        if document.isReadOnly {
            CompatSymbol("lock.fill", size: 8)
                .foregroundColor(.secondary)
                .compatHelp("Read-Only Document")
        }
    }

    @ViewBuilder
    private var topAccentStrip: some View {
        let stripSpec: (opacity: Double, height: CGFloat)? = if isActive {
            (0.92, 2.0)
        } else if document.tagColorHex != nil {
            (0.75, 1.5)
        } else if isHovering {
            (0.38, 1.5)
        } else {
            nil
        }

        if let stripSpec {
            Capsule()
                .fill(topAccentColor.opacity(stripSpec.opacity))
                .frame(height: stripSpec.height)
                .padding(.horizontal, Self.topCornerRadius + 2)
                .padding(.top, 2)
        }
    }

    private var closeButton: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                .fill(isCloseHovering ? Color(hex: "#eb5757").opacity(0.24) : Color.clear)
                .frame(width: 16, height: 16)

            CompatSymbol("xmark", size: 8.5, weight: .bold)
                .foregroundColor(
                    isCloseHovering
                        ? Color(hex: "#eb5757")
                        : (isActive
                            ? theme.foregroundSwiftUIColor.opacity(0.68)
                            : (isHovering ? theme.foregroundSwiftUIColor.opacity(0.55) : .clear))
                )
        }
        .frame(width: 16, height: 16)
        .contentShape(Rectangle())
        .onHover { isCloseHovering = $0 }
        .onTapGesture {
            onClose()
        }
        .accessibility(addTraits: .isButton)
        .compatHelp("\(loc("close_tab")) (⌘W)")
        .opacity(isActive || isHovering ? 1.0 : 0.0)
    }

    @ViewBuilder
    private var tabContextMenu: some View {
        Button(loc("rename_tab") + "...") { onRename() }
        Divider()
        if canMoveLeft {
            Button(loc("move_tab_left")) { onMoveLeft() }
        }
        if canMoveRight {
            Button(loc("move_tab_right")) { onMoveRight() }
        }
        if canMoveLeft || canMoveRight {
            Divider()
        }
        if canCompareWithActive {
            Button(loc("compare_with_active_tab")) { onCompareWithActive() }
            Divider()
        }
        Button(loc("close_tab")) { onClose() }
        Button(loc("close_other_tabs")) { onCloseOthers() }
        Button(loc("close_tabs_to_right")) { onCloseToTheRight() }
        Divider()
        if let url = document.fileURL {
            Button(loc("copy_full_path")) {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(url.path, forType: .string)
            }
            Button(loc("reveal_in_finder")) {
                NSWorkspace.shared.activateFileViewerSelecting([url])
            }
            Divider()
        }
        if #available(macOS 11.0, *) {
            Menu(loc("tab_color")) {
                Button(loc("no_color")) { document.tagColorHex = nil }
                Divider()
                Button("🔴 Red") { document.tagColorHex = "#ff5f57" }
                Button("🟠 Coral") { document.tagColorHex = "#fe942e" }
                Button("🟡 Amber") { document.tagColorHex = "#fdbc40" }
                Button("🟢 Emerald") { document.tagColorHex = "#28c840" }
                Button("🟢 Teal") { document.tagColorHex = "#20c997" }
                Button("🔵 Sky Blue") { document.tagColorHex = "#528bff" }
                Button("🟣 Indigo") { document.tagColorHex = "#6366f1" }
                Button("🟣 Purple") { document.tagColorHex = "#b362ff" }
                Button("🌸 Pink") { document.tagColorHex = "#ec4899" }
                Button("⚪ Gray") { document.tagColorHex = "#808080" }
                Divider()
                Button(loc("custom_color") + "...") {
                    onRename()
                }
            }
        } else {
            Button(loc("tab_color") + "...") {
                onRename()
            }
        }
    }

    private var fileIconInfo: (name: String, color: Color) {
        switch document.language.id {
        case "swift":
            return ("swift", Color(hex: "#f05138"))
        case "python", "mojo":
            return ("chevron.left.forwardslash.chevron.right", Color(hex: "#3572a5"))
        case "javascript":
            return ("curlybraces.square.fill", Color(hex: "#f7df1e"))
        case "typescript":
            return ("curlybraces.square.fill", Color(hex: "#3178c6"))
        case "cpp", "c", "objc", "glsl":
            return ("c.square.fill", Color(hex: "#6866fb"))
        case "rust":
            return ("gearshape.2.fill", Color(hex: "#dea584"))
        case "go":
            return ("hare.fill", Color(hex: "#00add8"))
        case "zig":
            return ("bolt.fill", Color(hex: "#f7a41d"))
        case "html", "css", "php":
            return ("globe", Color(hex: "#e34c26"))
        case "markdown", "asciidoc", "latex", "tex":
            return ("doc.richtext.fill", Color(hex: "#458588"))
        case "json", "yaml", "xml", "toml", "props":
            return ("curlybraces", Color(hex: "#83a598"))
        case "lua":
            return ("moon.stars.fill", Color(hex: "#6c8eef"))
        case "bash", "powershell", "batch":
            return ("terminal.fill", Color(hex: "#4eaa25"))
        case "sql", "mysql", "mssql":
            return ("cylinder.split.1x2.fill", Color(hex: "#e38c00"))
        default:
            return ("doc.text.fill", Color(white: 0.65))
        }
    }
}

// MARK: - Shapes for Attached Top-Rounded Tab Geometry

/// Slightly top-rounded tab fill clip shape (only top two corners curve smoothly; bottom edge attaches flat to editor).
public struct TopRoundedRectangle: Shape {
    public var radius: CGFloat = 6

    public init(radius: CGFloat = 6) {
        self.radius = radius
    }

    public func path(in rect: CGRect) -> Path {
        let r = max(0, min(radius, min(rect.width * 0.5, rect.height)))
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addArc(
            tangent1End: CGPoint(x: rect.minX, y: rect.minY),
            tangent2End: CGPoint(x: rect.maxX, y: rect.minY),
            radius: r
        )
        path.addArc(
            tangent1End: CGPoint(x: rect.maxX, y: rect.minY),
            tangent2End: CGPoint(x: rect.maxX, y: rect.maxY),
            radius: r
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Three-sided border (left, top two rounded corners, right) omitting the bottom stroke for flush editor attachment.
private struct TabThreeSidedBorder: Shape {
    var radius: CGFloat = 6

    func path(in rect: CGRect) -> Path {
        let insetRect = rect.insetBy(dx: 0.5, dy: 0.5)
        let r = max(0, min(radius - 0.5, min(insetRect.width * 0.5, rect.height - 0.5)))
        var path = Path()
        path.move(to: CGPoint(x: insetRect.minX, y: rect.maxY))
        path.addArc(
            tangent1End: CGPoint(x: insetRect.minX, y: insetRect.minY),
            tangent2End: CGPoint(x: insetRect.maxX, y: insetRect.minY),
            radius: r
        )
        path.addArc(
            tangent1End: CGPoint(x: insetRect.maxX, y: insetRect.minY),
            tangent2End: CGPoint(x: insetRect.maxX, y: rect.maxY),
            radius: r
        )
        path.addLine(to: CGPoint(x: insetRect.maxX, y: rect.maxY))
        return path
    }
}
