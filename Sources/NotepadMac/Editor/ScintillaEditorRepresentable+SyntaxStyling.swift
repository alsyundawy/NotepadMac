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

public enum SyntaxStyleRole {
    case comment
    case docComment
    case keyword
    case typeKeyword
    case builtin
    case string
    case number
    case op
    case identifier
    case preproc
    case error
    case added
    case deleted
    case changed
}

public struct LexerStyleRule {
    public let slots: [Int]
    public let role: SyntaxStyleRole
    public let bold: Bool
    public let italic: Bool
    public let underline: Bool
    public let eolFilled: Bool

    public init(
        _ slots: [Int],
        role: SyntaxStyleRole,
        bold: Bool = false,
        italic: Bool = false,
        underline: Bool = false,
        eolFilled: Bool = false
    ) {
        self.slots = slots
        self.role = role
        self.bold = bold
        self.italic = italic
        self.underline = underline
        self.eolFilled = eolFilled
    }
}

public enum LexerSyntaxStyleMap {
    /// Returns Lexilla 5.6.0 style slot mappings aligned to `SciLexer.h` for a canonical lexer ID.
    public static func rules(forLexerID lexerID: String) -> [LexerStyleRule] {
        if let exact = explicitRulesByLexer[lexerID] ?? specializedRulesByLexer[lexerID] {
            return exact
        }
        return fallbackCRules
    }

    /// True if `lexerID` has an explicit mapping (or intentionally needs none such as `"null"`).
    public static func hasExplicitMapping(forLexerID lexerID: String) -> Bool {
        lexerID == "null"
            || explicitRulesByLexer[lexerID] != nil
            || specializedRulesByLexer[lexerID] != nil
    }

    static let fallbackCRules: [LexerStyleRule] = [
        LexerStyleRule([1, 2, 23], role: .comment, italic: true),
        LexerStyleRule([3, 15, 17, 24], role: .docComment, italic: true),
        LexerStyleRule([4], role: .number),
        LexerStyleRule([5], role: .keyword, bold: true),
        LexerStyleRule([6, 7, 13, 20, 21, 22, 27], role: .string),
        LexerStyleRule([8, 25], role: .number),
        LexerStyleRule([9], role: .preproc),
        LexerStyleRule([10], role: .op),
        LexerStyleRule([11], role: .identifier),
        LexerStyleRule([12, 18], role: .error),
        LexerStyleRule([14], role: .builtin),
        LexerStyleRule([16, 19, 26], role: .typeKeyword)
    ]

