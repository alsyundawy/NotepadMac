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

public struct DocumentCompareView: View {
    @ObservedObject var documentManager: DocumentManager
    @ObservedObject private var localization = LocalizationManager.shared
    @State private var showOnlyChanges: Bool = false

    public init(documentManager: DocumentManager) {
        self.documentManager = documentManager
    }

    private var theme: Theme {
        documentManager.activeTheme
    }

    private var leftDoc: EditorDocument? {
        documentManager.documents.first(where: { $0.id == documentManager.compareLeftDocumentID })
            ?? documentManager.activeDocument
            ?? documentManager.documents.first
    }

    private var rightDoc: EditorDocument? {
        if let rightID = documentManager.compareRightDocumentID,
           let match = documentManager.documents.first(where: { $0.id == rightID }) {
            return match
        }
        return documentManager.documents.first(where: { $0.id != leftDoc?.id }) ?? leftDoc
    }

    public var body: some View {
        if let left = leftDoc, let right = rightDoc {
            DocumentCompareBody(
                documentManager: documentManager,
                leftDocument: left,
                rightDocument: right,
                showOnlyChanges: $showOnlyChanges
            )
        } else {
            EmptyView()
        }
    }
}

private struct DocumentCompareBody: View {
    @ObservedObject var documentManager: DocumentManager
    @ObservedObject var leftDocument: EditorDocument
    @ObservedObject var rightDocument: EditorDocument
    @ObservedObject private var localization = LocalizationManager.shared
    @Binding var showOnlyChanges: Bool
    @State private var cachedRows: [DiffRow] = []

    private var theme: Theme {
        documentManager.activeTheme
    }

    private func recomputeDiff() {
        cachedRows = DocumentDiffService.compare(
            left: leftDocument.content,
            right: rightDocument.content
        )
    }

    var body: some View {
        let allRows = cachedRows
        let addedCount = allRows.filter { $0.kind == .inserted }.count
        let removedCount = allRows.filter { $0.kind == .deleted }.count
        let modifiedCount = allRows.filter { $0.kind == .modified }.count
        let rows = showOnlyChanges ? allRows.filter { $0.kind != .unchanged } : allRows

        VStack(spacing: 0) {
            headerBar(added: addedCount, removed: removedCount, modified: modifiedCount)
            Divider()
            documentSelectorBar
            Divider()
            diffListSection(rows: rows)
        }
        .frame(minWidth: 880, minHeight: 540)
        .background(theme.backgroundSwiftUIColor)
        .compatCancelAction()
        .onAppear { recomputeDiff() }
        .compatOnChange(of: leftDocument.id) { _ in recomputeDiff() }
        .compatOnChange(of: rightDocument.id) { _ in recomputeDiff() }
        .compatOnChange(of: leftDocument.content) { _ in recomputeDiff() }
        .compatOnChange(of: rightDocument.content) { _ in recomputeDiff() }
    }

