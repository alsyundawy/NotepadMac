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
import ScintillaCocoa

extension ScintillaEditorCoordinator {
    func registerSearchObservers(center: NotificationCenter) {
        observers.append(center.addObserver(
            forName: .notepadFindNext,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleFind(notif: notif, backwards: false)
        })

        observers.append(center.addObserver(
            forName: .notepadFindPrevious,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleFind(notif: notif, backwards: true)
        })

        observers.append(center.addObserver(
            forName: .notepadReplaceNext,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleReplaceNext(notif: notif)
        })

        observers.append(center.addObserver(
            forName: .notepadReplaceAll,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleReplaceAll(notif: notif)
        })

        observers.append(center.addObserver(
            forName: .notepadCountOccurrences,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleCount(notif: notif)
        })

        observers.append(center.addObserver(
            forName: .notepadMarkAll,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleMarkAll(notif: notif)
        })

        observers.append(center.addObserver(
            forName: .notepadClearMarks,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleClearMarks(notif: notif)
        })

        observers.append(center.addObserver(
            forName: .notepadCopyMarkedText,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            self?.handleCopyMarkedText(notif: notif)
        })

        observers.append(center.addObserver(
            forName: .notepadUseSelectionForFind,
            object: nil,
            queue: .main
        ) { [weak self] notif in
            // Avoid infinite recursion when posting resolved selection query updates.
            guard notif.userInfo?["query"] == nil else { return }
            self?.handleUseSelectionForFind()
        })
    }

    // MARK: - Smart Highlighting (Indicator 8)

    func setupHighlightIndicator() {
        guard let view = scintillaView else { return }
        // Indicator 8: INDIC_ROUNDBOX (7)
        view.message(UInt32(2080), wParam: 8, lParam: 7)
        // Indicator color: warm amber gold 0x00A5FF (BGR)
        view.message(UInt32(2082), wParam: 8, lParam: 0x00A5FF)
        // Alpha fill: 75 / 255
        view.message(UInt32(2523), wParam: 8, lParam: 75)
        // Outline alpha: 160 / 255
        view.message(UInt32(2558), wParam: 8, lParam: 160)
        // Draw under text
        view.message(UInt32(2510), wParam: 8, lParam: 1)
    }

    func clearHighlights() {
        guard let view = scintillaView else { return }
        let len = view.message(UInt32(2183)) // SCI_GETTEXTLENGTH
        guard len > 0 else { return }
        view.message(UInt32(2500), wParam: 8) // SCI_SETINDICATORCURRENT
        view.message(UInt32(2505), wParam: 0, lParam: len) // SCI_INDICATORCLEARRANGE
    }

    func highlightOccurrences(of needle: String, matchCase: Bool) {
        guard let view = scintillaView else { return }
        clearHighlights()
        let trimmed = needle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count >= 2, trimmed.count <= 120 else { return }
        let docLen = view.message(UInt32(2183))
        guard docLen > 0, docLen <= 500_000 else { return }

        var flags: UInt = 0
        if matchCase { flags |= 0x4 } // SCFIND_MATCHCASE

        view.message(UInt32(2198), wParam: flags) // SCI_SETSEARCHFLAGS
        view.message(UInt32(2500), wParam: 8) // SCI_SETINDICATORCURRENT

        var targetStart = 0
        var matchCount = 0
        let needleByteCount = trimmed.utf8.count

        trimmed.withCString { cStr in
            while targetStart < docLen && matchCount < 2000 {
                view.message(UInt32(2190), wParam: UInt(targetStart)) // SCI_SETTARGETSTART
                view.message(UInt32(2192), wParam: UInt(docLen)) // SCI_SETTARGETEND
                let pos = view.message(
                    UInt32(2197), // SCI_SEARCHINTARGET
                    wParam: UInt(needleByteCount),
                    lParam: Int(bitPattern: cStr)
                )
                if pos < 0 { break }
                let mStart = view.message(UInt32(2191)) // SCI_GETTARGETSTART
                let mEnd = view.message(UInt32(2193)) // SCI_GETTARGETEND
                let mLen = max(1, mEnd - mStart)
                view.message(UInt32(2504), wParam: UInt(mStart), lParam: mLen) // SCI_INDICATORFILLRANGE
                targetStart = max(targetStart + 1, mEnd)
                matchCount += 1
            }
        }
    }

