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
import Differ

public enum DiffLineKind: Equatable {
    case unchanged
    case inserted
    case deleted
    case modified
}

public struct DiffRow: Identifiable, Equatable {
    public let id: Int
    public let leftLine: Int?
    public let rightLine: Int?
    public let leftText: String
    public let rightText: String
    public let kind: DiffLineKind

    public init(
        id: Int,
        leftLine: Int?,
        rightLine: Int?,
        leftText: String,
        rightText: String,
        kind: DiffLineKind
    ) {
        self.id = id
        self.leftLine = leftLine
        self.rightLine = rightLine
        self.leftText = leftText
        self.rightText = rightText
        self.kind = kind
    }
}

public enum DocumentDiffService {
    public static func compare(left: String, right: String) -> [DiffRow] {
        let leftLines = splitNormalizedLines(left)
        let rightLines = splitNormalizedLines(right)
        let diff = leftLines.diff(rightLines)

        var deletedIndices = Set<Int>()
        var insertedIndices = Set<Int>()
        for element in diff {
            switch element {
            case let .delete(at: idx):
                deletedIndices.insert(idx)
            case let .insert(at: idx):
                insertedIndices.insert(idx)
            }
        }

        var rows: [DiffRow] = []
        var nextID = 0
        var li = 0
        var ri = 0

        func flushPending(deletes: [Int], inserts: [Int]) {
            let pairedCount = min(deletes.count, inserts.count)
            for idx in 0..<pairedCount {
                let delIdx = deletes[idx]
                let insIdx = inserts[idx]
                rows.append(DiffRow(
                    id: nextID,
                    leftLine: delIdx + 1,
                    rightLine: insIdx + 1,
                    leftText: leftLines[delIdx],
                    rightText: rightLines[insIdx],
                    kind: .modified
                ))
                nextID += 1
            }
            if deletes.count > pairedCount {
                for delIdx in deletes[pairedCount...] {
                    rows.append(DiffRow(
                        id: nextID,
                        leftLine: delIdx + 1,
                        rightLine: nil,
                        leftText: leftLines[delIdx],
                        rightText: "",
                        kind: .deleted
                    ))
                    nextID += 1
                }
            }
            if inserts.count > pairedCount {
                for insIdx in inserts[pairedCount...] {
                    rows.append(DiffRow(
                        id: nextID,
                        leftLine: nil,
                        rightLine: insIdx + 1,
                        leftText: "",
                        rightText: rightLines[insIdx],
                        kind: .inserted
                    ))
                    nextID += 1
                }
            }
        }

        while li < leftLines.count || ri < rightLines.count {
            var pendingDeletes: [Int] = []
            while li < leftLines.count && deletedIndices.contains(li) {
                pendingDeletes.append(li)
                li += 1
            }

            var pendingInserts: [Int] = []
            while ri < rightLines.count && insertedIndices.contains(ri) {
                pendingInserts.append(ri)
                ri += 1
            }

            if !pendingDeletes.isEmpty || !pendingInserts.isEmpty {
                flushPending(deletes: pendingDeletes, inserts: pendingInserts)
            }

            if li < leftLines.count && ri < rightLines.count && !deletedIndices.contains(li) && !insertedIndices.contains(ri) {
                rows.append(DiffRow(
                    id: nextID,
                    leftLine: li + 1,
                    rightLine: ri + 1,
                    leftText: leftLines[li],
                    rightText: rightLines[ri],
                    kind: .unchanged
                ))
                nextID += 1
                li += 1
                ri += 1
            }
        }

        return rows
    }

    private static func splitNormalizedLines(_ text: String) -> [String] {
        let normalized = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        return normalized.isEmpty ? [] : normalized.components(separatedBy: "\n")
    }
}
