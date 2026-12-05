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

public struct MainEditorView: View {
    @ObservedObject private var documentManager = DocumentManager.appShared

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            NotepadToolbar(documentManager: documentManager)
            NotepadTabBar(documentManager: documentManager)
            findReplaceSection
            editorCoreSection
            NotepadStatusBar(documentManager: documentManager)
        }
        .frame(minWidth: 800, minHeight: 500)
        .sheet(isPresented: $documentManager.isPreferencesPresented) {
            PreferencesView(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isAboutPresented) {
            AboutView(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isFindReplaceDialogPresented) {
            FindReplaceDialogView(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isLuaConsolePresented) {
            LuaConsoleSheet(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isGoToLinePresented) {
            GoToLineSheet(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isToolsDialogPresented) {
            ToolsDialogView(documentManager: documentManager, initialTab: documentManager.toolsDialogTab)
        }
        .sheet(isPresented: $documentManager.isCheckUpdatePresented) {
            CheckUpdateDialogView(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isCrashRecoveryPresented) {
            CrashRecoverySheet(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isRenameTabPresented) {
            RenameTabSheet(documentManager: documentManager)
        }
        .sheet(isPresented: $documentManager.isDocumentComparePresented) {
            DocumentCompareView(documentManager: documentManager)
        }
        .applyDocumentNotifications(manager: documentManager)
        .applyViewTogglesNotifications(manager: documentManager)
        .applyZoomAndSelectionNotifications(manager: documentManager)
        .applyToolAndDialogNotifications(manager: documentManager)
        .onAppear {
            if let appDelegate = NSApp.delegate as? AppDelegate {
                appDelegate.documentManager = documentManager
            }
            documentManager.checkPendingRecoverySnapshots()
        }
    }

    @ViewBuilder
    private var findReplaceSection: some View {
        if documentManager.isFindReplaceBarVisible {
            FindReplaceBar(documentManager: documentManager)
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    @ViewBuilder
    private var editorCoreSection: some View {
        if let doc = documentManager.activeDocument {
            HStack(spacing: 0) {
                if documentManager.isSymbolOutlineVisible {
                    SymbolOutlineSidebar(
                        documentID: doc.id,
                        source: doc.content,
                        languageID: doc.language.id,
                        theme: documentManager.activeTheme,
                        onSelectLine: { line in
                            documentManager.goToLine(line)
                        },
                        onClose: {
                            documentManager.isSymbolOutlineVisible = false
                        }
                    )
                    .frame(minWidth: 190, idealWidth: 230, maxWidth: 320)
                    .frame(maxHeight: .infinity)
                    Divider()
                }

                ScintillaEditorRepresentable(
                    text: Binding(
                        get: { doc.content },
                        set: { doc.content = $0 }
                    ),
                    cursorLine: Binding(
                        get: { doc.cursorLine },
                        set: { doc.cursorLine = $0 }
                    ),
                    cursorColumn: Binding(
                        get: { doc.cursorColumn },
                        set: { doc.cursorColumn = $0 }
                    ),
                    selectionLength: Binding(
                        get: { doc.selectionLength },
                        set: { doc.selectionLength = $0 }
                    ),
                    isModified: Binding(
                        get: { doc.isModified },
                        set: { doc.isModified = $0 }
                    ),
                    fontName: documentManager.fontName,
                    fontSize: documentManager.fontSize,
                    tabIndentSpaces: documentManager.tabIndentSpaces,
                    useSpacesForTab: documentManager.useSpacesForTab,
                    isWordWrapEnabled: documentManager.isWordWrapEnabled,
                    showLineNumbers: documentManager.showLineNumbers,
                    showFolding: documentManager.showFolding,
                    showWhiteSpace: documentManager.showWhiteSpace,
                    showIndentGuides: documentManager.showIndentGuides,
                    isSpellCheckEnabled: documentManager.isSpellCheckEnabled,
                    theme: documentManager.activeTheme,
                    language: doc.language,
                    zoomOffset: doc.zoomOffset,
                    fileURL: doc.fileURL,
                    documentManager: documentManager,
                    onGitBranchUpdated: { branch in
                        doc.gitBranch = branch
                    }
                )
                .id(doc.id)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if documentManager.isMarkdownPreviewVisible {
                    Divider()
                    MarkdownPreviewPane(
                        markdown: doc.content,
                        theme: documentManager.activeTheme,
                        onClose: {
                            documentManager.isMarkdownPreviewVisible = false
                        }
                    )
                    .frame(minWidth: 320, idealWidth: 420, maxWidth: 640)
                    .frame(maxHeight: .infinity)
                }
            }
        } else {
            emptyPlaceholderSection
        }
    }

    @ViewBuilder
    private var emptyPlaceholderSection: some View {
        VStack(spacing: 12) {
            CompatSymbol("doc.text", size: 40)
                .foregroundColor(.secondary)
            Text(loc("no_document_open"))
                .font(.headline)
                .foregroundColor(.secondary)
            Button(loc("create_new_document")) {
                documentManager.newDocument()
            }
            .buttonStyle(ProminentButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(documentManager.activeTheme.backgroundSwiftUIColor)
    }
}

private extension View {
    func applyDocumentNotifications(manager: DocumentManager) -> some View {
        self
            .onReceive(NotificationCenter.default.publisher(for: .notepadNewDocument)) { _ in
                manager.newDocument()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadOpenDocument)) { _ in
                manager.promptOpenDocument()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadSaveDocument)) { _ in
                manager.saveActiveDocument()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadSaveAsDocument)) { _ in
                if let doc = manager.activeDocument {
                    manager.promptSaveAs(for: doc)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadSaveAllDocuments)) { _ in
                manager.saveAllDocuments()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadCloseTab)) { _ in
                if let id = manager.activeDocumentID {
                    manager.closeDocument(id: id)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadCloseAllTabs)) { _ in
                manager.closeAllDocuments()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadRenameTab)) { _ in
                manager.promptRenameActiveDocument()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleFind)) { _ in
                manager.findDialogTab = 0
                manager.isFindReplaceDialogPresented = true
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowFindDialog)) { _ in
                manager.findDialogTab = 0
                manager.isFindReplaceDialogPresented = true
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowReplaceDialog)) { _ in
                manager.findDialogTab = 1
                manager.isFindReplaceDialogPresented = true
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowMarkDialog)) { _ in
                manager.findDialogTab = 2
                manager.isFindReplaceDialogPresented = true
            }
    }

    func applyViewTogglesNotifications(manager: DocumentManager) -> some View {
        self
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleWordWrap)) { _ in
                manager.isWordWrapEnabled.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleLineNumbers)) { _ in
                manager.showLineNumbers.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleFolding)) { _ in
                manager.showFolding.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleWhiteSpace)) { _ in
                manager.showWhiteSpace.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleIndentGuides)) { _ in
                manager.showIndentGuides.toggle()
            }
    }

    func applyZoomAndSelectionNotifications(manager: DocumentManager) -> some View {
        self
            .onReceive(NotificationCenter.default.publisher(for: .notepadZoomIn)) { _ in
                if let doc = manager.activeDocument {
                    doc.zoomOffset = min(20, doc.zoomOffset + 1)
                    manager.objectWillChange.send()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadZoomOut)) { _ in
                if let doc = manager.activeDocument {
                    doc.zoomOffset = max(-10, doc.zoomOffset - 1)
                    manager.objectWillChange.send()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadResetZoom)) { _ in
                if let doc = manager.activeDocument {
                    doc.zoomOffset = 0
                    manager.objectWillChange.send()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadSelectLanguage)) { notif in
                if let lang = notif.userInfo?["language"] as? LanguageDefinition {
                    manager.activeDocument?.language = lang
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadSelectTheme)) { notif in
                if let theme = notif.userInfo?["theme"] as? Theme {
                    manager.activeTheme = theme
                }
            }
    }

    func applyToolAndDialogNotifications(manager: DocumentManager) -> some View {
        self
            .onReceive(NotificationCenter.default.publisher(for: .notepadSetLineEnding)) { notif in
                if let ending = notif.userInfo?["ending"] as? LineEnding {
                    manager.setLineEnding(ending)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadSetEncoding)) { notif in
                if let encoding = notif.userInfo?["encoding"] as? String.Encoding {
                    manager.setEncoding(encoding)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleLuaConsole)) { _ in
                manager.isLuaConsolePresented.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowPreferences)) { _ in
                manager.isPreferencesPresented = true
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowAbout)) { _ in
                manager.isAboutPresented = true
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowTools)) { notif in
                let tab = notif.userInfo?["tab"] as? Int ?? 0
                manager.openToolsDialog(tab: tab)
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowCheckUpdate)) { _ in
                manager.showCheckForUpdates()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadShowDocumentCompare)) { _ in
                manager.openCompare()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleMarkdownPreview)) { _ in
                manager.isMarkdownPreviewVisible.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleSymbolOutline)) { _ in
                manager.isSymbolOutlineVisible.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadToggleSpellCheck)) { _ in
                manager.isSpellCheckEnabled.toggle()
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadQuitApp)) { _ in
                NSApp.terminate(nil)
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadUseSelectionForFind)) { notif in
                if let q = notif.userInfo?["query"] as? String, !q.isEmpty {
                    manager.searchQuery = q
                    manager.isFindReplaceBarVisible = true
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .notepadPromptGoToLine)) { _ in
                manager.promptGoToLine()
            }
    }
}

public struct GoToLineSheet: View {
    @ObservedObject var documentManager: DocumentManager

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(loc("go_to_line"))
                .font(.headline)

            HStack {
                Text(loc("line_number"))
                    .font(.subheadline)
                TextField("Line", text: $documentManager.targetLineInput)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 100)
            }

            HStack {
                Spacer()
                Button(loc("cancel")) {
                    documentManager.isGoToLinePresented = false
                }
                Button(loc("ok")) {
                    if let line = Int(documentManager.targetLineInput.trimmingCharacters(in: .whitespaces)) {
                        documentManager.goToLine(line)
                    }
                    documentManager.isGoToLinePresented = false
                }
                .compatDefaultAction()
            }
        }
        .padding(20)
        .frame(width: 280)
        .background(Color(NSColor.windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