    func highlightRegexOccurrences(pattern: String, matchCase: Bool, wholeWord: Bool) {
        guard let view = scintillaView else { return }
        clearHighlights()
        guard !pattern.isEmpty else { return }
        let docLen = view.message(UInt32(2183))
        guard docLen > 0, docLen <= 500_000, let fullText = view.string() else { return }

        guard let matches = try? PCRE2RegexEngine.findAll(
            pattern: pattern,
            in: fullText,
            matchCase: matchCase,
            wholeWord: wholeWord,
            maxMatches: 2000
        ) else {
            return
        }

        view.message(UInt32(2500), wParam: 8) // SCI_SETINDICATORCURRENT
        for match in matches {
            let start = match.utf8Range.lowerBound
            let len = max(1, match.utf8Range.count)
            view.message(UInt32(2504), wParam: UInt(start), lParam: len) // SCI_INDICATORFILLRANGE
        }
    }

    // MARK: - Find Execution

    struct SearchMatchOptions {
        var matchCase: Bool
        var wholeWord: Bool
        var backwards: Bool
        var wrap: Bool
    }

    func handleFind(notif: Notification, backwards: Bool) {
        guard let view = scintillaView else { return }
        var query = notif.userInfo?["query"] as? String ?? ""
        if query.isEmpty {
            query = parent.documentManager?.searchQuery ?? ""
        }
        guard !query.isEmpty else { return }

        let matchCase = notif.userInfo?["matchCase"] as? Bool
            ?? parent.documentManager?.isMatchCase ?? false
        let wholeWord = notif.userInfo?["wholeWord"] as? Bool
            ?? parent.documentManager?.isWholeWord ?? false
        let isRegex = notif.userInfo?["isRegex"] as? Bool
            ?? parent.documentManager?.isRegex ?? false
        let wrap = notif.userInfo?["wrap"] as? Bool
            ?? parent.documentManager?.isWrapAround ?? true

        if isRegex {
            let options = SearchMatchOptions(
                matchCase: matchCase,
                wholeWord: wholeWord,
                backwards: backwards,
                wrap: wrap
            )
            executeRegexFind(view: view, query: query, options: options)
        } else {
            let found = view.findAndHighlightText(
                query,
                matchCase: matchCase,
                wholeWord: wholeWord,
                scrollTo: true,
                wrap: wrap,
                backwards: backwards
            )
            if found {
                notifySearchFound(view: view)
                highlightOccurrences(of: query, matchCase: matchCase)
            } else {
                notifySearchStatus(loc("no_matches_found"))
            }
        }
    }

    private func executeRegexFind(
        view: ScintillaView,
        query: String,
        options: SearchMatchOptions
    ) {
        guard let fullText = view.string(), !fullText.isEmpty else {
            notifySearchStatus(loc("no_matches_found"))
            return
        }

        let selStart = max(0, view.message(UInt32(2143))) // SCI_GETSELECTIONSTART
        let selEnd = max(0, view.message(UInt32(2145))) // SCI_GETSELECTIONEND

        do {
            var matched: RegexMatchResult?
            if options.backwards {
                let stepBack = selStart == selEnd ? Self.retreatUTF8ByteOffset(in: fullText, from: selStart) : selStart
                matched = try PCRE2RegexEngine.findPrevious(
                    pattern: query,
                    in: fullText,
                    matchCase: options.matchCase,
                    wholeWord: options.wholeWord,
                    beforeByteOffset: stepBack
                )
                if matched == nil && options.wrap {
                    matched = try PCRE2RegexEngine.findPrevious(
                        pattern: query,
                        in: fullText,
                        matchCase: options.matchCase,
                        wholeWord: options.wholeWord,
                        beforeByteOffset: fullText.utf8.count
                    )
                }
            } else {
                let stepForward = selStart == selEnd ? Self.advanceUTF8ByteOffset(in: fullText, from: selEnd) : selEnd
                matched = try PCRE2RegexEngine.findFirst(
                    pattern: query,
                    in: fullText,
                    matchCase: options.matchCase,
                    wholeWord: options.wholeWord,
                    startByteOffset: stepForward
                )
                if matched == nil && options.wrap {
                    matched = try PCRE2RegexEngine.findFirst(
                        pattern: query,
                        in: fullText,
                        matchCase: options.matchCase,
                        wholeWord: options.wholeWord,
                        startByteOffset: 0
                    )
                }
            }

            if let match = matched {
                _ = view.message(
                    UInt32(2160), // SCI_SETSEL
                    wParam: UInt(match.utf8Range.lowerBound),
                    lParam: match.utf8Range.upperBound
                )
                _ = view.message(UInt32(2169)) // SCI_SCROLLCARET
                notifySearchFound(view: view)
                highlightRegexOccurrences(
                    pattern: query,
                    matchCase: options.matchCase,
                    wholeWord: options.wholeWord
                )
            } else {
                notifySearchStatus(loc("no_matches_found"))
            }
        } catch {
            notifySearchStatus(error.localizedDescription)
        }
    }

