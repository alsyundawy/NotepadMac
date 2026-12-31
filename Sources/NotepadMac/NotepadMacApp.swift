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
import AppKit

extension Notification.Name {
    public static let notepadNewDocument = Notification.Name("notepadNewDocument")
    public static let notepadOpenDocument = Notification.Name("notepadOpenDocument")
    public static let notepadSaveDocument = Notification.Name("notepadSaveDocument")
    public static let notepadSaveAsDocument = Notification.Name("notepadSaveAsDocument")
    public static let notepadSaveAllDocuments = Notification.Name("notepadSaveAllDocuments")
    public static let notepadCloseTab = Notification.Name("notepadCloseTab")
    public static let notepadCloseAllTabs = Notification.Name("notepadCloseAllTabs")
    public static let notepadPageSetup = Notification.Name("notepadPageSetup")
    public static let notepadPrint = Notification.Name("notepadPrint")

    public static let notepadUndo = Notification.Name("notepadUndo")
    public static let notepadRedo = Notification.Name("notepadRedo")
    public static let notepadCut = Notification.Name("notepadCut")
    public static let notepadCopy = Notification.Name("notepadCopy")
    public static let notepadPaste = Notification.Name("notepadPaste")
    public static let notepadSelectAll = Notification.Name("notepadSelectAll")
    public static let notepadIndent = Notification.Name("notepadIndent")
    public static let notepadOutdent = Notification.Name("notepadOutdent")
    public static let notepadDuplicateLine = Notification.Name("notepadDuplicateLine")
    public static let notepadDeleteLine = Notification.Name("notepadDeleteLine")
    public static let notepadInsertDateTime = Notification.Name("notepadInsertDateTime")
    public static let notepadMakeUpperCase = Notification.Name("notepadMakeUpperCase")
    public static let notepadMakeLowerCase = Notification.Name("notepadMakeLowerCase")
    public static let notepadCapitalize = Notification.Name("notepadCapitalize")
    public static let notepadInvertCase = Notification.Name("notepadInvertCase")
    public static let notepadGoToLine = Notification.Name("notepadGoToLine")
    public static let notepadPromptGoToLine = Notification.Name("notepadPromptGoToLine")

    public static let notepadToggleFind = Notification.Name("notepadToggleFind")
    public static let notepadShowFindDialog = Notification.Name("notepadShowFindDialog")
    public static let notepadShowReplaceDialog = Notification.Name("notepadShowReplaceDialog")
    public static let notepadShowMarkDialog = Notification.Name("notepadShowMarkDialog")
    public static let notepadFindNext = Notification.Name("notepadFindNext")
    public static let notepadFindPrevious = Notification.Name("notepadFindPrevious")
    public static let notepadReplaceNext = Notification.Name("notepadReplaceNext")
    public static let notepadReplaceAll = Notification.Name("notepadReplaceAll")
    public static let notepadCountOccurrences = Notification.Name("notepadCountOccurrences")
    public static let notepadMarkAll = Notification.Name("notepadMarkAll")
    public static let notepadClearMarks = Notification.Name("notepadClearMarks")
    public static let notepadCopyMarkedText = Notification.Name("notepadCopyMarkedText")
    public static let notepadUseSelectionForFind = Notification.Name("notepadUseSelectionForFind")
    public static let notepadSearchStatusUpdate = Notification.Name("notepadSearchStatusUpdate")

    public static let notepadToggleWordWrap = Notification.Name("notepadToggleWordWrap")
    public static let notepadToggleLineNumbers = Notification.Name("notepadToggleLineNumbers")
    public static let notepadToggleFolding = Notification.Name("notepadToggleFolding")
    public static let notepadToggleWhiteSpace = Notification.Name("notepadToggleWhiteSpace")
    public static let notepadToggleIndentGuides = Notification.Name("notepadToggleIndentGuides")
    public static let notepadToggleMarkdownPreview = Notification.Name("notepadToggleMarkdownPreview")
    public static let notepadToggleSymbolOutline = Notification.Name("notepadToggleSymbolOutline")
    public static let notepadToggleSpellCheck = Notification.Name("notepadToggleSpellCheck")
    public static let notepadZoomIn = Notification.Name("notepadZoomIn")
    public static let notepadZoomOut = Notification.Name("notepadZoomOut")
    public static let notepadResetZoom = Notification.Name("notepadResetZoom")