    // swiftlint:disable closure_body_length
    private static let explicitRulesByLexer: [String: [LexerStyleRule]] = [
        "cpp": fallbackCRules,
        "cppnocase": fallbackCRules,
        "javascript": fallbackCRules,
        "d": [
            LexerStyleRule([1, 2, 4], role: .comment, italic: true),
            LexerStyleRule([3, 15, 16], role: .docComment, italic: true),
            LexerStyleRule([5], role: .number),
            LexerStyleRule([6, 7], role: .keyword, bold: true),
            LexerStyleRule([8, 9, 20, 21, 22], role: .typeKeyword),
            LexerStyleRule([10, 12, 18, 19], role: .string),
            LexerStyleRule([11, 17], role: .error),
            LexerStyleRule([13], role: .op),
            LexerStyleRule([14], role: .identifier)
        ],
        "coffeescript": [
            LexerStyleRule([1, 2, 22, 24], role: .comment, italic: true),
            LexerStyleRule([3, 15, 17], role: .docComment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([6, 7, 13, 20, 21], role: .string),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11, 25], role: .identifier),
            LexerStyleRule([12, 18], role: .error),
            LexerStyleRule([14, 23], role: .builtin),
            LexerStyleRule([16, 19], role: .typeKeyword)
        ],
        "python": [
            LexerStyleRule([1, 12], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 4, 6, 7, 16, 17, 18, 19], role: .string),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([8, 9], role: .builtin, bold: true),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11, 20], role: .identifier),
            LexerStyleRule([13], role: .error),
            LexerStyleRule([14], role: .typeKeyword),
            LexerStyleRule([15], role: .preproc)
        ],
        "gdscript": [
            LexerStyleRule([1, 12], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 4, 6, 7], role: .string),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([8, 9], role: .builtin, bold: true),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([13], role: .error),
            LexerStyleRule([14, 16], role: .typeKeyword),
            LexerStyleRule([15], role: .preproc)
        ],
        "rust": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 4], role: .docComment, italic: true),
            LexerStyleRule([5], role: .number),
            LexerStyleRule([6, 8, 9], role: .keyword, bold: true),
            LexerStyleRule([7, 10, 11, 12], role: .typeKeyword),
            LexerStyleRule([13, 14, 15, 21, 22, 23, 24, 25], role: .string),
            LexerStyleRule([16], role: .op),
            LexerStyleRule([17], role: .identifier),
            LexerStyleRule([18], role: .preproc, italic: true),
            LexerStyleRule([19], role: .builtin, bold: true),
            LexerStyleRule([20], role: .error)
        ],
        "zig": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 3], role: .docComment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6, 7, 8, 17], role: .string),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([10], role: .identifier),
            LexerStyleRule([11, 12], role: .builtin),
            LexerStyleRule([13, 14, 15], role: .keyword, bold: true),
            LexerStyleRule([16], role: .typeKeyword),
            LexerStyleRule([18], role: .error)
        ],
        "dart": [
            LexerStyleRule([1, 3], role: .comment, italic: true),
            LexerStyleRule([2, 4], role: .docComment, italic: true),
            LexerStyleRule([5, 6, 7, 8, 9, 10, 11, 12, 15], role: .string),
            LexerStyleRule([13, 22], role: .preproc),
            LexerStyleRule([14, 18, 21], role: .identifier),
            LexerStyleRule([16, 17, 19], role: .op),
            LexerStyleRule([20], role: .number),
            LexerStyleRule([23, 24, 25], role: .keyword, bold: true),
            LexerStyleRule([26], role: .typeKeyword),
            LexerStyleRule([27], role: .error)
        ],
        "lua": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .docComment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([6, 7, 8], role: .string),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([12], role: .error),
            LexerStyleRule([13, 15, 16, 17, 18, 19], role: .builtin),
            LexerStyleRule([14, 20], role: .typeKeyword)
        ],
        "bash": [
            LexerStyleRule([1], role: .error),
            LexerStyleRule([2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .keyword, bold: true),
            LexerStyleRule([5, 6, 12, 13], role: .string),
            LexerStyleRule([7], role: .op),
            LexerStyleRule([8], role: .identifier),
            LexerStyleRule([9, 10], role: .preproc),
            LexerStyleRule([11], role: .builtin)
        ],
        "powershell": [
            LexerStyleRule([1, 13], role: .comment, italic: true),
            LexerStyleRule([16], role: .docComment, italic: true),
            LexerStyleRule([2, 3, 14, 15], role: .string),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .preproc),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .identifier),
            LexerStyleRule([8], role: .keyword, bold: true),
            LexerStyleRule([9, 10, 11, 12], role: .builtin)
        ],
        "batch": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .keyword, bold: true),
            LexerStyleRule([3, 8], role: .preproc),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5], role: .builtin),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7], role: .op)
        ],
        "hypertext": hypertextFamilyRules,
        "xml": hypertextFamilyRules,
        "phpscript": hypertextFamilyRules,
        "css": [
            LexerStyleRule([1, 22], role: .keyword, bold: true),
            LexerStyleRule([2, 10, 16], role: .typeKeyword),
            LexerStyleRule([3, 18, 20, 21], role: .preproc),
            LexerStyleRule([4, 7], role: .error),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6, 15, 17, 19], role: .builtin),
            LexerStyleRule([8, 23], role: .number),
            LexerStyleRule([9], role: .comment, italic: true),
            LexerStyleRule([11], role: .preproc, bold: true),
            LexerStyleRule([12], role: .preproc),
            LexerStyleRule([13, 14], role: .string)
        ],
        "json": [
            LexerStyleRule([1], role: .number),
            LexerStyleRule([2], role: .string),
            LexerStyleRule([3, 13], role: .error),
            LexerStyleRule([4], role: .typeKeyword, bold: true),
            LexerStyleRule([5], role: .preproc),
            LexerStyleRule([6, 7], role: .comment, italic: true),
            LexerStyleRule([8], role: .op),
            LexerStyleRule([9, 10], role: .builtin, underline: true),
            LexerStyleRule([11, 12], role: .keyword, bold: true)
        ],
        "yaml": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .typeKeyword, bold: true),
            LexerStyleRule([3], role: .keyword, bold: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .preproc),
            LexerStyleRule([6], role: .builtin, bold: true),
            LexerStyleRule([7], role: .string),
            LexerStyleRule([8], role: .error),
            LexerStyleRule([9], role: .op)
        ],
        "toml": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .identifier),
            LexerStyleRule([3], role: .keyword, bold: true),
            LexerStyleRule([4, 14], role: .number),
            LexerStyleRule([5], role: .preproc, bold: true),
            LexerStyleRule([6], role: .typeKeyword),
            LexerStyleRule([7, 15], role: .error),
            LexerStyleRule([8], role: .op),
            LexerStyleRule([9, 10, 11, 12], role: .string),
            LexerStyleRule([13], role: .preproc)
        ],
        "markdown": [
            LexerStyleRule([1, 12, 17], role: .comment),
            LexerStyleRule([2, 3], role: .keyword, bold: true),
            LexerStyleRule([4, 5], role: .identifier, italic: true),
            LexerStyleRule([6, 7, 8, 9, 10, 11], role: .keyword, bold: true, eolFilled: true),
            LexerStyleRule([13, 14, 16, 22, 24], role: .preproc),
            LexerStyleRule([15, 23], role: .docComment, italic: true),
            LexerStyleRule([18], role: .builtin, underline: true),
            LexerStyleRule([19, 20, 21], role: .string)
        ],
        "asciidoc": [
            LexerStyleRule([1, 2], role: .keyword, bold: true),
            LexerStyleRule([3, 4], role: .identifier, italic: true),
            LexerStyleRule([5, 6, 7, 8, 9, 10], role: .keyword, bold: true, eolFilled: true),
            LexerStyleRule([11, 12, 21, 23], role: .preproc),
            LexerStyleRule([13], role: .docComment, italic: true),
            LexerStyleRule([14], role: .builtin, underline: true),
            LexerStyleRule([15, 16, 19, 20, 22], role: .string),
            LexerStyleRule([17, 18], role: .comment, italic: true)
        ],
        "diff": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 3], role: .keyword, bold: true),
            LexerStyleRule([4], role: .preproc, bold: true),
            LexerStyleRule([5, 9, 11], role: .deleted, eolFilled: true),
            LexerStyleRule([6, 8, 10], role: .added, eolFilled: true),
            LexerStyleRule([7], role: .changed, eolFilled: true)
        ],
        "makefile": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .preproc),
            LexerStyleRule([3], role: .typeKeyword),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([9], role: .error)
        ],
        "cmake": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 3, 4, 13], role: .string),
            LexerStyleRule([5, 9, 10, 11, 12], role: .keyword, bold: true),
            LexerStyleRule([6, 8], role: .typeKeyword),
            LexerStyleRule([7], role: .preproc),
            LexerStyleRule([14], role: .number)
        ],
        "props": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .keyword, bold: true),
            LexerStyleRule([3], role: .op),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .typeKeyword)
        ],
        "sql": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 13, 15, 17], role: .docComment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 8, 9], role: .keyword, bold: true),
            LexerStyleRule([6, 7], role: .string),
            LexerStyleRule([10, 24], role: .op),
            LexerStyleRule([11, 23], role: .identifier),
            LexerStyleRule([16, 19, 20, 21, 22], role: .typeKeyword),
            LexerStyleRule([18], role: .error)
        ],
        "mssql": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6, 8, 16], role: .identifier),
            LexerStyleRule([7, 12], role: .preproc),
            LexerStyleRule([9], role: .keyword, bold: true),
            LexerStyleRule([10, 11, 15], role: .typeKeyword),
            LexerStyleRule([13, 14], role: .builtin)
        ],
        "mysql": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 4, 5, 22], role: .preproc),
            LexerStyleRule([6], role: .number),
            LexerStyleRule([7, 8, 10, 21], role: .keyword, bold: true),
            LexerStyleRule([9, 18, 19, 20], role: .typeKeyword),
            LexerStyleRule([11, 12, 13], role: .string),
            LexerStyleRule([14], role: .op),
            LexerStyleRule([15], role: .builtin),
            LexerStyleRule([16, 17], role: .identifier)
        ],
        "ruby": [
            LexerStyleRule([1], role: .error),
            LexerStyleRule([2, 3], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([6, 7, 12, 18, 20, 21, 22, 23, 24, 25, 26, 27, 28, 41, 42, 43, 44], role: .string),
            LexerStyleRule([8, 9, 15], role: .typeKeyword, bold: true),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11, 29], role: .identifier),
            LexerStyleRule([13, 14, 16, 17, 19, 30, 31, 40, 45], role: .preproc)
        ],
        "perl": [
            LexerStyleRule([1], role: .error),
            LexerStyleRule([2, 3, 21, 31], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .keyword, bold: true),
            LexerStyleRule([6, 7, 19, 20, 22, 23, 24, 25, 26, 27, 28, 29, 30], role: .string),
            LexerStyleRule([8, 10], role: .op),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([12, 13, 14, 15, 16, 40, 41, 42, 43], role: .typeKeyword),
            LexerStyleRule([17, 18], role: .builtin)
        ],
        "r": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .keyword, bold: true),
            LexerStyleRule([3, 4], role: .builtin),
            LexerStyleRule([5], role: .number),
            LexerStyleRule([6, 7, 12, 13, 14], role: .string),
            LexerStyleRule([8, 10, 11], role: .op),
            LexerStyleRule([9], role: .identifier),
            LexerStyleRule([15], role: .preproc)
        ],
        "raku": [
            LexerStyleRule([1], role: .error),
            LexerStyleRule([2, 3, 4], role: .comment, italic: true),
            LexerStyleRule([5, 6, 7, 8, 9, 10, 11], role: .string),
            LexerStyleRule([12, 13, 14, 15, 17], role: .preproc),
            LexerStyleRule([16], role: .number),
            LexerStyleRule([18], role: .op),
            LexerStyleRule([19], role: .keyword, bold: true),
            LexerStyleRule([20], role: .builtin),
            LexerStyleRule([21], role: .identifier),
            LexerStyleRule([22, 23, 24, 25, 26, 27, 28], role: .typeKeyword)
        ],
        "nim": [
            LexerStyleRule([1, 3], role: .comment, italic: true),
            LexerStyleRule([2, 4], role: .docComment, italic: true),
            LexerStyleRule([5], role: .number),
            LexerStyleRule([6, 7, 9, 10, 11], role: .string),
            LexerStyleRule([8], role: .keyword, bold: true),
            LexerStyleRule([12], role: .builtin, bold: true),
            LexerStyleRule([13, 14], role: .error),
            LexerStyleRule([15], role: .op),
            LexerStyleRule([16], role: .identifier)
        ],
        "nix": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 4], role: .string),
            LexerStyleRule([5, 10, 11], role: .preproc),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7, 8], role: .op),
            LexerStyleRule([9], role: .number),
            LexerStyleRule([12, 13, 14, 15], role: .keyword, bold: true),
            LexerStyleRule([16], role: .error)
        ],
        "haskell": haskellRules,
        "literatehaskell": haskellRules,
        "julia": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 5, 20], role: .keyword, bold: true),
            LexerStyleRule([4, 18, 21], role: .typeKeyword),
            LexerStyleRule([6, 10, 13, 15, 16, 17], role: .string),
            LexerStyleRule([7, 8], role: .op),
            LexerStyleRule([9], role: .identifier),
            LexerStyleRule([11, 12], role: .preproc),
            LexerStyleRule([14], role: .docComment, italic: true),
            LexerStyleRule([19], role: .error)
        ],
        "erlang": [
            LexerStyleRule([1, 14, 15, 16, 17], role: .comment, italic: true),
            LexerStyleRule([2], role: .identifier),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .keyword, bold: true),
            LexerStyleRule([5, 9], role: .string),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7, 8, 18, 22], role: .builtin),
            LexerStyleRule([10, 11, 12, 13, 19, 20, 21, 23, 24], role: .preproc),
            LexerStyleRule([31], role: .error)
        ],
        "fsharp": [
            LexerStyleRule([1, 2, 3, 4, 5], role: .keyword, bold: true),
            LexerStyleRule([6, 7], role: .identifier),
            LexerStyleRule([8, 9], role: .comment, italic: true),
            LexerStyleRule([10, 11, 18, 19], role: .preproc),
            LexerStyleRule([12], role: .op),
            LexerStyleRule([13], role: .number),
            LexerStyleRule([14, 15, 16, 17], role: .string)
        ],
        "latex": [
            LexerStyleRule([1, 9], role: .keyword, bold: true),
            LexerStyleRule([2, 5, 11], role: .typeKeyword),
            LexerStyleRule([3, 6], role: .string),
            LexerStyleRule([4, 7], role: .comment, italic: true),
            LexerStyleRule([8], role: .builtin),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([12], role: .error)
        ],
        "tex": [
            LexerStyleRule([1, 2], role: .preproc),
            LexerStyleRule([3], role: .op),
            LexerStyleRule([4], role: .keyword, bold: true),
            LexerStyleRule([5], role: .comment, italic: true)
        ],
        "bib": [
            LexerStyleRule([1], role: .keyword, bold: true),
            LexerStyleRule([2], role: .error),
            LexerStyleRule([3], role: .preproc),
            LexerStyleRule([4], role: .typeKeyword),
            LexerStyleRule([5], role: .string),
            LexerStyleRule([6], role: .comment, italic: true)
        ],
        "lisp": [
            LexerStyleRule([1, 12], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 4], role: .keyword, bold: true),
            LexerStyleRule([5, 11], role: .preproc),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([8], role: .error),
            LexerStyleRule([9], role: .identifier),
            LexerStyleRule([10], role: .op)
        ],
        "matlab": matlabRules,
        "octave": matlabRules,
        "caml": smlCamlRules,
        "SML": smlCamlRules,
        "pascal": [
            LexerStyleRule([1], role: .identifier),
            LexerStyleRule([2, 3, 4], role: .comment, italic: true),
            LexerStyleRule([5, 6, 14], role: .preproc),
            LexerStyleRule([7, 8], role: .number),
            LexerStyleRule([9], role: .keyword, bold: true),
            LexerStyleRule([10, 12, 15], role: .string),
            LexerStyleRule([11], role: .error),
            LexerStyleRule([13], role: .op)
        ],
        "tcl": [
            LexerStyleRule([1, 2, 20, 21], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4, 5], role: .string),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .identifier),
            LexerStyleRule([8, 9, 10, 11], role: .preproc),
            LexerStyleRule([12, 13, 14, 15], role: .keyword, bold: true),
            LexerStyleRule([16, 17, 18, 19], role: .builtin)
        ],
        "verilog": [
            LexerStyleRule([1, 2, 3, 20], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 7], role: .keyword, bold: true),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([8, 21, 22, 23, 24], role: .typeKeyword),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([12], role: .error),
            LexerStyleRule([19], role: .builtin)
        ],
        "vhdl": [
            LexerStyleRule([1, 2, 15], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .string),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7], role: .error),
            LexerStyleRule([8, 9], role: .keyword, bold: true),
            LexerStyleRule([10, 12, 13], role: .typeKeyword),
            LexerStyleRule([11, 14], role: .builtin)
        ],
        "vb": vbRules,
        "vbscript": vbRules,
        "freebasic": vbRules,
        "purebasic": vbRules,
        "blitzbasic": vbRules,
        "ada": [
            LexerStyleRule([1], role: .keyword, bold: true),
            LexerStyleRule([2], role: .identifier),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5, 7], role: .string),
            LexerStyleRule([6, 8, 11], role: .error),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([10], role: .comment, italic: true)
        ],
        "asm": [
            LexerStyleRule([1, 11, 15], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3, 12, 16], role: .string),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5], role: .identifier),
            LexerStyleRule([6, 7, 14], role: .keyword, bold: true),
            LexerStyleRule([8], role: .typeKeyword),
            LexerStyleRule([9, 10], role: .preproc),
            LexerStyleRule([13], role: .error)
        ],
        "COBOL": [
            LexerStyleRule([1, 2, 3], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 16], role: .keyword, bold: true),
            LexerStyleRule([6, 7], role: .string),
            LexerStyleRule([8], role: .typeKeyword),
            LexerStyleRule([9], role: .preproc),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11], role: .identifier)
        ],
        "fortran": fortranRules,
        "f77": fortranRules,
        "conf": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 8], role: .number),
            LexerStyleRule([3], role: .identifier),
            LexerStyleRule([4, 9], role: .keyword, bold: true),
            LexerStyleRule([5], role: .typeKeyword),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([7], role: .op)
        ],
        "nncrontab": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 3, 4], role: .keyword, bold: true),
            LexerStyleRule([5, 6, 9], role: .preproc),
            LexerStyleRule([7], role: .number),
            LexerStyleRule([8], role: .string),
            LexerStyleRule([10], role: .identifier)
        ],
        "csound": [
            LexerStyleRule([1, 9], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3], role: .op),
            LexerStyleRule([4, 6], role: .keyword, bold: true),
            LexerStyleRule([5], role: .identifier),
            LexerStyleRule([7, 8], role: .preproc),
            LexerStyleRule([10, 11, 12, 13, 14], role: .typeKeyword),
            LexerStyleRule([15], role: .error)
        ],
        "eiffel": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .number),
            LexerStyleRule([3], role: .keyword, bold: true),
            LexerStyleRule([4, 5], role: .string),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .identifier),
            LexerStyleRule([8], role: .error)
        ],
        "forth": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .identifier),
            LexerStyleRule([4, 5], role: .keyword, bold: true),
            LexerStyleRule([6, 7, 8], role: .preproc),
            LexerStyleRule([9], role: .number),
            LexerStyleRule([10], role: .string),
            LexerStyleRule([11], role: .typeKeyword)
        ],
        "inno": [
            LexerStyleRule([1, 7], role: .comment, italic: true),
            LexerStyleRule([2, 8, 9], role: .keyword, bold: true),
            LexerStyleRule([3], role: .typeKeyword),
            LexerStyleRule([4], role: .preproc, bold: true),
            LexerStyleRule([5, 6], role: .preproc),
            LexerStyleRule([10, 11], role: .string),
            LexerStyleRule([12], role: .identifier)
        ],
        "nsis": [
            LexerStyleRule([1, 18], role: .comment, italic: true),
            LexerStyleRule([2, 3, 4, 13], role: .string),
            LexerStyleRule([5, 9, 10, 11, 12, 15, 16, 17], role: .keyword, bold: true),
            LexerStyleRule([6], role: .preproc),
            LexerStyleRule([7, 8], role: .typeKeyword),
            LexerStyleRule([14], role: .number)
        ],
        "po": [
            LexerStyleRule([1, 9, 10], role: .comment, italic: true),
            LexerStyleRule([2, 4, 6], role: .keyword, bold: true),
            LexerStyleRule([3, 5, 7], role: .string),
            LexerStyleRule([8, 11], role: .preproc),
            LexerStyleRule([12, 13, 14, 15], role: .error)
        ],
        "ps": [
            LexerStyleRule([1, 2, 3], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 7], role: .typeKeyword),
            LexerStyleRule([6], role: .keyword, bold: true),
            LexerStyleRule([8, 9, 10, 11], role: .preproc),
            LexerStyleRule([12, 13, 14], role: .string),
            LexerStyleRule([15], role: .error)
        ],
        "pov": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5], role: .identifier),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([7, 9], role: .error),
            LexerStyleRule([8], role: .preproc),
            LexerStyleRule([10, 11, 12, 13, 14], role: .keyword, bold: true)
        ],
        "registry": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2], role: .typeKeyword),
            LexerStyleRule([3, 10], role: .string),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 11], role: .preproc),
            LexerStyleRule([6, 9], role: .added, bold: true),
            LexerStyleRule([7], role: .deleted, bold: true),
            LexerStyleRule([8, 12], role: .op)
        ],
        "smalltalk": [
            LexerStyleRule([1, 15], role: .string),
            LexerStyleRule([2, 5], role: .number),
            LexerStyleRule([3], role: .comment, italic: true),
            LexerStyleRule([4, 12, 16], role: .preproc),
            LexerStyleRule([6, 7, 8, 9, 10, 11, 13], role: .keyword, bold: true),
            LexerStyleRule([14], role: .op)
        ],
        "txt2tags": [
            LexerStyleRule([1, 12, 17], role: .comment),
            LexerStyleRule([2, 3], role: .keyword, bold: true),
            LexerStyleRule([4, 5], role: .identifier, italic: true),
            LexerStyleRule([6, 7, 8, 9, 10, 11], role: .keyword, bold: true, eolFilled: true),
            LexerStyleRule([13, 14, 23, 24, 25], role: .preproc),
            LexerStyleRule([15], role: .docComment, italic: true),
            LexerStyleRule([18], role: .builtin, underline: true),
            LexerStyleRule([19, 20, 21], role: .string),
            LexerStyleRule([22], role: .comment, italic: true)
        ],
        "visualprolog": [
            LexerStyleRule([1, 2], role: .keyword, bold: true),
            LexerStyleRule([3], role: .preproc),
            LexerStyleRule([4, 5, 6], role: .comment, italic: true),
            LexerStyleRule([7, 18, 22], role: .error),
            LexerStyleRule([8, 9, 10], role: .identifier),
            LexerStyleRule([11], role: .number),
            LexerStyleRule([12], role: .op),
            LexerStyleRule([16, 17, 20, 24], role: .string),
            LexerStyleRule([23], role: .builtin)
        ],
        "errorlist": [
            LexerStyleRule([1, 2, 3, 4, 5, 6, 7, 8, 14, 20], role: .deleted),
            LexerStyleRule([9, 13, 19, 21, 22], role: .preproc),
            LexerStyleRule([10], role: .changed),
            LexerStyleRule([11], role: .added),
            LexerStyleRule([12], role: .deleted)
        ],
        "abl": [
            LexerStyleRule([1], role: .number),
            LexerStyleRule([2, 8, 9], role: .keyword, bold: true),
            LexerStyleRule([3, 4], role: .string),
            LexerStyleRule([5, 13, 14], role: .preproc),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .identifier),
            LexerStyleRule([10, 12], role: .comment, italic: true),
            LexerStyleRule([11], role: .docComment, bold: true)
        ],
        "asn1": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 4, 5], role: .identifier),
            LexerStyleRule([3], role: .string),
            LexerStyleRule([6, 7], role: .keyword, bold: true),
            LexerStyleRule([8], role: .preproc),
            LexerStyleRule([9], role: .typeKeyword),
            LexerStyleRule([10], role: .op)
        ],
        "asy": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .keyword, bold: true),
            LexerStyleRule([5, 6], role: .string),
            LexerStyleRule([7], role: .op),
            LexerStyleRule([8], role: .identifier),
            LexerStyleRule([9], role: .error),
            LexerStyleRule([10], role: .docComment, italic: true),
            LexerStyleRule([11], role: .typeKeyword)
        ],
        "au3": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4, 15], role: .builtin),
            LexerStyleRule([5, 12, 13], role: .keyword, bold: true),
            LexerStyleRule([6, 11], role: .preproc),
            LexerStyleRule([7, 10], role: .string),
            LexerStyleRule([8], role: .op),
            LexerStyleRule([9, 14], role: .identifier)
        ],
        "avs": [
            LexerStyleRule([1, 2, 3], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6, 13], role: .identifier),
            LexerStyleRule([7, 8], role: .string),
            LexerStyleRule([9], role: .keyword, bold: true),
            LexerStyleRule([10, 11, 12, 14], role: .builtin)
        ],
        "cil": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 4, 5], role: .keyword, bold: true),
            LexerStyleRule([6], role: .string),
            LexerStyleRule([7], role: .preproc),
            LexerStyleRule([8], role: .op),
            LexerStyleRule([9], role: .identifier),
            LexerStyleRule([10], role: .error)
        ],
        "clarion": [
            LexerStyleRule([1, 4], role: .identifier),
            LexerStyleRule([2], role: .comment, italic: true),
            LexerStyleRule([3, 7], role: .string),
            LexerStyleRule([5, 6], role: .number),
            LexerStyleRule([8, 10], role: .keyword, bold: true),
            LexerStyleRule([9, 13, 14], role: .preproc),
            LexerStyleRule([11], role: .builtin),
            LexerStyleRule([12], role: .typeKeyword),
            LexerStyleRule([15, 16], role: .error)
        ],
        "dataflex": [
            LexerStyleRule([1], role: .identifier),
            LexerStyleRule([2, 3, 5, 6], role: .preproc),
            LexerStyleRule([4], role: .comment, italic: true),
            LexerStyleRule([7, 8], role: .number),
            LexerStyleRule([9, 12], role: .keyword, bold: true),
            LexerStyleRule([10], role: .string),
            LexerStyleRule([11], role: .error),
            LexerStyleRule([13], role: .op),
            LexerStyleRule([14], role: .builtin)
        ],
        "ecl": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4, 7, 13, 14], role: .string),
            LexerStyleRule([5, 16, 19, 20, 21, 22], role: .keyword, bold: true),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([8, 9, 17], role: .preproc),
            LexerStyleRule([10, 12, 18], role: .error),
            LexerStyleRule([11], role: .identifier),
            LexerStyleRule([15, 23], role: .docComment, italic: true),
            LexerStyleRule([24], role: .added),
            LexerStyleRule([25], role: .deleted),
            LexerStyleRule([26, 27], role: .changed)
        ],
        "fcST": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3], role: .keyword, bold: true),
            LexerStyleRule([4], role: .typeKeyword),
            LexerStyleRule([5, 6], role: .builtin),
            LexerStyleRule([7, 8], role: .number),
            LexerStyleRule([9, 16, 18], role: .preproc),
            LexerStyleRule([10], role: .op),
            LexerStyleRule([11, 12, 13], role: .string),
            LexerStyleRule([14], role: .error),
            LexerStyleRule([15, 17], role: .identifier)
        ],
        "ihex": [
            LexerStyleRule([1, 2, 8], role: .keyword, bold: true),
            LexerStyleRule([3, 5, 10, 14, 17, 18], role: .error),
            LexerStyleRule([4, 6, 7, 9, 11], role: .preproc),
            LexerStyleRule([12], role: .number),
            LexerStyleRule([13], role: .identifier),
            LexerStyleRule([15], role: .comment, italic: true),
            LexerStyleRule([16], role: .added)
        ],
        "kix": [
            LexerStyleRule([1, 10], role: .comment, italic: true),
            LexerStyleRule([2, 3], role: .string),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5, 31], role: .identifier),
            LexerStyleRule([6], role: .preproc),
            LexerStyleRule([7], role: .keyword, bold: true),
            LexerStyleRule([8], role: .builtin),
            LexerStyleRule([9], role: .op)
        ],
        "modula": [
            LexerStyleRule([1], role: .comment, italic: true),
            LexerStyleRule([2, 3], role: .docComment, italic: true),
            LexerStyleRule([4, 5], role: .keyword, bold: true),
            LexerStyleRule([6, 7, 8], role: .number),
            LexerStyleRule([9, 10, 11, 12], role: .string),
            LexerStyleRule([13], role: .builtin),
            LexerStyleRule([14, 15], role: .preproc),
            LexerStyleRule([16], role: .op),
            LexerStyleRule([17], role: .error)
        ],
        "rebol": [
            LexerStyleRule([1, 2], role: .comment, italic: true),
            LexerStyleRule([3, 13, 14, 15, 16, 17, 18, 19], role: .preproc),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5, 6, 7], role: .string),
            LexerStyleRule([8, 9, 10, 11, 12], role: .number),
            LexerStyleRule([20], role: .identifier),
            LexerStyleRule([21, 22, 23, 24, 25, 26, 27, 28], role: .keyword, bold: true)
        ],
        "sas": [
            LexerStyleRule([1, 2, 3], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7], role: .string),
            LexerStyleRule([8], role: .typeKeyword),
            LexerStyleRule([9, 13, 15], role: .keyword, bold: true),
            LexerStyleRule([10, 11, 12, 14], role: .preproc)
        ],
        "spice": [
            LexerStyleRule([1], role: .identifier),
            LexerStyleRule([2, 3, 4], role: .keyword, bold: true),
            LexerStyleRule([5], role: .number),
            LexerStyleRule([6], role: .op),
            LexerStyleRule([7], role: .string),
            LexerStyleRule([8], role: .comment, italic: true)
        ],
        "stata": [
            LexerStyleRule([1, 2, 3], role: .comment, italic: true),
            LexerStyleRule([4], role: .number),
            LexerStyleRule([5], role: .op),
            LexerStyleRule([6], role: .identifier),
            LexerStyleRule([7], role: .string),
            LexerStyleRule([8], role: .typeKeyword),
            LexerStyleRule([9], role: .keyword, bold: true),
            LexerStyleRule([10, 11], role: .preproc)
        ],
        "troff": [
            LexerStyleRule([1, 2, 9], role: .keyword, bold: true),
            LexerStyleRule([3], role: .number),
            LexerStyleRule([4], role: .op),
            LexerStyleRule([5, 8], role: .string),
            LexerStyleRule([6, 7], role: .comment, italic: true),
            LexerStyleRule(Array(10...27), role: .preproc)
        ]
    ]
    // swiftlint:enable closure_body_length

    private static let fortranRules: [LexerStyleRule] = [
        LexerStyleRule([1], role: .comment, italic: true),
        LexerStyleRule([2], role: .number),
        LexerStyleRule([3, 4], role: .string),
        LexerStyleRule([5], role: .error),
        LexerStyleRule([6, 12], role: .op),
        LexerStyleRule([7], role: .identifier),
        LexerStyleRule([8], role: .keyword, bold: true),
        LexerStyleRule([9, 10], role: .builtin),
        LexerStyleRule([11, 13, 14], role: .preproc)
    ]

    static let hypertextFamilyRules: [LexerStyleRule] = [
        // HTML / XML core
        LexerStyleRule([1, 11, 12, 13, 22], role: .keyword, bold: true),
        LexerStyleRule([2, 26], role: .error),
        LexerStyleRule([3, 4, 18, 23, 27], role: .typeKeyword),
        LexerStyleRule([5], role: .number),
        LexerStyleRule([6, 7, 17, 19, 24, 25], role: .string),
        LexerStyleRule([8], role: .op),
        LexerStyleRule([9, 20, 29, 30], role: .comment, italic: true),
        LexerStyleRule([10, 15, 16, 28], role: .preproc),
        // Embedded JavaScript (slots 40..53 & ASP 55..68)
        LexerStyleRule([42, 43, 57, 58], role: .comment, italic: true),
        LexerStyleRule([44, 59], role: .docComment, italic: true),
        LexerStyleRule([45, 60], role: .number),
        LexerStyleRule([46, 61], role: .identifier),
        LexerStyleRule([47, 62], role: .keyword, bold: true),
        LexerStyleRule([48, 49, 53, 63, 64, 68], role: .string),
        LexerStyleRule([50, 65], role: .op),
        LexerStyleRule([51, 66], role: .error),
        LexerStyleRule([52, 67], role: .builtin),
        // Embedded PHP (slots 104, 118..127)
        LexerStyleRule([104, 123], role: .preproc),
        LexerStyleRule([119, 120, 126], role: .string),
        LexerStyleRule([121], role: .keyword, bold: true),
        LexerStyleRule([122], role: .number),
        LexerStyleRule([124, 125], role: .comment, italic: true),
        LexerStyleRule([127], role: .op)
    ]

    private static let haskellRules: [LexerStyleRule] = [
        LexerStyleRule([1], role: .identifier),
        LexerStyleRule([2, 9], role: .keyword, bold: true),
        LexerStyleRule([3], role: .number),
        LexerStyleRule([4, 5], role: .string),
        LexerStyleRule([6, 7, 8, 10, 12], role: .typeKeyword),
        LexerStyleRule([11, 20], role: .op),
        LexerStyleRule([13, 14, 15, 16, 21], role: .comment, italic: true),
        LexerStyleRule([17, 18, 22], role: .preproc),
        LexerStyleRule([19], role: .error)
    ]

    private static let matlabRules: [LexerStyleRule] = [
        LexerStyleRule([1], role: .comment, italic: true),
        LexerStyleRule([2], role: .preproc),
        LexerStyleRule([3], role: .number),
        LexerStyleRule([4], role: .keyword, bold: true),
        LexerStyleRule([5, 8], role: .string),
        LexerStyleRule([6], role: .op),
        LexerStyleRule([7], role: .identifier)
    ]

    private static let smlCamlRules: [LexerStyleRule] = [
        LexerStyleRule([1], role: .identifier),
        LexerStyleRule([2], role: .preproc),
        LexerStyleRule([3], role: .keyword, bold: true),
        LexerStyleRule([4, 5], role: .typeKeyword),
        LexerStyleRule([6, 8], role: .number),
        LexerStyleRule([7], role: .op),
        LexerStyleRule([9, 11], role: .string),
        LexerStyleRule([12, 13, 14, 15], role: .comment, italic: true)
    ]

    private static let vbRules: [LexerStyleRule] = [
        LexerStyleRule([1, 19, 20], role: .comment, italic: true),
        LexerStyleRule([2, 11, 17, 18], role: .number),
        LexerStyleRule([3, 10, 12], role: .keyword, bold: true),
        LexerStyleRule([4, 9, 14], role: .string),
        LexerStyleRule([5, 13], role: .preproc),
        LexerStyleRule([6], role: .op),
        LexerStyleRule([7], role: .identifier),
        LexerStyleRule([8, 15, 16], role: .error)
    ]
}

