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

private final class SpellingMenuPayload: NSObject {
    let miss: MisspelledRange
    let suggestion: String?

    init(miss: MisspelledRange, suggestion: String? = nil) {
        self.miss = miss
        self.suggestion = suggestion
    }
}

private let spellDynamicMenuItemTag = 9901

extension ScintillaEditorCoordinator {
    func buildEditorContextMenu() -> NSMenu {
        let menu = NSMenu(title: "Editor Context Menu")
        menu.delegate = self

        // Undo / Redo
        addMenuItem(to: menu, title: loc("undo"), action: #selector(contextUndo), key: "z")
        addMenuItem(to: menu, title: loc("redo"), action: #selector(contextRedo), key: "Z")
        menu.addItem(NSMenuItem.separator())

        // Cut / Copy / Paste / Select All
        addMenuItem(to: menu, title: loc("cut"), action: #selector(contextCut), key: "x")
        addMenuItem(to: menu, title: loc("copy_action"), action: #selector(contextCopy), key: "c")
        addMenuItem(to: menu, title: loc("paste"), action: #selector(contextPaste), key: "v")
        addMenuItem(to: menu, title: loc("duplicate_line"), action: #selector(contextDuplicateLine), key: "d")
        addMenuItem(to: menu, title: loc("delete_line"), action: #selector(contextDeleteLine), key: "")
        addMenuItem(to: menu, title: loc("select_all"), action: #selector(contextSelectAll), key: "a")
        menu.addItem(NSMenuItem.separator())

        // Find Submenu
        let findSubmenu = NSMenu(title: loc("find"))
        addMenuItem(to: findSubmenu, title: loc("find_dots"), action: #selector(contextFind), key: "f", icon: "magnifyingglass")
        addMenuItem(
            to: findSubmenu,
            title: loc("replace_dots"),
            action: #selector(contextReplace),
            key: "",
            icon: "arrow.triangle.2.circlepath"
        )
        addMenuItem(
            to: findSubmenu,
            title: loc("mark") + "...",
            action: #selector(contextMark),
            key: "M",
            icon: "bookmark.fill"
        )
        addMenuItem(to: findSubmenu, title: loc("find_next"), action: #selector(contextFindNext), key: "g", icon: "chevron.down")
        addMenuItem(to: findSubmenu, title: loc("find_prev"), action: #selector(contextFindPrev), key: "G", icon: "chevron.up")
        addMenuItem(
            to: findSubmenu,
            title: loc("use_selection_for_find"),
            action: #selector(contextUseSelectionForFind),
            key: "e",
            icon: "character.cursor.ibeam"
        )
        let findParent = NSMenuItem(title: loc("find"), action: nil, keyEquivalent: "")
        findParent.image = symbolImage("magnifyingglass", accessibilityDescription: loc("find"))
        findParent.submenu = findSubmenu
        menu.addItem(findParent)

        // Convert Case Submenu
        let caseSubmenu = NSMenu(title: loc("convert_case"))
        addMenuItem(to: caseSubmenu, title: loc("uppercase"), action: #selector(contextUpper), key: "")
        addMenuItem(to: caseSubmenu, title: loc("lowercase"), action: #selector(contextLower), key: "")
        addMenuItem(to: caseSubmenu, title: loc("capitalize"), action: #selector(contextCapitalize), key: "")
        addMenuItem(to: caseSubmenu, title: loc("invert_case"), action: #selector(contextInvertCase), key: "")
        let caseParent = NSMenuItem(title: loc("convert_case"), action: nil, keyEquivalent: "")
        caseParent.image = symbolImage("textformat", accessibilityDescription: loc("convert_case"))
        caseParent.submenu = caseSubmenu
        menu.addItem(caseParent)
        menu.addItem(NSMenuItem.separator())

        // Navigation & Insert
        addMenuItem(to: menu, title: loc("go_to_line"), action: #selector(contextGoToLine), key: "l", icon: "arrow.right.to.line")
        addMenuItem(
            to: menu,
            title: loc("insert_date_time"),
            action: #selector(contextInsertDateTime),
            key: "",
            icon: "calendar.badge.clock"
        )
        menu.addItem(NSMenuItem.separator())

        // Quick Editor Toggles
        addMenuItem(to: menu, title: loc("toggle_word_wrap"), action: #selector(contextToggleWrap), key: "", icon: "text.word.spacing")
        addMenuItem(to: menu, title: loc("line_numbers"), action: #selector(contextToggleLineNumbers), key: "", icon: "list.number")
        addMenuItem(to: menu, title: loc("code_folding"), action: #selector(contextToggleFolding), key: "", icon: "sidebar.squares.left")

        // Zoom Submenu
        let zoomSubmenu = NSMenu(title: loc("zoom"))
        addMenuItem(to: zoomSubmenu, title: loc("zoom_in"), action: #selector(contextZoomIn), key: "+", icon: "plus.magnifyingglass")
        addMenuItem(to: zoomSubmenu, title: loc("zoom_out"), action: #selector(contextZoomOut), key: "-", icon: "minus.magnifyingglass")
        addMenuItem(to: zoomSubmenu, title: loc("reset_zoom"), action: #selector(contextResetZoom), key: "0", icon: "equal.circle")
        let zoomParent = NSMenuItem(title: loc("zoom"), action: nil, keyEquivalent: "")
        zoomParent.image = symbolImage("magnifyingglass", accessibilityDescription: loc("zoom"))
        zoomParent.submenu = zoomSubmenu
        menu.addItem(zoomParent)
        menu.addItem(NSMenuItem.separator())

        // Lua Console
        let luaItem = NSMenuItem(title: loc("lua_console") + "...", action: #selector(contextLuaConsole), keyEquivalent: "l")
        luaItem.keyEquivalentModifierMask = [.command, .option]
        luaItem.target = self
        menu.addItem(luaItem)

        return menu
    }

    private func symbolImage(_ name: String, accessibilityDescription: String) -> NSImage? {
        if #available(macOS 11.0, *) {
            return NSImage(systemSymbolName: name, accessibilityDescription: accessibilityDescription)
        }
        return nil
    }

    private func addMenuItem(
        to menu: NSMenu,
        title: String,
        action: Selector,
        key: String,
        icon: String? = nil
    ) {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        if let icon = icon {
            item.image = symbolImage(icon, accessibilityDescription: title)
        }
        menu.addItem(item)
    }

    // MARK: - Context Menu Selectors

    @objc func contextUndo() { scintillaView?.message(UInt32(2176)) }
    @objc func contextRedo() { scintillaView?.message(UInt32(2011)) }
    @objc func contextCut() { scintillaView?.message(UInt32(2177)) }
    @objc func contextCopy() { scintillaView?.message(UInt32(2178)) }
    @objc func contextPaste() { scintillaView?.message(UInt32(2179)) }
    @objc func contextDuplicateLine() { scintillaView?.message(UInt32(2404)) }
    @objc func contextDeleteLine() { scintillaView?.message(UInt32(2338)) }
    @objc func contextSelectAll() { scintillaView?.message(UInt32(2013)) }

    @objc func contextFind() {
        NotificationCenter.default.post(name: .notepadShowFindDialog, object: nil)
    }
    @objc func contextReplace() {
        NotificationCenter.default.post(name: .notepadShowReplaceDialog, object: nil)
    }
    @objc func contextMark() {
        NotificationCenter.default.post(name: .notepadShowMarkDialog, object: nil)
    }
    @objc func contextFindNext() {
        NotificationCenter.default.post(name: .notepadFindNext, object: nil)
    }
    @objc func contextFindPrev() {
        NotificationCenter.default.post(name: .notepadFindPrevious, object: nil)
    }
    @objc func contextUseSelectionForFind() {
        NotificationCenter.default.post(name: .notepadUseSelectionForFind, object: nil)
    }

    @objc func contextUpper() {
        NotificationCenter.default.post(name: .notepadMakeUpperCase, object: nil)
    }
    @objc func contextLower() {
        NotificationCenter.default.post(name: .notepadMakeLowerCase, object: nil)
    }
    @objc func contextCapitalize() {
        NotificationCenter.default.post(name: .notepadCapitalize, object: nil)
    }
    @objc func contextInvertCase() {
        NotificationCenter.default.post(name: .notepadInvertCase, object: nil)
    }

    @objc func contextGoToLine() {
        NotificationCenter.default.post(name: .notepadPromptGoToLine, object: nil)
    }
    @objc func contextInsertDateTime() {
        NotificationCenter.default.post(name: .notepadInsertDateTime, object: nil)
    }

    @objc func contextToggleWrap() {
        NotificationCenter.default.post(name: .notepadToggleWordWrap, object: nil)
    }
    @objc func contextToggleLineNumbers() {
        NotificationCenter.default.post(name: .notepadToggleLineNumbers, object: nil)
    }
    @objc func contextToggleFolding() {
        NotificationCenter.default.post(name: .notepadToggleFolding, object: nil)
    }

    @objc func contextZoomIn() {
        NotificationCenter.default.post(name: .notepadZoomIn, object: nil)
    }
    @objc func contextZoomOut() {
        NotificationCenter.default.post(name: .notepadZoomOut, object: nil)
    }
    @objc func contextResetZoom() {
        NotificationCenter.default.post(name: .notepadResetZoom, object: nil)
    }

    @objc func contextLuaConsole() {
        NotificationCenter.default.post(name: .notepadToggleLuaConsole, object: nil)
    }

    // MARK: - NSMenuDelegate Dynamic Spellcheck Items

    public func menuNeedsUpdate(_ menu: NSMenu) {
        menu.items
            .filter { $0.tag == spellDynamicMenuItemTag }
            .forEach { menu.removeItem($0) }

        guard parent.isSpellCheckEnabled,
              let view = scintillaView,
              let miss = misspellingAtContextClick(in: view) else {
            return
        }

        var insertIndex = 0
        let suggestions = Array(spellCheckService.suggestions(for: miss.word).prefix(5))
        if !suggestions.isEmpty {
            for replacement in suggestions {
                let item = NSMenuItem(
                    title: replacement,
                    action: #selector(contextApplySpellingSuggestion(_:)),
                    keyEquivalent: ""
                )
                item.target = self
                item.tag = spellDynamicMenuItemTag
                item.representedObject = SpellingMenuPayload(miss: miss, suggestion: replacement)
                menu.insertItem(item, at: insertIndex)
                insertIndex += 1
            }
            let sep = NSMenuItem.separator()
            sep.tag = spellDynamicMenuItemTag
            menu.insertItem(sep, at: insertIndex)
            insertIndex += 1
        }

        let ignoreItem = NSMenuItem(
            title: loc("ignore_spelling"),
            action: #selector(contextIgnoreSpelling(_:)),
            keyEquivalent: ""
        )
        ignoreItem.target = self
        ignoreItem.tag = spellDynamicMenuItemTag
        ignoreItem.representedObject = SpellingMenuPayload(miss: miss)
        menu.insertItem(ignoreItem, at: insertIndex)
        insertIndex += 1

        let learnItem = NSMenuItem(
            title: loc("learn_spelling"),
            action: #selector(contextLearnSpelling(_:)),
            keyEquivalent: ""
        )
        learnItem.target = self
        learnItem.tag = spellDynamicMenuItemTag
        learnItem.representedObject = SpellingMenuPayload(miss: miss)
        menu.insertItem(learnItem, at: insertIndex)
        insertIndex += 1

        let bottomSep = NSMenuItem.separator()
        bottomSep.tag = spellDynamicMenuItemTag
        menu.insertItem(bottomSep, at: insertIndex)
    }

    private func misspellingAtContextClick(in view: ScintillaView) -> MisspelledRange? {
        var targetPos = view.message(UInt32(SCI_GETCURRENTPOS))
        if let event = NSApp.currentEvent,
           event.type == .rightMouseDown || event.type == .leftMouseDown {
            let contentView = view.scrollView?.documentView ?? view
            let docPoint = contentView.convert(event.locationInWindow, from: nil)
            let scrollOrigin = view.scrollView?.contentView.bounds.origin ?? .zero
            let viewportX = max(0, Int(docPoint.x - scrollOrigin.x))
            let viewportY = max(0, Int(docPoint.y - scrollOrigin.y))
            let clickPos = view.message(
                SciMsg.positionFromPointClose,
                wParam: UInt(viewportX),
                lParam: viewportY
            )
            if clickPos >= 0 {
                targetPos = clickPos
            }
        }
        return cachedMisspellings.first {
            targetPos >= $0.byteLocation && targetPos <= $0.byteLocation + $0.byteLength
        }
    }

    @objc private func contextApplySpellingSuggestion(_ sender: NSMenuItem) {
        guard let view = scintillaView,
              let payload = sender.representedObject as? SpellingMenuPayload,
              let suggestion = payload.suggestion else {
            return
        }
        view.message(SciMsg.beginUndoAction)
        view.message(SciMsg.setTargetStart, wParam: UInt(payload.miss.byteLocation))
        view.message(SciMsg.setTargetEnd, wParam: UInt(payload.miss.byteLocation + payload.miss.byteLength))
        suggestion.withCString { cStr in
            _ = view.message(
                SciMsg.replaceTarget,
                wParam: UInt(suggestion.utf8.count),
                lParam: Int(bitPattern: cStr)
            )
        }
        view.message(SciMsg.endUndoAction)
        scheduleSpellCheck(immediate: true)
    }

    @objc private func contextIgnoreSpelling(_ sender: NSMenuItem) {
        guard let payload = sender.representedObject as? SpellingMenuPayload else { return }
        spellCheckService.ignoreWord(payload.miss.word)
        scheduleSpellCheck(immediate: true)
    }

    @objc private func contextLearnSpelling(_ sender: NSMenuItem) {
        guard let payload = sender.representedObject as? SpellingMenuPayload else { return }
        spellCheckService.learnWord(payload.miss.word)
        scheduleSpellCheck(immediate: true)
    }
}
