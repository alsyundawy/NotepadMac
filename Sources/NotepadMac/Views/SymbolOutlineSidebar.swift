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

private struct OutlineRow: Identifiable {
    let id: String
    let symbol: DocumentSymbol
    let depth: Int
    let hasChildren: Bool
    let isExpanded: Bool
}

/// Tree-sitter-powered Document Symbol Outline sidebar compatible with macOS 10.15+.
public struct SymbolOutlineSidebar: View {
    public let documentID: UUID
    public let source: String
    public let languageID: String
    public let theme: Theme
    public let onSelectLine: (Int) -> Void
    public let onClose: () -> Void

    @State private var symbols: [DocumentSymbol] = []
    @State private var filterText: String = ""
    @State private var collapsedIDs: Set<String> = []
    @State private var parseGeneration: Int = 0
    @State private var debounceWorkItem: DispatchWorkItem?

    public init(
        documentID: UUID,
        source: String,
        languageID: String,
        theme: Theme,
        onSelectLine: @escaping (Int) -> Void,
        onClose: @escaping () -> Void
    ) {
        self.documentID = documentID
        self.source = source
        self.languageID = languageID
        self.theme = theme
        self.onSelectLine = onSelectLine
        self.onClose = onClose
    }

    public var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider()
            filterBar
            Divider()
            contentBody
        }
        .background(theme.backgroundSwiftUIColor)
        .onAppear {
            scheduleParse(immediate: true)
        }
        .compatOnChange(of: source) { _ in
            scheduleParse(immediate: false)
        }
        .compatOnChange(of: languageID) { _ in
            collapsedIDs.removeAll()
            scheduleParse(immediate: true)
        }
        .compatOnChange(of: documentID) { _ in
            collapsedIDs.removeAll()
            scheduleParse(immediate: true)
        }
    }

    private var headerBar: some View {
        HStack(spacing: 6) {
            CompatSymbol("list.bullet.indent", size: 11)
                .foregroundColor(.accentColor)
            Text(loc("symbol_outline"))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.primary)
            Spacer()
            Text("\(symbols.count)")
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(.secondary)
            ModalCloseButton {
                onClose()
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(theme.tabBarBgSwiftUIColor)
    }

    private var filterBar: some View {
        HStack(spacing: 6) {
            CompatSymbol("magnifyingglass", size: 11)
                .foregroundColor(.secondary)
            TextField(loc("filter_symbols"), text: $filterText)
                .textFieldStyle(PlainTextFieldStyle())
                .font(.system(size: 11))
            if !filterText.isEmpty {
                Button(action: { filterText = "" }) {
                    CompatSymbol("xmark.circle", size: 11)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
    }

    @ViewBuilder
    private var contentBody: some View {
        if !SymbolOutlineService.shared.supportsLanguage(languageID: languageID) {
            emptyState(loc("unsupported_outline_language"))
        } else {
            let rows = visibleRows
            if rows.isEmpty {
                emptyState(loc("no_symbols_found"))
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(rows) { row in
                            rowView(row)
                        }
                    }
                    .padding(.vertical, 4)
                    .padding(.horizontal, 4)
                }
            }
        }
    }

    private func emptyState(_ message: String) -> some View {
        VStack(spacing: 8) {
            Spacer()
            Text(message)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func rowView(_ row: OutlineRow) -> some View {
        HStack(spacing: 4) {
            if row.hasChildren {
                Button(action: { toggleCollapse(row.id) }) {
                    CompatSymbol(row.isExpanded ? "chevron.down" : "chevron.right", size: 9)
                        .foregroundColor(.secondary)
                        .frame(width: 12, height: 14)
                }
                .buttonStyle(PlainButtonStyle())
            } else {
                Spacer().frame(width: 12)
            }

            Button(action: { onSelectLine(row.symbol.startLine) }) {
                HStack(spacing: 5) {
                    Text(row.symbol.kind.badgeText)
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(badgeColor(for: row.symbol.kind))
                        .frame(minWidth: 16)
                    Text(row.symbol.name)
                        .font(.system(size: 11.5))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    Spacer()
                    Text(":\(row.symbol.startLine)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.leading, CGFloat(row.depth) * 12 + 4)
        .padding(.trailing, 6)
        .padding(.vertical, 3)
    }

    private func badgeColor(for kind: SymbolKind) -> Color {
        switch kind {
        case .class, .struct: return .blue
        case .enum, .protocol: return .purple
        case .function, .method: return .orange
        case .property, .constant, .key: return .green
        case .module: return .secondary
        }
    }

    private func toggleCollapse(_ id: String) {
        if collapsedIDs.contains(id) {
            collapsedIDs.remove(id)
        } else {
            collapsedIDs.insert(id)
        }
    }

    private var visibleRows: [OutlineRow] {
        let query = filterText.trimmingCharacters(in: .whitespacesAndNewlines)
        var rows: [OutlineRow] = []
        appendRows(from: symbols, depth: 0, query: query, into: &rows)
        return rows
    }

    private func appendRows(
        from list: [DocumentSymbol],
        depth: Int,
        query: String,
        into rows: inout [OutlineRow]
    ) {
        for sym in list {
            if !query.isEmpty {
                let matchesSelf = sym.name.localizedCaseInsensitiveContains(query)
                let matchingChildren = filterMatching(sym.children, query: query)
                if matchesSelf || !matchingChildren.isEmpty {
                    rows.append(OutlineRow(
                        id: sym.id,
                        symbol: sym,
                        depth: depth,
                        hasChildren: !sym.children.isEmpty,
                        isExpanded: true
                    ))
                    appendRows(from: matchesSelf ? sym.children : matchingChildren, depth: depth + 1, query: query, into: &rows)
                }
            } else {
                let hasChildren = !sym.children.isEmpty
                let isExpanded = !collapsedIDs.contains(sym.id)
                rows.append(OutlineRow(
                    id: sym.id,
                    symbol: sym,
                    depth: depth,
                    hasChildren: hasChildren,
                    isExpanded: isExpanded
                ))
                if hasChildren && isExpanded {
                    appendRows(from: sym.children, depth: depth + 1, query: query, into: &rows)
                }
            }
        }
    }

    private func filterMatching(_ list: [DocumentSymbol], query: String) -> [DocumentSymbol] {
        list.filter { sym in
            sym.name.localizedCaseInsensitiveContains(query) || !filterMatching(sym.children, query: query).isEmpty
        }
    }

    private func scheduleParse(immediate: Bool) {
        debounceWorkItem?.cancel()
        parseGeneration += 1
        let targetGen = parseGeneration
        let textSnapshot = source
        let langSnapshot = languageID

        let work = DispatchWorkItem {
            SymbolOutlineService.shared.parseSymbolsAsync(
                source: textSnapshot,
                languageID: langSnapshot,
                generation: targetGen
            ) { parsed, gen in
                if gen == parseGeneration {
                    symbols = parsed
                }
            }
        }
        debounceWorkItem = work
        if immediate {
            work.perform()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: work)
        }
    }
}