extension ScintillaEditorRepresentable {
    func applySyntaxHighlightTheme(
        view: ScintillaView,
        theme: Theme,
        language: LanguageDefinition
    ) {
        let palette = SyntaxPalette(theme: theme)
        let rules = LexerSyntaxStyleMap.rules(forLexerID: language.lexerID)

        for rule in rules {
            let foreColor = palette.colorRef(for: rule.role)
            for slot in rule.slots {
                view.message(SciMsg.styleSetFore, wParam: UInt(slot), lParam: foreColor)
                if rule.bold {
                    view.message(SciMsg.styleSetBold, wParam: UInt(slot), lParam: 1)
                }
                if rule.italic {
                    view.message(SciMsg.styleSetItalic, wParam: UInt(slot), lParam: 1)
                }
                if rule.underline {
                    view.message(SciMsg.styleSetUnderline, wParam: UInt(slot), lParam: 1)
                }
                if rule.eolFilled {
                    view.message(SciMsg.styleSetEolFilled, wParam: UInt(slot), lParam: 1)
                }
            }
        }

        let selBgColor = theme.selectionColor.scintillaColorRef
        view.message(SciMsg.styleSetFore, wParam: UInt(STYLE_BRACELIGHT), lParam: palette.keyword)
        view.message(SciMsg.styleSetBack, wParam: UInt(STYLE_BRACELIGHT), lParam: selBgColor)
        view.message(SciMsg.styleSetBold, wParam: UInt(STYLE_BRACELIGHT), lParam: 1)
        view.message(SciMsg.styleSetFore, wParam: UInt(STYLE_BRACEBAD), lParam: palette.deleted)
        view.message(SciMsg.styleSetBack, wParam: UInt(STYLE_BRACEBAD), lParam: selBgColor)
        view.message(SciMsg.styleSetBold, wParam: UInt(STYLE_BRACEBAD), lParam: 1)
    }
}

