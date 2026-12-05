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
import CPCRE2

public struct RegexMatchResult: Equatable {
    public let utf8Range: Range<Int>
    public let groups: [Range<Int>?]

    public init(utf8Range: Range<Int>, groups: [Range<Int>?]) {
        self.utf8Range = utf8Range
        self.groups = groups
    }
}

public enum PCRE2RegexError: LocalizedError, Equatable {
    case invalidPattern(message: String, offset: Int)
    case executionLimit(message: String)

    public var errorDescription: String? {
        switch self {
        case let .invalidPattern(message, offset):
            return "Regex error at offset \(offset): \(message)"
        case let .executionLimit(message):
            return "Regex limit error: \(message)"
        }
    }
}

public enum PCRE2RegexEngine {
    public static let defaultMatchLimit: UInt32 = 50_000
    public static let defaultDepthLimit: UInt32 = 250

    public static func findFirst(
        pattern: String,
        in text: String,
        matchCase: Bool = true,
        wholeWord: Bool = false,
        multiline: Bool = true,
        startByteOffset: Int = 0
    ) throws -> RegexMatchResult? {
        guard !pattern.isEmpty else { return nil }
        let effectivePattern = effectiveRegexPattern(pattern, wholeWord: wholeWord)
        let clampedStart = max(0, startByteOffset)

        return try effectivePattern.withCString { patPtr in
            let patLen = effectivePattern.utf8.count
            return try text.withCString { subPtr in
                let subLen = text.utf8.count
                guard clampedStart <= subLen else { return nil }

                var match = NpPcre2Match()
                var error = NpPcre2Error()
                let rc = np_pcre2_find_first(
                    patPtr,
                    patLen,
                    subPtr,
                    subLen,
                    clampedStart,
                    matchCase ? 1 : 0,
                    multiline ? 1 : 0,
                    defaultMatchLimit,
                    defaultDepthLimit,
                    &match,
                    &error
                )
                defer { np_pcre2_match_free(&match) }

                if rc == 0 {
                    return nil
                }
                if rc < 0 {
                    throw makeError(from: &error)
                }
                return convertMatch(match)
            }
        }
    }

    public static func findAll(
        pattern: String,
        in text: String,
        matchCase: Bool = true,
        wholeWord: Bool = false,
        multiline: Bool = true,
        maxMatches: Int = 100_000
    ) throws -> [RegexMatchResult] {
        guard !pattern.isEmpty else { return [] }
        let effectivePattern = effectiveRegexPattern(pattern, wholeWord: wholeWord)

        return try effectivePattern.withCString { patPtr in
            let patLen = effectivePattern.utf8.count
            return try text.withCString { subPtr in
                let subLen = text.utf8.count
                var rawMatches: UnsafeMutablePointer<NpPcre2Match>?
                var count = 0
                var error = NpPcre2Error()

                let rc = np_pcre2_find_all(
                    patPtr,
                    patLen,
                    subPtr,
                    subLen,
                    matchCase ? 1 : 0,
                    multiline ? 1 : 0,
                    defaultMatchLimit,
                    defaultDepthLimit,
                    max(1, maxMatches),
                    &rawMatches,
                    &count,
                    &error
                )
                defer { np_pcre2_matches_free(rawMatches, count) }

                if rc != 0 {
                    throw makeError(from: &error)
                }
                guard let ptr = rawMatches, count > 0 else { return [] }

                var results: [RegexMatchResult] = []
                results.reserveCapacity(count)
                for idx in 0..<count {
                    results.append(convertMatch(ptr[idx]))
                }
                return results
            }
        }
    }

    public static func findPrevious(
        pattern: String,
        in text: String,
        matchCase: Bool = true,
        wholeWord: Bool = false,
        beforeByteOffset: Int
    ) throws -> RegexMatchResult? {
        let allMatches = try findAll(
            pattern: pattern,
            in: text,
            matchCase: matchCase,
            wholeWord: wholeWord
        )
        return allMatches.last(where: { $0.utf8Range.upperBound <= beforeByteOffset })
    }

