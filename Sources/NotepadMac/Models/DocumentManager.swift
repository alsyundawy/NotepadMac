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
import SwiftUI

public final class DocumentManager: ObservableObject, EditorActionDelegate {
    public static weak var mainInstance: DocumentManager?
    public static let appShared = DocumentManager()

    @Published public var documents: [EditorDocument] = []
    @Published public var activeDocumentID: UUID?

    // Global editor preferences
    @Published public var activeTheme: Theme = .sparkNotepadLight
    @Published public var fontName: String = "Menlo"
    @Published public var fontSize: Int = 13
    @Published public var isWordWrapEnabled: Bool = false
    @Published public var showLineNumbers: Bool = true
    @Published public var showFolding: Bool = true
    @Published public var showWhiteSpace: Bool = false
    @Published public var showIndentGuides: Bool = true
    @Published public var isAutocompletionEnabled: Bool = false

    // UI Panel toggles
    @Published public var isFindReplaceBarVisible: Bool = false
    @Published public var isFindReplaceDialogPresented: Bool = false
    @Published public var findDialogTab: Int = 0
    @Published public var isLuaConsolePresented: Bool = false
    @Published public var isPreferencesPresented: Bool = false
    @Published public var isAboutPresented: Bool = false
    @Published public var isGoToLinePresented: Bool = false
    @Published public var isToolsDialogPresented: Bool = false
    @Published public var toolsDialogTab: Int = 0
    @Published public var isCheckUpdatePresented: Bool = false
    @Published public var isDocumentComparePresented: Bool = false
    @Published public var isMarkdownPreviewVisible: Bool = false
    @Published public var isSymbolOutlineVisible: Bool = false
    @Published public var isSpellCheckEnabled: Bool = true
    @Published public var compareLeftDocumentID: UUID?
    @Published public var compareRightDocumentID: UUID?
    @Published public var targetLineInput: String = ""

    // Autosave & Crash Recovery
    public let recoveryManager = AutosaveRecoveryManager()
    @Published public var isCrashRecoveryPresented: Bool = false
    @Published public var pendingRecoverySnapshots: [RecoverySnapshot] = []

    // Rename Tab & Coloring state
    @Published public var isRenameTabPresented: Bool = false
    @Published public var documentToRename: EditorDocument?
    @Published public var renameTabInput: String = ""
    @Published public var renameTabError: String?
    @Published public var renameTabColorHex: String?

    // Formatting & Indentation Preferences
    @Published public var tabIndentSpaces: Int = 4
    @Published public var useSpacesForTab: Bool = true

    // Search state
    @Published public var searchQuery: String = ""
    @Published public var replaceQuery: String = ""
    @Published public var isMatchCase: Bool = false
    @Published public var isWholeWord: Bool = false
    @Published public var isRegex: Bool = false
    @Published public var isWrapAround: Bool = true
    @Published public var searchDirectionUp: Bool = false
    @Published public var isBookmarkLine: Bool = true
    @Published public var isPurgeOnSearch: Bool = true
    @Published public var searchStatus: String = ""

    public let luaEngine = LuaEngine()
    weak var activeEditorCoordinator: ScintillaEditorCoordinator?