private struct SyntaxPalette {
    let comment: Int
    let docComment: Int
    let keyword: Int
    let typeKeyword: Int
    let builtin: Int
    let string: Int
    let number: Int
    let op: Int
    let identifier: Int
    let preproc: Int
    let error: Int
    let added: Int
    let deleted: Int
    let changed: Int

    init(theme: Theme) {
        self.comment = theme.commentColor.scintillaColorRef
        self.docComment = (
            theme.commentColor.blended(withFraction: 0.30, of: theme.identifierColor)
            ?? theme.commentColor
        ).scintillaColorRef
        self.keyword = theme.keywordColor.scintillaColorRef
        self.typeKeyword = theme.preprocessorColor.scintillaColorRef
        self.builtin = theme.caretColor.scintillaColorRef
        self.string = theme.stringColor.scintillaColorRef
        self.number = theme.numberColor.scintillaColorRef
        self.op = theme.operatorColor.scintillaColorRef
        self.identifier = theme.identifierColor.scintillaColorRef
        self.preproc = theme.preprocessorColor.scintillaColorRef
        self.error = theme.isDark
            ? NSColor(hex: "#FF6B6B").scintillaColorRef
            : NSColor(hex: "#CF222E").scintillaColorRef
        self.added = theme.isDark
            ? NSColor(hex: "#56D364").scintillaColorRef
            : NSColor(hex: "#1A7F37").scintillaColorRef
        self.deleted = theme.isDark
            ? NSColor(hex: "#FF7B72").scintillaColorRef
            : NSColor(hex: "#CF222E").scintillaColorRef
        self.changed = theme.numberColor.scintillaColorRef
    }

    func colorRef(for role: SyntaxStyleRole) -> Int {
        switch role {
        case .comment: return comment
        case .docComment: return docComment
        case .keyword: return keyword
        case .typeKeyword: return typeKeyword
        case .builtin: return builtin
        case .string: return string
        case .number: return number
        case .op: return op
        case .identifier: return identifier
        case .preproc: return preproc
        case .error: return error
        case .added: return added
        case .deleted: return deleted
        case .changed: return changed
        }
    }
}