    // MARK: - Replace Execution

    func handleReplaceNext(notif: Notification) {
        guard let view = scintillaView else { return }
        var query = notif.userInfo?["query"] as? String ?? ""
        var replace = notif.userInfo?["replace"] as? String ?? ""
        if query.isEmpty {
            query = parent.documentManager?.searchQuery ?? ""
            replace = parent.documentManager?.replaceQuery ?? ""
        }
        guard !query.isEmpty else { return }

        let matchCase = notif.userInfo?["matchCase"] as? Bool
            ?? parent.documentManager?.isMatchCase ?? false
        let wholeWord = notif.userInfo?["wholeWord"] as? Bool
            ?? parent.documentManager?.isWholeWord ?? false
        let isRegex = notif.userInfo?["isRegex"] as? Bool
            ?? parent.documentManager?.isRegex ?? false

        // Check whether the active selection currently matches the find query
        let selStart = view.message(UInt32(2143)) // SCI_GETSELECTIONSTART
        let selEnd = view.message(UInt32(2145)) // SCI_GETSELECTIONEND
        var selectionMatches = false
        var effectiveReplacement = replace

        if selEnd > selStart, let fullText = view.string() {
            let utf8 = fullText.utf8
            let startIdx = utf8.index(
                utf8.startIndex,
                offsetBy: selStart,
                limitedBy: utf8.endIndex
            ) ?? utf8.startIndex
            let endIdx = utf8.index(
                utf8.startIndex,
                offsetBy: selEnd,
                limitedBy: utf8.endIndex
            ) ?? utf8.endIndex
            if let selected = String(utf8[startIdx..<endIdx]) {
                if isRegex {
                    if let rxMatch = try? PCRE2RegexEngine.findFirst(
                        pattern: query,
                        in: fullText,
                        matchCase: matchCase,
                        wholeWord: wholeWord,
                        startByteOffset: selStart
                    ), rxMatch.utf8Range == selStart..<selEnd {
                        selectionMatches = true
                        effectiveReplacement = PCRE2RegexEngine.expandReplacement(
                            template: replace,
                            in: fullText,
                            match: rxMatch
                        )
                    }
                } else if matchCase {
                    selectionMatches = (selected == query)
                } else {
                    selectionMatches = (selected.localizedCaseInsensitiveCompare(query) == .orderedSame)
                }
            }
        }

        if selectionMatches {
            // Replace selection atomically
            effectiveReplacement.withCString { cRepl in
                _ = view.message(UInt32(2170), wParam: 0, lParam: Int(bitPattern: cRepl))
            }
            notifySearchStatus("Replaced 1 match")
            // Automatically find next match for smooth continuous replacement
            handleFind(notif: notif, backwards: false)
        } else {
            // First locate next occurrence
            handleFind(notif: notif, backwards: false)
        }
    }