    public static var isHeadlessTesting: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
            || NSClassFromString("XCTestCase") != nil
    }

    public init() {
        DocumentManager.mainInstance = self
        // Create an initial default empty document
        newDocument()
        startAutosaveTimer()
    }

    deinit {
        recoveryManager.stop()
    }

    private func startAutosaveTimer() {
        recoveryManager.start { [weak self] in
            self?.documents ?? []
        }
    }

    public var activeDocument: EditorDocument? {
        get {
            guard let id = activeDocumentID else { return documents.first }
            return documents.first(where: { $0.id == id }) ?? documents.first
        }
        set {
            activeDocumentID = newValue?.id
        }
    }

    // MARK: - Document Compare

    public func openCompare(left leftID: UUID? = nil, right rightID: UUID? = nil) {
        let resolvedLeft = leftID ?? activeDocumentID ?? documents.first?.id
        let resolvedRight = rightID
            ?? documents.first(where: { $0.id != resolvedLeft })?.id
            ?? resolvedLeft
        compareLeftDocumentID = resolvedLeft
        compareRightDocumentID = resolvedRight
        isDocumentComparePresented = true
    }

    // MARK: - Document Actions

    @discardableResult
    public func newDocument(title: String? = nil, content: String = "") -> EditorDocument {
        let count = documents.count + 1
        let docTitle = title ?? "New \(count)"
        let doc = EditorDocument(
            title: docTitle,
            content: content,
            language: LexerRegistry.shared.plainTextLanguage
        )
        documents.append(doc)
        activeDocumentID = doc.id
        return doc
    }

    @discardableResult
    public func openDocument(from url: URL) -> Bool {
        guard url.isFileURL else { return false }
        let canonicalURL = url.resolvingSymlinksInPath().standardizedFileURL
        // Check if already open (canonicalizing symlinks)
        if let existing = documents.first(where: {
            $0.fileURL?.resolvingSymlinksInPath().standardizedFileURL == canonicalURL
        }) {
            activeDocumentID = existing.id
            return true
        }

        let didStartDirectScope = url.startAccessingSecurityScopedResource()
        let didStartCanonicalScope = (canonicalURL != url) && canonicalURL.startAccessingSecurityScopedResource()
        defer {
            if didStartCanonicalScope {
                canonicalURL.stopAccessingSecurityScopedResource()
            }
            if didStartDirectScope {
                url.stopAccessingSecurityScopedResource()
            }
        }

        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: canonicalURL.path, isDirectory: &isDirectory),
              !isDirectory.boolValue else {
            return false
        }

        do {
            let maxOpenBytes = 100 * 1024 * 1024
            if let attrs = try? FileManager.default.attributesOfItem(atPath: canonicalURL.path),
               let fileSize = attrs[.size] as? Int,
               fileSize > maxOpenBytes {
                print("Refusing to load oversized file (\(fileSize) bytes): \(canonicalURL.path)")
                return false
            }
            let data = try Data(contentsOf: canonicalURL)
            let decoded = Self.decodeFileData(data)
            let encoding = decoded.encoding
            let content = decoded.text
            let detectedLanguage = LexerRegistry.shared.detectLanguage(
                forFilename: url.lastPathComponent,
                content: content
            )
            let detectedLineEnding = LineEnding.detect(in: content)

            let doc = EditorDocument(
                title: url.lastPathComponent,
                fileURL: url,
                content: content,
                isModified: false,
                encoding: encoding,
                lineEnding: detectedLineEnding,
                language: detectedLanguage
            )
            documents.append(doc)
            activeDocumentID = doc.id
            return true
        } catch {
            print("Failed to open document at \(url): \(error.localizedDescription)")
            return false
        }
    }

    @discardableResult
    public func openExternalDocuments(from urls: [URL]) -> Int {
        guard !urls.isEmpty else { return 0 }

        let initialBlankID: UUID?
        if documents.count == 1,
           let initial = documents.first,
           initial.fileURL == nil,
           !initial.isModified,
           initial.content.isEmpty {
            initialBlankID = initial.id
        } else {
            initialBlankID = nil
        }

        var openedCount = 0
        var seenCanonicalPaths = Set<String>()
        for url in urls where url.isFileURL {
            let canonicalPath = url.resolvingSymlinksInPath().standardizedFileURL.path
            guard seenCanonicalPaths.insert(canonicalPath).inserted else { continue }
            if openDocument(from: url) {
                openedCount += 1
            }
        }

        if openedCount > 0, let blankID = initialBlankID {
            documents.removeAll(where: { $0.id == blankID })
            if activeDocumentID == blankID {
                activeDocumentID = documents.last?.id
            }
        }

        return openedCount
    }

    private static func decodeFileData(_ data: Data) -> (text: String, encoding: String.Encoding) {
        let detected = EncodingDetector.detect(data: data)
        if let decodedText = String(bytes: data, encoding: detected.encoding) {
            return (decodedText, detected.encoding)
        }
        if let utf8Text = String(bytes: data, encoding: .utf8) {
            return (utf8Text, .utf8)
        }
        if let latinText = String(bytes: data, encoding: .isoLatin1) {
            return (latinText, .isoLatin1)
        }
        return ("", .utf8)
    }

    public func saveActiveDocument() {
        guard let doc = activeDocument else { return }
        if let url = doc.fileURL {
            saveDocument(doc, to: url)
        } else {
            promptSaveAs(for: doc)
        }
    }

    @discardableResult
    public func saveDocument(_ doc: EditorDocument, to url: URL) -> Bool {
        if doc.isReadOnly,
           let existingURL = doc.fileURL,
           existingURL.resolvingSymlinksInPath().standardizedFileURL == url.resolvingSymlinksInPath().standardizedFileURL {
            return false
        }
        do {
            guard let data = doc.content.data(using: doc.encoding) else {
                throw NSError(domain: "NotepadMac", code: 1, userInfo: [NSLocalizedDescriptionKey: "Encoding error"])
            }
            try data.write(to: url, options: .atomic)
            doc.fileURL = url
            doc.title = url.lastPathComponent
            doc.isModified = false
            doc.language = LexerRegistry.shared.detectLanguage(
                forFilename: url.lastPathComponent,
                content: doc.content
            )
            recoveryManager.removeSnapshot(for: doc.id)
            if activeDocument?.id == doc.id {
                activeEditorCoordinator?.refreshGitGutter(immediate: true)
            }
            return true
        } catch {
            print("Failed to save document to \(url): \(error.localizedDescription)")
            return false
        }
    }

    public func promptSaveAs(for doc: EditorDocument) {
        let savePanel = NSSavePanel()
        savePanel.nameFieldStringValue = doc.title
        savePanel.canCreateDirectories = true

        savePanel.begin { [weak self] response in
            if response == .OK, let targetURL = savePanel.url {
                self?.saveDocument(doc, to: targetURL)
            }
        }
    }

    @discardableResult
    public func promptSaveAsModal(for doc: EditorDocument, window: NSWindow? = nil) -> Bool {
        guard !Self.isHeadlessTesting else { return false }
        let savePanel = NSSavePanel()
        savePanel.nameFieldStringValue = doc.title
        savePanel.canCreateDirectories = true

        let response = savePanel.runModal()
        if response == .OK, let targetURL = savePanel.url {
            return saveDocument(doc, to: targetURL)
        }
        return false
    }

    /// Prompts the user when closing a document with unsaved changes.
    /// Returns true if it is safe to proceed with closing, or false if the user cancelled.
    public func confirmCloseDocument(_ doc: EditorDocument, window: NSWindow? = nil) -> Bool {
        guard doc.isModified else { return true }
        guard !Self.isHeadlessTesting else { return false }

        let alert = NSAlert()
        alert.alertStyle = .warning
        let titleFormat = loc("save_changes_title")
        alert.messageText = String(format: titleFormat, doc.title)
        alert.informativeText = loc("save_changes_message")

        let saveBtn = alert.addButton(withTitle: loc("save"))
        saveBtn.keyEquivalent = "\r"

        let cancelBtn = alert.addButton(withTitle: loc("cancel"))
        cancelBtn.keyEquivalent = "\u{1b}"

        let dontSaveBtn = alert.addButton(withTitle: loc("dont_save"))
        dontSaveBtn.keyEquivalent = "d"
        dontSaveBtn.keyEquivalentModifierMask = .command

        let response = alert.runModal()

        switch response {
        case .alertFirstButtonReturn:
            // User chose Save
            if let url = doc.fileURL {
                return saveDocument(doc, to: url)
            } else {
                return promptSaveAsModal(for: doc, window: window)
            }
        case .alertSecondButtonReturn:
            // User chose Cancel
            return false
        case .alertThirdButtonReturn:
            // User chose Don't Save
            return true
        default:
            return false
        }
    }

    public func promptOpenDocument() {
        let openPanel = NSOpenPanel()
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = true

        openPanel.begin { [weak self] response in
            if response == .OK {
                for url in openPanel.urls {
                    self?.openDocument(from: url)
                }
            }
        }
    }

    @discardableResult
    public func closeDocument(id: UUID, force: Bool = false) -> Bool {
        guard let index = documents.firstIndex(where: { $0.id == id }) else { return true }
        let doc = documents[index]

        if !force && doc.isModified {
            activeDocumentID = doc.id
            if !confirmCloseDocument(doc) {
                return false
            }
        }

        documents.remove(at: index)
        recoveryManager.removeSnapshot(for: id)

        if activeDocumentID == id {
            if documents.indices.contains(index) {
                activeDocumentID = documents[index].id
            } else if let last = documents.last {
                activeDocumentID = last.id
            } else {
                newDocument()
            }
        }
        return true
    }

    @discardableResult
    public func closeOtherDocuments(except id: UUID) -> Bool {
        let others = documents.filter { $0.id != id }
        for doc in others where doc.isModified {
            activeDocumentID = doc.id
            if !confirmCloseDocument(doc) {
                return false
            }
        }
        for doc in others {
            recoveryManager.removeSnapshot(for: doc.id)
        }
        documents.removeAll(where: { $0.id != id })
        activeDocumentID = id
        return true
    }

    @discardableResult
    public func closeTabsToTheRight(of id: UUID) -> Bool {
        guard let index = documents.firstIndex(where: { $0.id == id }) else { return true }
        let rightDocs = Array(documents.suffix(from: index + 1))
        for doc in rightDocs where doc.isModified {
            activeDocumentID = doc.id
            if !confirmCloseDocument(doc) {
                return false
            }
        }
        for doc in rightDocs {
            recoveryManager.removeSnapshot(for: doc.id)
        }
        if index + 1 < documents.count {
            documents.removeSubrange((index + 1)...)
            if let activeID = activeDocumentID, !documents.contains(where: { $0.id == activeID }) {
                activeDocumentID = id
            }
        }
        return true
    }

    public func saveAllDocuments() {
        for doc in documents {
            if let url = doc.fileURL {
                saveDocument(doc, to: url)
            } else if doc.isModified {
                promptSaveAs(for: doc)
            }
        }
    }

    @discardableResult
    public func closeAllDocuments() -> Bool {
        for doc in documents where doc.isModified {
            activeDocumentID = doc.id
            if !confirmCloseDocument(doc) {
                return false
            }
        }
        documents.removeAll()
        recoveryManager.clearAllSnapshots()
        newDocument()
        return true
    }

    public func goToLine(_ line: Int) {
        NotificationCenter.default.post(name: .notepadGoToLine, object: nil, userInfo: ["line": line])
    }

    public func promptGoToLine() {
        targetLineInput = "\(activeDocument?.cursorLine ?? 1)"
        isGoToLinePresented = true
    }

    public func setLineEnding(_ ending: LineEnding) {
        guard let doc = activeDocument else { return }
        doc.lineEnding = ending
        let normalized = doc.content
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
        doc.content = normalized.replacingOccurrences(of: "\n", with: ending.separator)
        doc.isModified = true
    }

    public func setEncoding(_ encoding: String.Encoding) {
        guard let doc = activeDocument else { return }
        doc.encoding = encoding
        doc.isModified = true
    }

    // MARK: - EditorActionDelegate (Lua Bridge)

    private func runOnMain(_ action: @escaping () -> Void) {
        if Thread.isMainThread {
            action()
        } else {
            DispatchQueue.main.async(execute: action)
        }
    }

    public func editorGetText() -> String {
        if Thread.isMainThread {
            return activeDocument?.content ?? ""
        }
        return DispatchQueue.main.sync {
            activeDocument?.content ?? ""
        }
    }

    public func editorSetText(_ text: String) {
        runOnMain { [weak self] in
            guard let self, let doc = self.activeDocument, !doc.isReadOnly else { return }
            if let coordinator = self.activeEditorCoordinator, coordinator.scintillaView != nil {
                coordinator.setFullText(text)
            }
            doc.content = text
            doc.isModified = true
        }
    }

    public func editorGetSelection() -> String {
        if Thread.isMainThread {
            return activeEditorCoordinator?.selectedText() ?? ""
        }
        return DispatchQueue.main.sync {
            activeEditorCoordinator?.selectedText() ?? ""
        }
    }

    public func editorReplaceSelection(_ text: String) {
        runOnMain { [weak self] in
            guard let self, let doc = self.activeDocument, !doc.isReadOnly else { return }
            if let coordinator = self.activeEditorCoordinator, coordinator.scintillaView != nil {
                let updated = coordinator.replaceSelection(with: text)
                doc.content = updated
            } else {
                doc.content += text
            }
            doc.isModified = true
        }
    }

    public func editorGetLineCount() -> Int {
        return activeDocument?.lineCount ?? 1
    }

    public func editorGetCurrentLine() -> Int {
        return activeDocument?.cursorLine ?? 1
    }

    public func editorInsertText(at position: Int, text: String) {
        runOnMain { [weak self] in
            guard let self, let doc = self.activeDocument, !doc.isReadOnly else { return }
            var current = doc.content
            let safePos = max(0, min(position, current.count))
            let idx = current.index(current.startIndex, offsetBy: safePos)
            current.insert(contentsOf: text, at: idx)
            if let coordinator = self.activeEditorCoordinator, coordinator.scintillaView != nil {
                coordinator.setFullText(current)
            }
            doc.content = current
            doc.isModified = true
        }
    }

    public func editorClear() {
        runOnMain { [weak self] in
            guard let self, let doc = self.activeDocument, !doc.isReadOnly else { return }
            if let coordinator = self.activeEditorCoordinator, coordinator.scintillaView != nil {
                coordinator.setFullText("")
            }
            doc.content = ""
            doc.isModified = true
        }
    }

    public func zoomIn() {
        NotificationCenter.default.post(name: .notepadZoomIn, object: nil)
    }

    public func zoomOut() {
        NotificationCenter.default.post(name: .notepadZoomOut, object: nil)
    }

    public func resetZoom() {
        NotificationCenter.default.post(name: .notepadResetZoom, object: nil)
    }

    public func editorZoomIn() {
        DispatchQueue.main.async { [weak self] in
            self?.zoomIn()
        }
    }

    public func editorZoomOut() {
        DispatchQueue.main.async { [weak self] in
            self?.zoomOut()
        }
    }

    public func openToolsDialog(tab: Int = 0) {
        toolsDialogTab = tab
        isToolsDialogPresented = true
    }

    public func showCheckForUpdates() {
        isCheckUpdatePresented = true
    }

    // MARK: - Crash Recovery Operations

    public func checkPendingRecoverySnapshots() {
        let snapshots = recoveryManager.loadPendingSnapshots()
        if !snapshots.isEmpty {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.pendingRecoverySnapshots = snapshots
                self.isCrashRecoveryPresented = true
            }
        }
    }

    public func recoverSnapshots(_ snapshots: [RecoverySnapshot]) {
        for snapshot in snapshots {
            let fileURL = snapshot.originalPath.map { URL(fileURLWithPath: $0) }
            let detectedLanguage = LexerRegistry.shared.detectLanguage(
                forFilename: snapshot.originalPath != nil ? (fileURL?.lastPathComponent ?? snapshot.title) : snapshot.title,
                content: snapshot.content
            )
            let detectedLineEnding = LineEnding.detect(in: snapshot.content)

            let doc = EditorDocument(
                title: snapshot.title,
                fileURL: fileURL,
                content: snapshot.content,
                isModified: true,
                encoding: Self.encodingFromSnapshotName(snapshot.encodingName),
                lineEnding: detectedLineEnding,
                language: detectedLanguage,
                cursorLine: snapshot.cursorLine
            )

            // If the only existing document is an untouched empty "New 1", replace it
            if documents.count == 1,
               let first = documents.first,
               first.fileURL == nil,
               !first.isModified,
               first.content.isEmpty {
                documents = [doc]
                activeDocumentID = doc.id
            } else {
                documents.append(doc)
                activeDocumentID = doc.id
            }

            // Remove snapshot file once recovered into memory
            recoveryManager.removeSnapshot(for: snapshot.documentId)
        }

        // Refresh pending list
        pendingRecoverySnapshots.removeAll(where: { snapshot in
            snapshots.contains(where: { $0.id == snapshot.id })
        })

        if pendingRecoverySnapshots.isEmpty {
            isCrashRecoveryPresented = false
        }
    }

    public func discardRecoverySnapshots(_ snapshots: [RecoverySnapshot]) {
        for snapshot in snapshots {
            recoveryManager.removeSnapshot(for: snapshot.documentId)
        }
        pendingRecoverySnapshots.removeAll(where: { snapshot in
            snapshots.contains(where: { $0.id == snapshot.id })
        })
        if pendingRecoverySnapshots.isEmpty {
            isCrashRecoveryPresented = false
        }
    }

    public func discardAllRecoverySnapshots() {
        recoveryManager.clearAllSnapshots()
        pendingRecoverySnapshots.removeAll()
        isCrashRecoveryPresented = false
    }

    // MARK: - Tab Rename & Color Operations

    public func promptRenameDocument(_ doc: EditorDocument) {
        documentToRename = doc
        renameTabInput = doc.title
        renameTabError = nil
        renameTabColorHex = doc.tagColorHex
        isRenameTabPresented = true
    }

    public func promptRenameActiveDocument() {
        guard let doc = activeDocument else { return }
        promptRenameDocument(doc)
    }

    public func setTabColor(for doc: EditorDocument, colorHex: String?) {
        doc.tagColorHex = colorHex
    }

    public func canMoveDocumentLeft(id: UUID) -> Bool {
        guard let idx = documents.firstIndex(where: { $0.id == id }) else { return false }
        return idx > 0
    }

    public func canMoveDocumentRight(id: UUID) -> Bool {
        guard let idx = documents.firstIndex(where: { $0.id == id }) else { return false }
        return idx + 1 < documents.count
    }

    @discardableResult
    public func moveDocumentLeft(id: UUID) -> Bool {
        guard let idx = documents.firstIndex(where: { $0.id == id }), idx > 0 else {
            return false
        }
        documents.swapAt(idx, idx - 1)
        return true
    }

    @discardableResult
    public func moveDocumentRight(id: UUID) -> Bool {
        guard let idx = documents.firstIndex(where: { $0.id == id }), idx + 1 < documents.count else {
            return false
        }
        documents.swapAt(idx, idx + 1)
        return true
    }

    @discardableResult
    public func applyRenameDocument() -> Bool {
        guard let doc = documentToRename else { return false }
        let trimmed = renameTabInput.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            renameTabError = loc("title_empty_error")
            return false
        }
        guard !trimmed.contains("/"),
              !trimmed.contains("\\"),
              trimmed != ".",
              trimmed != ".." else {
            renameTabError = loc("invalid_filename_error")
            return false
        }

        // Apply updated color tag if modified
        doc.tagColorHex = renameTabColorHex

        // If title hasn't changed, simply close
        if trimmed == doc.title {
            isRenameTabPresented = false
            return true
        }

        // If document is backed by a physical file on disk, rename the actual file
        if let currentURL = doc.fileURL {
            let directory = currentURL.deletingLastPathComponent()
            let newURL = directory.appendingPathComponent(trimmed)
            guard newURL.standardizedFileURL.deletingLastPathComponent() == directory.standardizedFileURL else {
                renameTabError = loc("invalid_filename_error")
                return false
            }

            if newURL.path != currentURL.path && FileManager.default.fileExists(atPath: newURL.path) {
                renameTabError = loc("file_exists_error")
                return false
            }

            do {
                try FileManager.default.moveItem(at: currentURL, to: newURL)
                doc.fileURL = newURL
                doc.title = trimmed
                doc.language = LexerRegistry.shared.detectLanguage(
                    forFilename: trimmed,
                    content: doc.content
                )

                // Update recovery snapshot to reflect new title/path
                recoveryManager.removeSnapshot(for: doc.id)
                if doc.isModified {
                    recoveryManager.saveSnapshot(for: doc)
                }

                isRenameTabPresented = false
                return true
            } catch {
                renameTabError = String(format: loc("rename_failed_error"), error.localizedDescription)
                return false
            }
        } else {
            // Untitled in-memory document
            doc.title = trimmed
            doc.language = LexerRegistry.shared.detectLanguage(
                forFilename: trimmed,
                content: doc.content
            )

            // Update recovery snapshot if modified
            if doc.isModified {
                recoveryManager.saveSnapshot(for: doc)
            }

            isRenameTabPresented = false
            return true
        }
    }

    private static func encodingFromSnapshotName(_ name: String) -> String.Encoding {
        switch name.uppercased() {
        case "UTF-8": return .utf8
        case "UTF-16": return .utf16
        case "UTF-16LE": return .utf16LittleEndian
        case "UTF-16BE": return .utf16BigEndian
        case "UTF-32LE": return .utf32LittleEndian
        case "UTF-32BE": return .utf32BigEndian
        case "ASCII": return .ascii
        case "ISO-8859-1": return .isoLatin1
        case "ISO-8859-2": return .isoLatin2
        case "MAC ROMAN": return .macOSRoman
        case "SHIFT_JIS": return .shiftJIS
        case "EUC-JP": return .japaneseEUC
        case "ISO-2022-JP": return .iso2022JP
        case "WINDOWS-1250": return .windowsCP1250
        case "WINDOWS-1251": return .windowsCP1251
        case "WINDOWS-1252": return .windowsCP1252
        case "WINDOWS-1253": return .windowsCP1253
        case "WINDOWS-1254": return .windowsCP1254
        default: return .utf8
        }
    }
}
