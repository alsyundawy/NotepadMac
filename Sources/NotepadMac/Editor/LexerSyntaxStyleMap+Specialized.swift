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

import AppKit
import ScintillaCocoa

extension LexerSyntaxStyleMap {
    static let hexFamilyRules: [LexerStyleRule] = [
        LexerStyleRule([1, 2, 8], role: .keyword, bold: true),
        LexerStyleRule([3, 5, 10, 14, 17, 18], role: .error),
        LexerStyleRule([4, 6, 7, 9, 11], role: .preproc),
        LexerStyleRule([12], role: .number),
        LexerStyleRule([13], role: .identifier),
        LexerStyleRule([15], role: .comment, italic: true),
        LexerStyleRule([16], role: .added)
    ]

    // swiftlint:disable closure_body_length
    static let specializedRulesByLexer: [String: [LexerStyleRule]] = [
        "a68k": [
            LexerStyleRule([1, 17, 18], role: .comment, italic: true),
            LexerStyleRule([2, 3, 4], role: .number),
            LexerStyleRule([5, 13], role: .string),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7, 8], role: .keyword, bold: true),
            LexerStyleRule([9], role: .builtin),
            LexerStyleRule([10, 11, 15], role: .preproc),
            LexerStyleRule([12], role: .typeKeyword),
            LexerStyleRule([14], role: .identifier)
        ],
        "abaqus": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([7, 10], role: .keyword, bold: true),
            LexerStyleRule([11], role: .builtin)
        ],
        "apdl": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6, 8, 9, 10], role: .keyword, bold: true),
            LexerStyleRule([7], role: .typeKeyword),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([12], role: .builtin)
        ],
        "as": [
            LexerStyleRule([1, 11, 15], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 12, 16], role: .string),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5], role: .identifier),
            LexerStyleRule([6, 7, 14], role: .keyword, bold: true),
            LexerStyleRule([8], role: .builtin),
            LexerStyleRule([9, 10], role: .preproc),
            LexerStyleRule([13], role: .error)
        ],
        "ave": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 12, 13, 14, 15, 16], role: .keyword, bold: true),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([7], role: .typeKeyword),
            LexerStyleRule([8], role: .error),
            LexerStyleRule([9], role: .identifier),
            LexerStyleRule([10], role: .op)
        ],
        "baan": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .docComment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4, 10, 11, 12, 13, 14, 15, 16, 17], role: .keyword, bold: true),
            LexerStyleRule([5], role: .string),
            LexerStyleRule([6], role: .preproc),
            LexerStyleRule([7], role: .op),
            LexerStyleRule([8], role: .identifier),
            LexerStyleRule([9], role: .error),
            LexerStyleRule([18, 19, 21, 22, 23, 24], role: .typeKeyword),
            LexerStyleRule([20], role: .builtin)
        ],
        "bullant": fallbackCRules,
        "clarionnocase": [
            LexerStyleRule([1, 13], role: .typeKeyword),
            LexerStyleRule([2], role: .comment, italic: true),
            LexerStyleRule([3, 7], role: .string),
            LexerStyleRule([5, 6], role: .number),
            LexerStyleRule([8], role: .keyword, bold: true),
            LexerStyleRule([9, 14], role: .preproc),
            LexerStyleRule([10, 11], role: .builtin),
            LexerStyleRule([12], role: .identifier),
            LexerStyleRule([15, 16], role: .error)
        ],
        "cppnocase": fallbackCRules,
        "DMAP": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 4], role: .string),
            LexerStyleRule([5], role: .error),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .identifier),
            LexerStyleRule([8, 9, 10], role: .keyword, bold: true)
        ],
        "DMIS": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .string),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4, 5, 6], role: .keyword, bold: true),
            LexerStyleRule([7, 8], role: .error),
            LexerStyleRule([9], role: .typeKeyword)
        ],
        "edifact": [
            LexerStyleRule([1, 2, 6, 7], role: .keyword, bold: true),
            LexerStyleRule([3, 4], role: .op),
            LexerStyleRule([8], role: .error)
        ],
        "eiffelkw": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3], role: .keyword, bold: true),
            LexerStyleRule([4, 5], role: .string),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .identifier),
            LexerStyleRule([8], role: .error)
        ],
        "escript": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .docComment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 10, 11], role: .keyword, bold: true),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([7, 9], role: .op),
            LexerStyleRule([8], role: .identifier)
        ],
        "escseq": [
            LexerStyleRule([1, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19], role: .comment),
            LexerStyleRule([2, 18, 20, 21, 22, 23, 24, 25, 26, 47, 56, 65, 74, 83], role: .deleted),
            LexerStyleRule([3, 27, 28, 29, 30, 40, 41, 42, 43, 44, 48, 57, 66, 75, 84], role: .added),
            LexerStyleRule([4, 45, 46, 49, 50, 51, 52, 53, 58, 67, 76, 85], role: .changed),
            LexerStyleRule([5, 7, 54, 55, 59, 60, 61, 62, 63, 72, 73, 77, 78, 79, 80, 81], role: .builtin),
            LexerStyleRule([6, 64, 68, 69, 70, 71, 87], role: .preproc),
            LexerStyleRule([8, 82, 86, 88, 89, 90], role: .identifier)
        ],
        "flagship": [
            LexerStyleRule([1, 2, 23], role: .comment, italic: true),
            LexerStyleRule([3, 4, 5, 22], role: .docComment, italic: true),
            LexerStyleRule([6, 17, 20, 31], role: .error),
            LexerStyleRule([7, 8, 9, 10, 19, 24, 25], role: .keyword, bold: true),
            LexerStyleRule([11, 26], role: .number),
            LexerStyleRule([12, 27], role: .string),
            LexerStyleRule([13, 28], role: .preproc),
            LexerStyleRule([14, 29], role: .op),
            LexerStyleRule([15, 30], role: .identifier),
            LexerStyleRule([16, 18], role: .typeKeyword)
        ],
        "gap": [
            LexerStyleRule([1], role: .identifier),
            LexerStyleRule([2, 3, 4, 5], role: .keyword, bold: true),
            LexerStyleRule([6, 7], role: .string),
            LexerStyleRule([8], role: .op),
            LexerStyleRule([9], role: .comment, italic: true),
            LexerStyleRule([10], role: .number),
            LexerStyleRule([11], role: .error)
        ],
        "gui4cli": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 4], role: .identifier),
            LexerStyleRule([5], role: .typeKeyword),
            LexerStyleRule([6, 7], role: .keyword, bold: true),
            LexerStyleRule([8], role: .string),
            LexerStyleRule([9], role: .op)
        ],
        "hollywood": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 14], role: .number),
            LexerStyleRule([4], role: .keyword, bold: true),
            LexerStyleRule([5, 6, 7], role: .builtin),
            LexerStyleRule([8, 9], role: .string),
            LexerStyleRule([10], role: .preproc),
            LexerStyleRule([11], role: .op),
            LexerStyleRule([12], role: .identifier),
            LexerStyleRule([13], role: .typeKeyword)
        ],
        "indent": [
            LexerStyleRule([0], role: .identifier)
        ],
        "kvirc": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 11, 12], role: .string),
            LexerStyleRule([4, 5, 6], role: .keyword, bold: true),
            LexerStyleRule([7], role: .builtin),
            LexerStyleRule([8], role: .identifier),
            LexerStyleRule([9], role: .number),
            LexerStyleRule([10], role: .op)
        ],
        "lot": [
            LexerStyleRule([1], role: .preproc),
            LexerStyleRule([2, 3], role: .changed),
            LexerStyleRule([4], role: .added),
            LexerStyleRule([5], role: .deleted),
            LexerStyleRule([6], role: .error)
        ],
        "lout": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 4, 5, 6], role: .keyword, bold: true),
            LexerStyleRule([7], role: .string),
            LexerStyleRule([8], role: .op),
            LexerStyleRule([9], role: .identifier),
            LexerStyleRule([10], role: .error)
        ],
        "magiksf": [
            LexerStyleRule([1, 16], role: .comment, italic: true),
            LexerStyleRule([2, 3], role: .string),
            LexerStyleRule([5], role: .identifier),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7, 13], role: .keyword, bold: true),
            LexerStyleRule([8, 15], role: .typeKeyword),
            LexerStyleRule([9, 10, 11, 14], role: .preproc),
            LexerStyleRule([12], role: .error)
        ],
        "maxima": [
            LexerStyleRule([1], role: .preproc),
            LexerStyleRule([2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7], role: .error)
        ],
        "metapost": [
            LexerStyleRule([1], role: .preproc),
            LexerStyleRule([2, 3], role: .op),
            LexerStyleRule([4], role: .keyword, bold: true),
            LexerStyleRule([5], role: .string),
            LexerStyleRule([6], role: .typeKeyword)
        ],
        "mmixal": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .typeKeyword),
            LexerStyleRule([3, 4, 5, 7], role: .keyword, bold: true),
            LexerStyleRule([6], role: .error),
            LexerStyleRule([8, 10, 16], role: .identifier),
            LexerStyleRule([9, 14], role: .number),
            LexerStyleRule([11, 12], role: .string),
            LexerStyleRule([13], role: .builtin),
            LexerStyleRule([15], role: .op),
            LexerStyleRule([17], role: .preproc)
        ],
        "nimrod": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 4, 6, 7], role: .string),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([15], role: .docComment, italic: true)
        ],
        "opal": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .keyword, bold: true),
            LexerStyleRule([5], role: .typeKeyword),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([7], role: .op),
            LexerStyleRule([8], role: .builtin)
        ],
        "oscript": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .docComment, italic: true),
            LexerStyleRule([4], role: .preproc),
            LexerStyleRule([5], role: .number),
            LexerStyleRule([6, 7], role: .string),
            LexerStyleRule([8, 14, 16, 17], role: .typeKeyword),
            LexerStyleRule([9, 10], role: .identifier),
            LexerStyleRule([11, 13], role: .keyword, bold: true),
            LexerStyleRule([12], role: .op),
            LexerStyleRule([15, 18], role: .builtin)
        ],
        "phpscript": hypertextFamilyRules,
        "PL/M": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .string),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .identifier),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6], role: .preproc),
            LexerStyleRule([7], role: .keyword, bold: true)
        ],
        "powerbasic": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3], role: .keyword, bold: true),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .preproc),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .identifier),
            LexerStyleRule([8, 13, 14], role: .typeKeyword)
        ],
        "powerpro": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4, 5, 6, 7], role: .keyword, bold: true),
            LexerStyleRule([8, 9, 14, 15], role: .string),
            LexerStyleRule([10], role: .preproc),
            LexerStyleRule([11], role: .op),
            LexerStyleRule([12], role: .identifier),
            LexerStyleRule([13], role: .error),
            LexerStyleRule([16], role: .builtin)
        ],
        "scriptol": [
            LexerStyleRule([2, 4, 5], role: .comment, italic: true),
            LexerStyleRule([3], role: .preproc),
            LexerStyleRule([6], role: .number),
            LexerStyleRule([7, 8, 13], role: .string),
            LexerStyleRule([9], role: .error),
            LexerStyleRule([10], role: .keyword, bold: true),
            LexerStyleRule([11], role: .op),
            LexerStyleRule([12], role: .identifier),
            LexerStyleRule([14], role: .typeKeyword)
        ],
        "sinex": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 3], role: .keyword, bold: true),
            LexerStyleRule([4], role: .typeKeyword),
            LexerStyleRule([5], role: .number)
        ],
        "sorcins": [
            LexerStyleRule([1], role: .keyword, bold: true),
            LexerStyleRule([2], role: .builtin),
            LexerStyleRule([3], role: .comment, italic: true),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .error),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7], role: .op),
            LexerStyleRule([8], role: .number),
            LexerStyleRule([9], role: .typeKeyword)
        ],
        "specman": [
            LexerStyleRule([1, 13, 14], role: .builtin),
            LexerStyleRule([2, 3], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 7, 8], role: .keyword, bold: true),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([12], role: .error),
            LexerStyleRule([19], role: .typeKeyword)
        ],
        "srec": hexFamilyRules,
        "TACL": fallbackCRules,
        "tads3": [
            LexerStyleRule([1], role: .docComment, italic: true),
            LexerStyleRule([2, 12], role: .preproc),
            LexerStyleRule([3, 4], role: .comment, italic: true),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6], role: .keyword, bold: true),
            LexerStyleRule([7], role: .number),
            LexerStyleRule([8], role: .identifier),
            LexerStyleRule([9, 10, 11, 16], role: .string),
            LexerStyleRule([13, 14, 17, 18, 19], role: .typeKeyword),
            LexerStyleRule([15, 20], role: .builtin)
        ],
        "TAL": fallbackCRules,
        "tcmd": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 4], role: .keyword, bold: true),
            LexerStyleRule([3, 10], role: .typeKeyword),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7], role: .op),
            LexerStyleRule([8, 9], role: .preproc)
        ],
        "tehex": hexFamilyRules,
        "x12": [
            LexerStyleRule([1], role: .error),
            LexerStyleRule([2, 3, 4, 5], role: .keyword, bold: true),
            LexerStyleRule([6], role: .preproc),
            LexerStyleRule([7, 8], role: .op)
        ]
    ]
    // swiftlint:enable closure_body_length
}