    func handleReplaceAll(notif: Notification) {
        guard let view = scintillaView else { return }
        var query = notif.userInfo?["query"] as? String ?? ""
        var replace = notif.userInfo?["replace"] as? String ?? ""
        if query.isEmpty {
            query = parent.documentManager?.searchQuery ?? ""
            replace = parent.documentManager?.replaceQuery ?? ""
        }
        guard !query.isEmpty else { return }

        let matchCase = notif.userInfo?["matchCase"] as? Bool
            ?? parent.documentManager?.isMatchCase ?? false
        let wholeWord = notif.userInfo?["wholeWord"] as? Bool
            ?? parent.documentManager?.isWholeWord ?? false
        let isRegex = notif.userInfo?["isRegex"] as? Bool
            ?? parent.documentManager?.isRegex ?? false

        if isRegex {
            guard let fullText = view.string() else { return }
            do {
                let replacement = try PCRE2RegexEngine.replaceAll(
                    pattern: query,
                    template: replace,
                    in: fullText,
                    matchCase: matchCase,
                    wholeWord: wholeWord
                )
                if replacement.count > 0 {
                    let docLen = max(0, view.message(UInt32(SCI_GETLENGTH)))
                    view.message(UInt32(2078)) // SCI_BEGINUNDOACTION
                    view.message(SciMsg.setTargetStart, wParam: 0)
                    view.message(SciMsg.setTargetEnd, wParam: UInt(docLen))
                    replacement.result.withCString { cRepl in
                        _ = view.message(
                            SciMsg.replaceTarget,
                            wParam: UInt(replacement.result.utf8.count),
                            lParam: Int(bitPattern: cRepl)
                        )
                    }
                    view.message(UInt32(2079)) // SCI_ENDUNDOACTION
                    notifySearchStatus("Replaced \(replacement.count) occurrence(s)")
                } else {
                    notifySearchStatus("No match to replace")
                }
            } catch {
                notifySearchStatus(error.localizedDescription)
                return
            }
        } else {
            let count = view.findAndReplaceText(
                query,
                byText: replace,
                matchCase: matchCase,
                wholeWord: wholeWord,
                doAll: true
            )
            if count > 0 {
                notifySearchStatus("Replaced \(count) occurrence(s)")
            } else {
                notifySearchStatus("No match to replace")
            }
        }
        clearHighlights()
    }

    func handleCount(notif: Notification) {
        guard let view = scintillaView else { return }
        var query = notif.userInfo?["query"] as? String ?? ""
        if query.isEmpty {
            query = parent.documentManager?.searchQuery ?? ""
        }
        guard !query.isEmpty else { return }

        let matchCase = notif.userInfo?["matchCase"] as? Bool
            ?? parent.documentManager?.isMatchCase ?? false
        let wholeWord = notif.userInfo?["wholeWord"] as? Bool
            ?? parent.documentManager?.isWholeWord ?? false
        let isRegex = notif.userInfo?["isRegex"] as? Bool
            ?? parent.documentManager?.isRegex ?? false

        let fullText = view.string() ?? ""
        if isRegex {
            do {
                let matches = try PCRE2RegexEngine.findAll(
                    pattern: query,
                    in: fullText,
                    matchCase: matchCase,
                    wholeWord: wholeWord
                )
                highlightRegexOccurrences(pattern: query, matchCase: matchCase, wholeWord: wholeWord)
                notifySearchStatus("Count: \(matches.count) occurrence(s) found")
            } catch {
                notifySearchStatus(error.localizedDescription)
            }
            return
        }

        let count = countLiteralMatches(
            in: fullText,
            query: query,
            matchCase: matchCase,
            wholeWord: wholeWord
        )

        // Highlight counted matches visually for the user
        highlightOccurrences(of: query, matchCase: matchCase)

        notifySearchStatus("Count: \(count) occurrence(s) found")
    }

