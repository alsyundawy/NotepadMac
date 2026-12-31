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
import Foundation

/// Single misspelled word with both UTF-16 coordinates and Scintilla UTF-8 byte offsets.
public struct MisspelledRange: Equatable, Hashable {
    public let word: String
    public let utf16Location: Int
    public let utf16Length: Int
    public let byteLocation: Int
    public let byteLength: Int

    public init(
        word: String,
        utf16Location: Int,
        utf16Length: Int,
        byteLocation: Int,
        byteLength: Int
    ) {
        self.word = word
        self.utf16Location = utf16Location
        self.utf16Length = utf16Length
        self.byteLocation = byteLocation
        self.byteLength = byteLength
    }
}

/// Native macOS spell checking service powered by AppKit `NSSpellChecker`.
public final class SpellCheckService {
    public static let shared = SpellCheckService(tag: 0, ownsTag: false)

    private static let maxScanBytes = 250_000
    private static let defaultMaxMatches = 500

    private let documentTag: Int
    private let ownsTag: Bool
    private var isClosed: Bool = false

    public convenience init() {
        self.init(tag: NSSpellChecker.uniqueSpellDocumentTag(), ownsTag: true)
    }

    private init(tag: Int, ownsTag: Bool) {
        self.documentTag = tag
        self.ownsTag = ownsTag
    }

    deinit {
        closeDocument()
    }

    public func closeDocument() {
        guard ownsTag, !isClosed else { return }
        isClosed = true
        let tag = documentTag
        if Thread.isMainThread {
            NSSpellChecker.shared.closeSpellDocument(withTag: tag)
        } else {
            DispatchQueue.main.async {
                NSSpellChecker.shared.closeSpellDocument(withTag: tag)
            }
        }
    }

    public func misspelledRanges(in text: String, maxMatches: Int = 500) -> [MisspelledRange] {
        guard !text.isEmpty, text.utf8.count <= Self.maxScanBytes else {
            return []
        }

        let nsText = text as NSString
        let totalUTF16 = nsText.length
        guard totalUTF16 > 0 else { return [] }

        let limit = min(maxMatches, Self.defaultMaxMatches)
        let utf16View = text.utf16
        let utf8View = text.utf8

        var cursorUTF16 = 0
        var anchorUTF16Offset = 0
        var anchorUTF16Index = utf16View.startIndex
        var anchorUTF8Offset = 0

        var results: [MisspelledRange] = []
        let checker = NSSpellChecker.shared

        while cursorUTF16 < totalUTF16, results.count < limit {
            let found = checker.checkSpelling(
                of: text,
                startingAt: cursorUTF16,
                language: nil,
                wrap: false,
                inSpellDocumentWithTag: documentTag,
                wordCount: nil
            )
            guard found.location != NSNotFound,
                  found.length > 0,
                  found.location >= anchorUTF16Offset,
                  NSMaxRange(found) <= totalUTF16 else {
                break
            }

            let nextCursor = NSMaxRange(found)
            guard nextCursor > cursorUTF16 else { break }
            cursorUTF16 = nextCursor

            let word = nsText.substring(with: found)
            if shouldIgnoreToken(word: word, at: found, in: nsText) {
                continue
            }

            guard let startUTF16Idx = utf16View.index(
                anchorUTF16Index,
                offsetBy: found.location - anchorUTF16Offset,
                limitedBy: utf16View.endIndex
            ),
                  let endUTF16Idx = utf16View.index(
                      startUTF16Idx,
                      offsetBy: found.length,
                      limitedBy: utf16View.endIndex
                  ),
                  let startUTF8Pos = startUTF16Idx.samePosition(in: utf8View),
                  let endUTF8Pos = endUTF16Idx.samePosition(in: utf8View),
                  let prevUTF8Pos = anchorUTF16Index.samePosition(in: utf8View) else {
                continue
            }

            let byteLoc = anchorUTF8Offset + utf8View.distance(from: prevUTF8Pos, to: startUTF8Pos)
            let byteLen = utf8View.distance(from: startUTF8Pos, to: endUTF8Pos)

            anchorUTF16Offset = found.location
            anchorUTF16Index = startUTF16Idx
            anchorUTF8Offset = byteLoc

            results.append(MisspelledRange(
                word: word,
                utf16Location: found.location,
                utf16Length: found.length,
                byteLocation: byteLoc,
                byteLength: byteLen
            ))
        }

        return results
    }

    public func suggestions(for word: String) -> [String] {
        let len = (word as NSString).length
        guard len > 0 else { return [] }
        return NSSpellChecker.shared.guesses(
            forWordRange: NSRange(location: 0, length: len),
            in: word,
            language: nil,
            inSpellDocumentWithTag: documentTag
        ) ?? []
    }

    public func ignoreWord(_ word: String) {
        guard !word.isEmpty else { return }
        NSSpellChecker.shared.ignoreWord(word, inSpellDocumentWithTag: documentTag)
    }

    public func learnWord(_ word: String) {
        guard !word.isEmpty else { return }
        NSSpellChecker.shared.learnWord(word)
    }

    // MARK: - Code & URL Filtering Heuristics

    private func shouldIgnoreToken(word: String, at range: NSRange, in text: NSString) -> Bool {
        if word.count <= 1 {
            return true
        }
        if word.rangeOfCharacter(from: .decimalDigits) != nil {
            return true
        }
        // Skip ALL_CAPS acronyms (HTTP, JSON, URL)
        let scalars = word.unicodeScalars
        let hasLower = scalars.contains { CharacterSet.lowercaseLetters.contains($0) }
        let hasUpper = scalars.contains { CharacterSet.uppercaseLetters.contains($0) }
        if hasUpper && !hasLower && word.count >= 2 {
            return true
        }
        // Skip camelCase identifiers (uppercase letter after index 0)
        if let first = scalars.first,
           CharacterSet.lowercaseLetters.contains(first),
           scalars.dropFirst().contains(where: { CharacterSet.uppercaseLetters.contains($0) }) {
            return true
        }
        // Skip snake_case / identifier tokens containing or adjacent to '_'
        if word.contains("_") {
            return true
        }
        if range.location > 0, text.character(at: range.location - 1) == 95 { // '_'
            return true
        }
        let end = NSMaxRange(range)
        if end < text.length, text.character(at: end) == 95 { // '_'
            return true
        }
        // Skip URLs and email addresses bounded by surrounding whitespace
        let token = enclosingWhitespaceToken(around: range, in: text)
        return token.contains("://") || token.contains("@")
    }

    private func enclosingWhitespaceToken(around range: NSRange, in text: NSString) -> String {
        let whitespace = CharacterSet.whitespacesAndNewlines
        var start = range.location
        while start > 0 {
            let codeUnit = text.character(at: start - 1)
            if let scalar = UnicodeScalar(codeUnit), whitespace.contains(scalar) {
                break
            }
            start -= 1
        }
        var end = NSMaxRange(range)
        let len = text.length
        while end < len {
            let codeUnit = text.character(at: end)
            if let scalar = UnicodeScalar(codeUnit), whitespace.contains(scalar) {
                break
            }
            end += 1
        }
        return text.substring(with: NSRange(location: start, length: max(0, end - start)))
    }
}