    private func headerBar(added: Int, removed: Int, modified: Int) -> some View {
        HStack(spacing: 12) {
            CompatSymbol("arrow.left.arrow.right.square", size: 15, weight: .semibold)
                .foregroundColor(Color.accentColor)
            Text(localization.localized("compare_documents"))
                .font(.headline)

            Spacer()

            HStack(spacing: 10) {
                summaryBadge("+\(added) \(localization.localized("added_label"))", color: Color(hex: "#2ea043"))
                summaryBadge("-\(removed) \(localization.localized("removed_label"))", color: Color(hex: "#f85149"))
                summaryBadge("~\(modified) \(localization.localized("modified_label"))", color: Color(hex: "#d29922"))
            }

            Toggle(localization.localized("only_changes"), isOn: $showOnlyChanges)
                .toggleStyle(CheckboxToggleStyle())
                .font(.system(size: 11.5))

            ModalCloseButton {
                documentManager.isDocumentComparePresented = false
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(theme.tabBarBgSwiftUIColor)
    }

    private func summaryBadge(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundColor(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(color.opacity(0.14))
            .cornerRadius(4)
    }

    private var documentSelectorBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Text(localization.localized("left_document") + ":")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(.secondary)
                documentMenuButton(
                    title: leftDocument.title,
                    selectedID: leftDocument.id
                ) { chosenID in
                    documentManager.compareLeftDocumentID = chosenID
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                let currentLeft = leftDocument.id
                let currentRight = rightDocument.id
                documentManager.compareLeftDocumentID = currentRight
                documentManager.compareRightDocumentID = currentLeft
            } label: {
                CompatSymbol("arrow.triangle.2.circlepath", size: 12, weight: .medium)
                    .padding(4)
            }
            .buttonStyle(BorderlessButtonStyle())
            .compatHelp(localization.localized("swap_sides"))

            HStack(spacing: 6) {
                Text(localization.localized("right_document") + ":")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(.secondary)
                documentMenuButton(
                    title: rightDocument.title,
                    selectedID: rightDocument.id
                ) { chosenID in
                    documentManager.compareRightDocumentID = chosenID
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(theme.tabBarBgSwiftUIColor.opacity(0.6))
    }

    private func documentMenuButton(
        title: String,
        selectedID: UUID?,
        onSelect: @escaping (UUID) -> Void
    ) -> some View {
        CompatMenuButton(items: {
            documentManager.documents.map { doc in
                .action(title: doc.title, checked: doc.id == selectedID) {
                    onSelect(doc.id)
                }
            }
        }) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
                    .truncationMode(.middle)
                CompatSymbol("chevron.down", size: 9, weight: .semibold)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(theme.backgroundSwiftUIColor)
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .stroke(theme.borderSwiftUIColor, lineWidth: 1)
            )
            .cornerRadius(5)
        }
    }

    @ViewBuilder
    private func diffListSection(rows: [DiffRow]) -> some View {
        if rows.isEmpty {
            VStack(spacing: 8) {
                CompatSymbol("checkmark.circle", size: 28)
                    .foregroundColor(Color(hex: "#2ea043"))
                Text(localization.localized("no_differences_found"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView([.vertical]) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(rows) { row in
                        diffRowView(row)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func diffRowView(_ row: DiffRow) -> some View {
        let leftBg = sideColor(kind: row.kind, isLeft: true)
        let rightBg = sideColor(kind: row.kind, isLeft: false)

        return HStack(spacing: 0) {
            diffCell(
                lineNumber: row.leftLine,
                marker: row.kind == .deleted ? "-" : (row.kind == .modified ? "~" : " "),
                text: row.leftText,
                background: leftBg
            )

            Rectangle()
                .fill(theme.borderSwiftUIColor.opacity(0.6))
                .frame(width: 1)

            diffCell(
                lineNumber: row.rightLine,
                marker: row.kind == .inserted ? "+" : (row.kind == .modified ? "~" : " "),
                text: row.rightText,
                background: rightBg
            )
        }
    }

    private func diffCell(
        lineNumber: Int?,
        marker: String,
        text: String,
        background: Color
    ) -> some View {
        HStack(alignment: .top, spacing: 6) {
            Text(lineNumber.map { "\($0)" } ?? "")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.secondary)
                .frame(width: 38, alignment: .trailing)

            Text(marker)
                .font(.system(size: 11.5, weight: .bold, design: .monospaced))
                .foregroundColor(.secondary)
                .frame(width: 12, alignment: .center)

            Text(text.isEmpty ? " " : text)
                .font(.system(size: 12, design: .monospaced))
                .foregroundColor(theme.foregroundSwiftUIColor)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
        .background(background)
    }

    private func sideColor(kind: DiffLineKind, isLeft: Bool) -> Color {
        switch kind {
        case .unchanged:
            return Color.clear
        case .deleted:
            return isLeft ? Color(hex: "#f85149").opacity(0.18) : Color.clear
        case .inserted:
            return isLeft ? Color.clear : Color(hex: "#2ea043").opacity(0.18)
        case .modified:
            return Color(hex: "#d29922").opacity(0.16)
        }
    }
}