    private func countLiteralMatches(
        in text: String,
        query: String,
        matchCase: Bool,
        wholeWord: Bool
    ) -> Int {
        guard !text.isEmpty, !query.isEmpty else { return 0 }
        let escaped = NSRegularExpression.escapedPattern(for: query)
        let pattern = wholeWord ? "\\b\(escaped)\\b" : escaped

        var options: NSRegularExpression.Options = []
        if !matchCase {
            options.insert(.caseInsensitive)
        }

        guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else {
            return 0
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.numberOfMatches(in: text, options: [], range: range)
    }

    // MARK: - Mark & Bookmark Operations

    func handleMarkAll(notif: Notification) {
        guard let view = scintillaView else { return }
        var query = notif.userInfo?["query"] as? String ?? ""
        if query.isEmpty {
            query = parent.documentManager?.searchQuery ?? ""
        }
        guard !query.isEmpty else { return }

        let matchCase = notif.userInfo?["matchCase"] as? Bool
            ?? parent.documentManager?.isMatchCase ?? false
        let wholeWord = notif.userInfo?["wholeWord"] as? Bool
            ?? parent.documentManager?.isWholeWord ?? false
        let isRegex = notif.userInfo?["isRegex"] as? Bool
            ?? parent.documentManager?.isRegex ?? false
        let bookmarkLine = notif.userInfo?["bookmarkLine"] as? Bool
            ?? parent.documentManager?.isBookmarkLine ?? true
        let purge = notif.userInfo?["purge"] as? Bool
            ?? parent.documentManager?.isPurgeOnSearch ?? true

        if purge {
            clearHighlights()
            view.message(UInt32(2045), wParam: 20) // SCI_MARKERDELETEALL for marker 20
        }

        let docLen = view.message(UInt32(2183))
        guard docLen > 0, let fullText = view.string() else { return }

        var totalMatches = 0
        var bookmarkedLines = Set<Int>()
        view.message(UInt32(2500), wParam: 8) // SCI_SETINDICATORCURRENT (Indicator 8)
        let recordMark = { (startByte: Int, lenByte: Int) in
            totalMatches += 1
            view.message(UInt32(2504), wParam: UInt(startByte), lParam: max(1, lenByte))
            if bookmarkLine {
                let line = view.message(UInt32(2166), wParam: UInt(startByte))
                if bookmarkedLines.insert(line).inserted {
                    view.message(UInt32(2043), wParam: UInt(line), lParam: 20)
                }
            }
        }

        if isRegex {
            let matches: [RegexMatchResult]
            do {
                matches = try PCRE2RegexEngine.findAll(
                    pattern: query,
                    in: fullText,
                    matchCase: matchCase,
                    wholeWord: wholeWord
                )
            } catch {
                notifySearchStatus(error.localizedDescription)
                return
            }

            for match in matches {
                recordMark(match.utf8Range.lowerBound, match.utf8Range.count)
            }
        } else {
            let escaped = NSRegularExpression.escapedPattern(for: query)
            let pattern = wholeWord ? "\\b\(escaped)\\b" : escaped
            var regexOptions: NSRegularExpression.Options = []
            if !matchCase { regexOptions.insert(.caseInsensitive) }

            guard let regex = try? NSRegularExpression(pattern: pattern, options: regexOptions) else {
                notifySearchStatus("Invalid search query or pattern")
                return
            }

            let nsRange = NSRange(fullText.startIndex..<fullText.endIndex, in: fullText)
            var lastStringIndex = fullText.startIndex
            var runningUtf8ByteOffset = 0

            regex.enumerateMatches(in: fullText, options: [], range: nsRange) { match, _, _ in
                guard let matchRange = match?.range,
                      let stringRange = Range(matchRange, in: fullText) else { return }

                let startByte: Int
                if stringRange.lowerBound >= lastStringIndex {
                    runningUtf8ByteOffset += fullText[lastStringIndex..<stringRange.lowerBound].utf8.count
                    startByte = runningUtf8ByteOffset
                } else {
                    startByte = fullText[..<stringRange.lowerBound].utf8.count
                }
                let lenByte = fullText[stringRange].utf8.count
                lastStringIndex = stringRange.lowerBound

                recordMark(startByte, lenByte)
            }
        }

        if totalMatches > 0 {
            if bookmarkLine {
                notifySearchStatus("Marked \(totalMatches) match(es) across \(bookmarkedLines.count) line(s)")
            } else {
                notifySearchStatus("Marked \(totalMatches) match(es)")
            }
        } else {
            notifySearchStatus("No matches found to mark")
        }
    }

    func handleClearMarks(notif: Notification? = nil) {
        guard let view = scintillaView else { return }
        clearHighlights()
        view.message(UInt32(2045), wParam: 20) // SCI_MARKERDELETEALL marker 20
        notifySearchStatus("Cleared all marks and bookmarks")
    }

    func handleCopyMarkedText(notif: Notification? = nil) {
        guard let view = scintillaView, let fullText = view.string() else { return }
        let totalLines = view.message(UInt32(2154)) // SCI_GETLINECOUNT
        guard totalLines > 0 else { return }

        var copiedLines: [String] = []
        let linesArray = fullText.components(separatedBy: "\n")

        for lineIdx in 0..<min(totalLines, linesArray.count) {
            let markerMask = view.message(UInt32(2046), wParam: UInt(lineIdx)) // SCI_MARKERGET
            if (markerMask & (1 << 20)) != 0 {
                let rawLine = linesArray[lineIdx]
                copiedLines.append(rawLine.hasSuffix("\r") ? String(rawLine.dropLast()) : rawLine)
            }
        }

        if copiedLines.isEmpty {
            let query = parent.documentManager?.searchQuery ?? ""
            if !query.isEmpty {
                for line in linesArray where line.localizedCaseInsensitiveContains(query) {
                    copiedLines.append(line.hasSuffix("\r") ? String(line.dropLast()) : line)
                }
            }
        }

        if !copiedLines.isEmpty {
            let joined = copiedLines.joined(separator: "\n")
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(joined, forType: .string)
            notifySearchStatus("Copied \(copiedLines.count) marked line(s) to clipboard")
        } else {
            notifySearchStatus("No marked text to copy")
        }
    }

    private func handleUseSelectionForFind() {
        guard let view = scintillaView else { return }
        let start = view.message(UInt32(2143))
        let end = view.message(UInt32(2145))
        guard end > start else { return }

        let fullText = view.string() ?? ""
        let utf8 = fullText.utf8
        let startIdx = utf8.index(
            utf8.startIndex,
            offsetBy: Int(start),
            limitedBy: utf8.endIndex
        ) ?? utf8.startIndex
        let endIdx = utf8.index(
            utf8.startIndex,
            offsetBy: Int(end),
            limitedBy: utf8.endIndex
        ) ?? utf8.endIndex

        if let selected = String(utf8[startIdx..<endIdx]) {
            parent.documentManager?.searchQuery = selected
            parent.documentManager?.isFindReplaceBarVisible = true
            NotificationCenter.default.post(
                name: .notepadUseSelectionForFind,
                object: nil,
                userInfo: ["query": selected]
            )
        }
    }

    private func notifySearchFound(view: ScintillaView) {
        let currentPos = view.message(UInt32(SCI_GETCURRENTPOS))
        let line = view.message(UInt32(SCI_LINEFROMPOSITION), wParam: UInt(currentPos))
        notifySearchStatus("Found at line \(line + 1)")
    }

    private func notifySearchStatus(_ msg: String) {
        NotificationCenter.default.post(
            name: .notepadSearchStatusUpdate,
            object: nil,
            userInfo: ["status": msg]
        )
    }

    /// Advances a byte offset to the start of the next UTF-8 scalar so PCRE2 never hits `BADUTFOFFSET`.
    static func advanceUTF8ByteOffset(in text: String, from offset: Int) -> Int {
        let bytes = Array(text.utf8)
        let clamped = max(0, min(offset, bytes.count))
        guard clamped < bytes.count else { return bytes.count }
        var next = clamped + 1
        while next < bytes.count && (bytes[next] & 0xC0) == 0x80 {
            next += 1
        }
        return next
    }

    /// Retreats a byte offset to the start of the previous UTF-8 scalar.
    static func retreatUTF8ByteOffset(in text: String, from offset: Int) -> Int {
        let bytes = Array(text.utf8)
        let clamped = max(0, min(offset, bytes.count))
        guard clamped > 0 else { return 0 }
        var prev = clamped - 1
        while prev > 0 && (bytes[prev] & 0xC0) == 0x80 {
            prev -= 1
        }
        return prev
    }
}