    public static let notepadSelectLanguage = Notification.Name("notepadSelectLanguage")
    public static let notepadSelectTheme = Notification.Name("notepadSelectTheme")
    public static let notepadSetLineEnding = Notification.Name("notepadSetLineEnding")
    public static let notepadSetEncoding = Notification.Name("notepadSetEncoding")
    public static let notepadToggleLuaConsole = Notification.Name("notepadToggleLuaConsole")
    public static let notepadShowPreferences = Notification.Name("notepadShowPreferences")
    public static let notepadShowAbout = Notification.Name("notepadShowAbout")
    public static let notepadShowTools = Notification.Name("notepadShowTools")
    public static let notepadShowCheckUpdate = Notification.Name("notepadShowCheckUpdate")
    public static let notepadShowDocumentCompare = Notification.Name("notepadShowDocumentCompare")
    public static let notepadRenameTab = Notification.Name("notepadRenameTab")
    public static let notepadQuitApp = Notification.Name("notepadQuitApp")
}

@main
enum NotepadMacEntryPoint {
    static func main() {
        if #available(macOS 11.0, *) {
            NotepadMacApp.main()
        } else {
            CatalinaAppRunner.run()
        }
    }
}

@available(macOS 11.0, *)
struct NotepadMacApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            MainEditorView()
                .onOpenURL { url in
                    appDelegate.handleExternalURLs([url])
                }
                .handlesExternalEvents(preferring: ["*"], allowing: ["*"])
        }
        .handlesExternalEvents(matching: ["*"])
        .windowStyle(DefaultWindowStyle())
        .commands {
            AppMenuCommands()
            FileMenuCommands()
            EditMenuCommands()
            FormatMenuCommands()
            ViewMenuCommands()
            ExtraMenuCommands()
        }
    }
}

private final class CatalinaMenuTarget: NSObject {
    static let shared = CatalinaMenuTarget()

    @objc func dispatchMenuNotification(_ sender: NSMenuItem) {
        guard let name = sender.representedObject as? Notification.Name else { return }
        NotificationCenter.default.post(name: name, object: nil)
    }
}

private enum CatalinaAppRunner {
    private static let retainedDelegate = AppDelegate()
    private static var mainWindow: NSWindow?

    static func run() {
        let app = NSApplication.shared
        app.delegate = retainedDelegate
        retainedDelegate.attach(documentManager: DocumentManager.appShared)
        app.setActivationPolicy(.regular)
        app.mainMenu = buildMainMenu()

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 1180, height: 760),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = AppMetadata.appName
        window.center()
        window.delegate = retainedDelegate
        window.contentViewController = NSHostingController(rootView: MainEditorView())
        window.makeKeyAndOrderFront(nil)
        mainWindow = window