    public static func expandReplacement(
        template: String,
        in text: String,
        match: RegexMatchResult
    ) -> String {
        let utf8Bytes = Array(text.utf8)
        func groupString(_ index: Int) -> String {
            guard index >= 0, index < match.groups.count,
                  let range = match.groups[index],
                  range.lowerBound >= 0, range.upperBound <= utf8Bytes.count else {
                return ""
            }
            return String(bytes: utf8Bytes[range], encoding: .utf8) ?? ""
        }

        var output = ""
        var index = template.startIndex
        while index < template.endIndex {
            let ch = template[index]
            if ch == "$" {
                let nextIdx = template.index(after: index)
                if nextIdx < template.endIndex {
                    let next = template[nextIdx]
                    if next == "$" {
                        output.append("$")
                        index = template.index(after: nextIdx)
                        continue
                    } else if next == "{" {
                        if let closeIdx = template[nextIdx...].firstIndex(of: "}") {
                            let numStart = template.index(after: nextIdx)
                            if let grpNum = Int(template[numStart..<closeIdx]) {
                                output.append(groupString(grpNum))
                                index = template.index(after: closeIdx)
                                continue
                            }
                        }
                    } else if next.isASCII, next.isNumber {
                        var endNum = template.index(after: nextIdx)
                        while endNum < template.endIndex, template[endNum].isASCII, template[endNum].isNumber {
                            endNum = template.index(after: endNum)
                        }
                        if let grpNum = Int(template[nextIdx..<endNum]) {
                            output.append(groupString(grpNum))
                            index = endNum
                            continue
                        }
                    }
                }
            } else if ch == "\\" {
                let nextIdx = template.index(after: index)
                if nextIdx < template.endIndex {
                    let esc = template[nextIdx]
                    switch esc {
                    case "n":
                        output.append("\n")
                        index = template.index(after: nextIdx)
                        continue
                    case "r":
                        output.append("\r")
                        index = template.index(after: nextIdx)
                        continue
                    case "t":
                        output.append("\t")
                        index = template.index(after: nextIdx)
                        continue
                    case "\\", "$":
                        output.append(esc)
                        index = template.index(after: nextIdx)
                        continue
                    default:
                        break
                    }
                }
            }
            output.append(ch)
            index = template.index(after: index)
        }
        return output
    }

    public static func replaceAll(
        pattern: String,
        template: String,
        in text: String,
        matchCase: Bool = true,
        wholeWord: Bool = false
    ) throws -> (result: String, count: Int) {
        let matches = try findAll(
            pattern: pattern,
            in: text,
            matchCase: matchCase,
            wholeWord: wholeWord
        )
        guard !matches.isEmpty else { return (text, 0) }

        let utf8 = Array(text.utf8)
        var outBytes: [UInt8] = []
        outBytes.reserveCapacity(utf8.count)

        var cursor = 0
        for match in matches {
            let start = max(cursor, match.utf8Range.lowerBound)
            let end = min(utf8.count, match.utf8Range.upperBound)
            if start > cursor {
                outBytes.append(contentsOf: utf8[cursor..<start])
            }
            let replacement = expandReplacement(template: template, in: text, match: match)
            outBytes.append(contentsOf: replacement.utf8)
            cursor = max(cursor, end)
        }
        if cursor < utf8.count {
            outBytes.append(contentsOf: utf8[cursor..<utf8.count])
        }
        return (String(bytes: outBytes, encoding: .utf8) ?? text, matches.count)
    }

    private static func effectiveRegexPattern(_ pattern: String, wholeWord: Bool) -> String {
        wholeWord ? "\\b(?:\(pattern))\\b" : pattern
    }

    private static func convertMatch(_ raw: NpPcre2Match) -> RegexMatchResult {
        let range = Int(raw.start)..<Int(raw.end)
        var groups: [Range<Int>?] = []
        let count = Int(raw.group_count)
        groups.reserveCapacity(count)
        if let ptr = raw.groups {
            for idx in 0..<count {
                let span = ptr[idx]
                if span.matched != 0 {
                    groups.append(Int(span.start)..<Int(span.end))
                } else {
                    groups.append(nil)
                }
            }
        }
        return RegexMatchResult(utf8Range: range, groups: groups)
    }

    private static func makeError(from err: inout NpPcre2Error) -> PCRE2RegexError {
        let message = withUnsafePointer(to: &err.message) { ptr in
            ptr.withMemoryRebound(to: CChar.self, capacity: 256) { cPtr in
                String(cString: cPtr)
            }
        }
        if err.offset > 0 || err.code >= 100 {
            return .invalidPattern(message: message, offset: Int(err.offset))
        }
        return .executionLimit(message: message)
    }
}