        app.activate(ignoringOtherApps: true)
        app.run()
    }

    private static func buildMainMenu() -> NSMenu {
        let mainMenu = NSMenu()

        // App Menu
        let appMenuItem = NSMenuItem()
        mainMenu.addItem(appMenuItem)
        let appMenu = NSMenu()
        appMenu.addItem(item(loc("about"), .notepadShowAbout, ""))
        appMenu.addItem(item(loc("check_updates"), .notepadShowCheckUpdate, ""))
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(item(loc("preferences") + "...", .notepadShowPreferences, ","))
        appMenu.addItem(NSMenuItem.separator())
        appMenu.addItem(NSMenuItem(
            title: loc("quit"),
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        ))
        appMenuItem.submenu = appMenu

        // File Menu
        let fileItem = NSMenuItem()
        mainMenu.addItem(fileItem)
        let fileMenu = NSMenu(title: loc("file_menu"))
        fileMenu.addItem(item(loc("new_document"), .notepadNewDocument, "n"))
        fileMenu.addItem(item(loc("open_file"), .notepadOpenDocument, "o"))
        fileMenu.addItem(NSMenuItem.separator())
        fileMenu.addItem(item(loc("close_tab"), .notepadCloseTab, "w"))
        fileMenu.addItem(item(loc("close_all_tabs"), .notepadCloseAllTabs, "w", [.command, .option]))
        fileMenu.addItem(item(loc("rename_tab") + "...", .notepadRenameTab, "R"))
        fileMenu.addItem(NSMenuItem.separator())
        fileMenu.addItem(item(loc("save"), .notepadSaveDocument, "s"))
        fileMenu.addItem(item(loc("save_as"), .notepadSaveAsDocument, "S"))
        fileMenu.addItem(item(loc("save_all"), .notepadSaveAllDocuments, "s", [.command, .option]))
        fileMenu.addItem(NSMenuItem.separator())
        fileMenu.addItem(item(loc("page_setup"), .notepadPageSetup, "P"))
        fileMenu.addItem(item(loc("print"), .notepadPrint, "p"))
        fileItem.submenu = fileMenu

        // Edit & Search Menu
        let editItem = NSMenuItem()
        mainMenu.addItem(editItem)
        let editMenu = NSMenu(title: loc("edit_menu"))
        editMenu.addItem(item(loc("undo"), .notepadUndo, "z"))
        editMenu.addItem(item(loc("redo"), .notepadRedo, "Z"))
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(item(loc("cut"), .notepadCut, "x"))
        editMenu.addItem(item(loc("copy_action"), .notepadCopy, "c"))
        editMenu.addItem(item(loc("paste"), .notepadPaste, "v"))
        editMenu.addItem(item(loc("duplicate_line"), .notepadDuplicateLine, "d"))
        editMenu.addItem(item(loc("delete_line"), .notepadDeleteLine, "k", [.command, .shift]))
        editMenu.addItem(item(loc("select_all"), .notepadSelectAll, "a"))
        editMenu.addItem(item(loc("date_time"), .notepadInsertDateTime, "\u{F708}", []))
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(item(loc("check_spelling_while_typing"), .notepadToggleSpellCheck, ";", [.command, .option]))
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(item(loc("find_dots"), .notepadShowFindDialog, "f"))
        editMenu.addItem(item(loc("replace_dots"), .notepadShowReplaceDialog, "f", [.command, .option]))
        editMenu.addItem(item(loc("mark") + "...", .notepadShowMarkDialog, "M"))
        editMenu.addItem(item(loc("find_bar"), .notepadToggleFind, "F"))
        editMenu.addItem(NSMenuItem.separator())
        editMenu.addItem(item(loc("find_next"), .notepadFindNext, "g"))
        editMenu.addItem(item(loc("find_prev"), .notepadFindPrevious, "G"))
        editMenu.addItem(item(loc("use_selection_for_find"), .notepadUseSelectionForFind, "e"))
        editMenu.addItem(item(loc("go_to_line"), .notepadPromptGoToLine, "l"))
        editItem.submenu = editMenu

        // Format Menu
        let formatItem = NSMenuItem()
        mainMenu.addItem(formatItem)
        let formatMenu = NSMenu(title: loc("format"))
        formatMenu.addItem(item(loc("uppercase"), .notepadMakeUpperCase, "U"))
        formatMenu.addItem(item(loc("lowercase"), .notepadMakeLowerCase, "u", [.command, .option]))
        formatMenu.addItem(item(loc("capitalize"), .notepadCapitalize, ""))
        formatMenu.addItem(item(loc("invert_case"), .notepadInvertCase, ""))
        formatMenu.addItem(NSMenuItem.separator())
        formatMenu.addItem(item(loc("word_wrap"), .notepadToggleWordWrap, "z", [.option]))
        formatItem.submenu = formatMenu

        // View Menu
        let viewItem = NSMenuItem()
        mainMenu.addItem(viewItem)
        let viewMenu = NSMenu(title: loc("view"))
        viewMenu.addItem(item(loc("line_numbers"), .notepadToggleLineNumbers, ""))
        viewMenu.addItem(item(loc("code_folding"), .notepadToggleFolding, ""))
        viewMenu.addItem(item(loc("white_space"), .notepadToggleWhiteSpace, ""))
        viewMenu.addItem(item(loc("indent_guides"), .notepadToggleIndentGuides, ""))
        viewMenu.addItem(item(loc("markdown_preview"), .notepadToggleMarkdownPreview, "m", [.command, .option]))
        viewMenu.addItem(item(loc("symbol_outline"), .notepadToggleSymbolOutline, "o", [.command, .option]))
        viewMenu.addItem(NSMenuItem.separator())
        viewMenu.addItem(item(loc("zoom_in"), .notepadZoomIn, "+"))
        viewMenu.addItem(item(loc("zoom_out"), .notepadZoomOut, "-"))
        viewMenu.addItem(item(loc("reset_zoom"), .notepadResetZoom, "0"))
        viewItem.submenu = viewMenu

        // Tools & Lua Menu
        let toolsItem = NSMenuItem()
        mainMenu.addItem(toolsItem)
        let toolsMenu = NSMenu(title: loc("tools"))
        toolsMenu.addItem(item(loc("tools_hub"), .notepadShowTools, "t", [.control, .command]))
        toolsMenu.addItem(item(loc("lua_console"), .notepadToggleLuaConsole, "l", [.command, .option]))
        toolsMenu.addItem(item(loc("compare_documents") + "...", .notepadShowDocumentCompare, ""))
        toolsItem.submenu = toolsMenu

        // Help Menu
        let helpItem = NSMenuItem()
        mainMenu.addItem(helpItem)
        let helpMenu = NSMenu(title: loc("notepad_help"))
        helpMenu.addItem(item(loc("about"), .notepadShowAbout, ""))
        helpMenu.addItem(item(loc("check_updates"), .notepadShowCheckUpdate, ""))
        helpMenu.addItem(item(loc("keyboard_shortcuts"), .notepadShowPreferences, ""))
        helpItem.submenu = helpMenu

        return mainMenu
    }

    private static func item(
        _ title: String,
        _ notif: Notification.Name,
        _ key: String,
        _ modifiers: NSEvent.ModifierFlags? = nil
    ) -> NSMenuItem {
        let mi = NSMenuItem(
            title: title,
            action: #selector(CatalinaMenuTarget.dispatchMenuNotification(_:)),
            keyEquivalent: key
        )
        if let modifiers {
            mi.keyEquivalentModifierMask = modifiers
        }
        mi.target = CatalinaMenuTarget.shared
        mi.representedObject = notif
        return mi
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    weak var documentManager: DocumentManager?
    private var pendingExternalURLs: [URL] = []

    var activeManager: DocumentManager? {
        documentManager ?? DocumentManager.mainInstance ?? DocumentManager.appShared
    }

    func attach(documentManager: DocumentManager) {
        self.documentManager = documentManager
        if !pendingExternalURLs.isEmpty {
            drainPendingExternalURLs()
        }
    }

    func handleExternalURLs(_ urls: [URL]) {
        let fileURLs = urls.filter(\.isFileURL)
        guard !fileURLs.isEmpty else { return }

        let enqueueAndFlush = { [weak self] in
            guard let self else { return }
            for url in fileURLs where !self.pendingExternalURLs.contains(url) {
                self.pendingExternalURLs.append(url)
            }
            if self.documentManager == nil, let manager = self.activeManager {
                self.documentManager = manager
            }
            self.drainPendingExternalURLs()
        }

        if Thread.isMainThread {
            enqueueAndFlush()
        } else {
            DispatchQueue.main.async(execute: enqueueAndFlush)
        }
    }

    private func drainPendingExternalURLs() {
        guard !pendingExternalURLs.isEmpty,
              let manager = activeManager else {
            return
        }
        let queued = pendingExternalURLs
        pendingExternalURLs.removeAll()
        if manager.openExternalDocuments(from: queued) > 0 {
            activatePrimaryWindow()
        }
    }

    private func activatePrimaryWindow() {
        NSApp.activate(ignoringOtherApps: true)
        if let win = NSApp.windows.first(where: { $0.isVisible || $0.isMiniaturized }) ?? NSApp.mainWindow {
            if win.isMiniaturized {
                win.deminiaturize(nil)
            }
            win.makeKeyAndOrderFront(nil)
        }
    }

    private func openCommandLineArgumentsIfNeeded() {
        guard !DocumentManager.isHeadlessTesting else { return }
        let fileURLs: [URL] = CommandLine.arguments.dropFirst().compactMap { arg in
            guard !arg.hasPrefix("-") else { return nil }
            let url = URL(fileURLWithPath: arg).standardizedFileURL
            var isDirectory: ObjCBool = false
            guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
                  !isDirectory.boolValue else {
                return nil
            }
            return url
        }
        if !fileURLs.isEmpty {
            handleExternalURLs(fileURLs)
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWindowDidBecomeKey(_:)),
            name: NSWindow.didBecomeKeyNotification,
            object: nil
        )

        openCommandLineArgumentsIfNeeded()
        drainPendingExternalURLs()
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        handleExternalURLs(urls)
    }

    func application(_ sender: NSApplication, openFile filename: String) -> Bool {
        let url = URL(fileURLWithPath: filename)
        handleExternalURLs([url])
        return true
    }

    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        let urls = filenames.map { URL(fileURLWithPath: $0) }
        handleExternalURLs(urls)
        sender.reply(toOpenOrPrint: .success)
    }

    func application(_ sender: NSApplication, openTempFile filename: String) -> Bool {
        let url = URL(fileURLWithPath: filename)
        handleExternalURLs([url])
        return true
    }

    @objc private func handleWindowDidBecomeKey(_ notif: Notification) {
        if let window = notif.object as? NSWindow, window.delegate == nil {
            window.delegate = self
        }
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard let manager = activeManager else { return true }
        for doc in manager.documents where doc.isModified {
            manager.activeDocumentID = doc.id
            if !manager.confirmCloseDocument(doc, window: sender) {
                return false
            }
        }
        return true
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let manager = activeManager else { return .terminateNow }
        for doc in manager.documents where doc.isModified {
            manager.activeDocumentID = doc.id
            if !manager.confirmCloseDocument(doc) {
                return .terminateCancel
            }
        }
        return .terminateNow
    }

    func applicationShouldTerminateAfterLastWindowClosed(
        _ sender: NSApplication
    ) -> Bool {
        true
    }
}
