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
import Combine
import SwiftUI

// MARK: - SF Symbol Compatibility (macOS 10.15 Catalina+)

/// Renders native SF Symbols on macOS 11+ and crisp fallback vector glyphs on macOS 10.15 Catalina.
public struct CompatSymbol: View {
    public let systemName: String
    public let size: CGFloat
    public let weight: Font.Weight

    public init(_ systemName: String, size: CGFloat = 12, weight: Font.Weight = .regular) {
        self.systemName = systemName
        self.size = size
        self.weight = weight
    }

    public var body: some View {
        if #available(macOS 11.0, *) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: weight))
                .accessibility(hidden: true)
        } else {
            Text(Self.catalinaGlyph(for: systemName))
                .font(.system(size: size, weight: weight))
        }
    }

    private static func catalinaGlyph(for symbol: String) -> String {
        switch symbol {
        case "plus": return "+"
        case "xmark", "xmark.square", "xmark.square.fill": return "✕"
        case "xmark.circle": return "⊗"
        case "slash.circle": return "⊘"
        case "checkmark", "checkmark.circle", "checkmark.seal": return "✓"
        case "magnifyingglass", "doc.text.magnifyingglass": return "⌕"
        case "plus.magnifyingglass": return "⊕"
        case "minus.magnifyingglass": return "⊖"
        case "arrow.triangle.2.circlepath", "arrow.counterclockwise.circle": return "↻"
        case "arrow.up": return "↑"
        case "arrow.down": return "↓"
        case "arrow.right": return "→"
        case "arrow.left.arrow.right", "arrow.left.arrow.right.square": return "⇄"
        case "arrow.up.left.and.arrow.down.right": return "⤢"
        case "arrow.uturn.backward": return "↶"
        case "arrow.uturn.forward": return "↷"
        case "arrow.branch": return "⎇"
        case "chevron.up": return "⌃"
        case "chevron.down": return "▾"
        case "chevron.right": return "▸"
        case "chevron.up.chevron.down": return "⇅"
        case "trash": return "🗑"
        case "list.bullet", "list.bullet.indent": return "☰"
        case "lock.fill": return "🔒"
        case "play.fill": return "▶"
        case "terminal", "terminal.fill": return ">_"
        case "bookmark", "bookmark.fill": return "⚑"
        case "doc", "doc.text", "doc.text.fill", "doc.richtext.fill", "doc.badge.plus", "doc.badge.ellipsis":
            return "📄"
        case "folder": return "📁"
        case "square.and.arrow.down", "square.and.arrow.down.on.square.fill": return "💾"
        case "printer": return "🖨"
        case "scissors": return "✂"
        case "doc.on.doc": return "⧉"
        case "doc.on.clipboard": return "📋"
        case "text.word.spacing": return "↵"
        case "paragraphsign": return "¶"
        case "ruler": return "📏"
        case "gearshape", "gearshape.2.fill": return "⚙"
        case "wrench.and.screwdriver": return "🔧"
        case "power": return "⏻"
        case "number": return "#"
        case "info.circle": return "ⓘ"
        case "exclamationmark.triangle.fill": return "⚠"
        case "externaldrive.badge.timemachine": return "💽"
        case "pencil.and.outline": return "✎"
        case "shield.lefthalf.filled": return "🛡"
        case "link": return "🔗"
        case "curlybraces", "curlybraces.square.fill": return "{}"
        case "swift", "c.square.fill", "chevron.left.forwardslash.chevron.right": return "</>"
        case "globe": return "🌐"
        case "moon.stars.fill": return "☾"
        case "hare.fill": return "Go"
        case "bolt.fill": return "⚡"
        case "cylinder.split.1x2.fill": return "DB"
        default: return "•"
        }
    }
}

// MARK: - View Modifiers for Catalina 10.15+ Compatibility

public extension View {
    @ViewBuilder
    func compatHelp(_ text: String) -> some View {
        if #available(macOS 11.0, *) {
            self.help(text)
        } else {
            self
        }
    }

    @ViewBuilder
    func compatDefaultAction() -> some View {
        if #available(macOS 11.0, *) {
            self.keyboardShortcut(.defaultAction)
        } else {
            self
        }
    }

    @ViewBuilder
    func compatCancelAction() -> some View {
        if #available(macOS 11.0, *) {
            self.keyboardShortcut(.cancelAction)
        } else {
            self
        }
    }

    @ViewBuilder
    func compatCommandReturnShortcut() -> some View {
        if #available(macOS 11.0, *) {
            self.keyboardShortcut(.return, modifiers: [.command])
        } else {
            self
        }
    }

    @ViewBuilder
    func compatFocusDisabled() -> some View {
        if #available(macOS 11.0, *) {
            self.focusable(false)
        } else {
            self
        }
    }

    @ViewBuilder
    func compatOnChange<Value: Equatable>(
        of value: Value,
        perform action: @escaping (Value) -> Void
    ) -> some View {
        if #available(macOS 11.0, *) {
            self.onChange(of: value, perform: action)
        } else {
            self.modifier(CatalinaOnChangeModifier(value: value, action: action))
        }
    }
}

private final class CatalinaValueBox<Value> {
    var lastValue: Value?
}

private struct CatalinaOnChangeModifier<Value: Equatable>: ViewModifier {
    let value: Value
    let action: (Value) -> Void
    @State private var box = CatalinaValueBox<Value>()

    func body(content: Content) -> some View {
        content
            .onAppear {
                if box.lastValue == nil {
                    box.lastValue = value
                }
            }
            .onReceive(Just(value)) { current in
                guard let prev = box.lastValue else {
                    box.lastValue = current
                    return
                }
                if prev != current {
                    box.lastValue = current
                    DispatchQueue.main.async {
                        action(current)
                    }
                }
            }
    }
}

// MARK: - Controls Compatibility (ProgressView, TextEditor, ColorPicker, ScrollViewReader, NSMenu)

public struct CompatProgressView: View {
    public init() {}

    public var body: some View {
        if #available(macOS 11.0, *) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
        } else {
            CatalinaSpinner()
                .frame(width: 24, height: 24)
        }
    }
}

private struct CatalinaSpinner: NSViewRepresentable {
    func makeNSView(context: Context) -> NSProgressIndicator {
        let indicator = NSProgressIndicator()
        indicator.style = .spinning
        indicator.controlSize = .regular
        indicator.startAnimation(nil)
        return indicator
    }

    func updateNSView(_ nsView: NSProgressIndicator, context: Context) {}
}

public struct CompatTextEditor: View {
    @Binding public var text: String
    public var font: NSFont

    public init(
        text: Binding<String>,
        font: NSFont = .monospacedSystemFont(ofSize: 12, weight: .regular)
    ) {
        self._text = text
        self.font = font
    }

    public var body: some View {
        if #available(macOS 11.0, *) {
            TextEditor(text: $text)
                .font(Font(font))
        } else {
            CatalinaTextView(text: $text, font: font)
        }
    }
}

private struct CatalinaTextView: NSViewRepresentable {
    @Binding var text: String
    let font: NSFont

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.drawsBackground = false

        let tv = NSTextView()
        tv.isEditable = true
        tv.isRichText = false
        tv.font = font
        tv.backgroundColor = .clear
        tv.textColor = .labelColor
        tv.delegate = context.coordinator
        tv.isVerticallyResizable = true
        tv.isHorizontallyResizable = false
        tv.autoresizingMask = [.width]
        tv.string = text

        scroll.documentView = tv
        return scroll
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let tv = nsView.documentView as? NSTextView else { return }
        if tv.font != font {
            tv.font = font
        }
        if !context.coordinator.isUpdating && tv.string != text {
            tv.string = text
        }
    }

    static func dismantleNSView(_ nsView: NSScrollView, coordinator: Coordinator) {
        (nsView.documentView as? NSTextView)?.delegate = nil
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: CatalinaTextView
        var isUpdating = false

        init(_ parent: CatalinaTextView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            isUpdating = true
            parent.text = tv.string
            isUpdating = false
        }
    }
}

public struct CompatColorPicker: View {
    @Binding public var selection: Color
    public let onSelectColor: (Color) -> Void
    public let onSelectHex: ((String) -> Void)?

    public init(
        selection: Binding<Color>,
        onSelectColor: @escaping (Color) -> Void = { _ in },
        onSelectHex: ((String) -> Void)? = nil
    ) {
        self._selection = selection
        self.onSelectColor = onSelectColor
        self.onSelectHex = onSelectHex
    }

    public var body: some View {
        if #available(macOS 11.0, *) {
            ColorPicker("", selection: Binding(
                get: { selection },
                set: { newColor in
                    selection = newColor
                    onSelectColor(newColor)
                    onSelectHex?(newColor.toHex())
                }
            ), supportsOpacity: false)
            .labelsHidden()
        } else {
            CatalinaColorWell(selection: $selection, onSelectColor: onSelectColor, onSelectHex: onSelectHex)
        }
    }
}

private struct CatalinaColorWell: NSViewRepresentable {
    @Binding var selection: Color
    let onSelectColor: (Color) -> Void
    let onSelectHex: ((String) -> Void)?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSColorWell {
        let well = NSColorWell()
        well.color = Self.resolveNSColor(from: selection)
        well.target = context.coordinator
        well.action = #selector(Coordinator.colorChanged(_:))
        return well
    }

    func updateNSView(_ nsView: NSColorWell, context: Context) {
        context.coordinator.parent = self
        let resolved = Self.resolveNSColor(from: selection)
        if nsView.color != resolved {
            nsView.color = resolved
        }
    }

    private static func resolveNSColor(from color: Color) -> NSColor {
        if #available(macOS 11.0, *) {
            return NSColor(color)
        }
        return NSColor(hex: color.toHex())
    }

    final class Coordinator: NSObject {
        var parent: CatalinaColorWell
        init(_ parent: CatalinaColorWell) { self.parent = parent }

        @objc func colorChanged(_ sender: NSColorWell) {
            let newColor = Color(sender.color)
            parent.selection = newColor
            parent.onSelectColor(newColor)
            parent.onSelectHex?(sender.color.toHex())
        }
    }
}

// MARK: - AppKit NSMenu Compatibility for Catalina & Modern macOS

public struct CompatScrollContainer<ID: Hashable, Content: View>: View {
    private let activeID: ID?
    private let content: () -> Content

    public init(activeID: ID?, @ViewBuilder content: @escaping () -> Content) {
        self.activeID = activeID
        self.content = content
    }

    public var body: some View {
        if #available(macOS 11.0, *) {
            ScrollViewReader { scrollProxy in
                content()
                    .onChange(of: activeID) { newID in
                        if let newID {
                            scrollProxy.scrollTo(newID, anchor: .center)
                        }
                    }
            }
        } else {
            content()
        }
    }
}

public enum CompatMenuItem {
    case action(title: String, checked: Bool = false, handler: () -> Void)
    case submenu(title: String, items: [CompatMenuItem])
    case divider
}

/// Cross-version menu button using AppKit NSMenu cleanly on macOS 10.15 through macOS 26.
public struct CompatMenuButton<Label: View>: View {
    private let itemsBuilder: () -> [CompatMenuItem]
    private let labelBuilder: () -> Label

    public init(
        items: @escaping () -> [CompatMenuItem],
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.itemsBuilder = items
        self.labelBuilder = label
    }

    public var body: some View {
        Button(action: showMenu) {
            labelBuilder()
        }
        .buttonStyle(PlainButtonStyle())
    }

    private func showMenu() {
        let menu = NSMenu()
        populateMenu(menu, with: itemsBuilder())
        if let event = NSApp.currentEvent {
            let view = event.window?.contentView ?? NSApp.keyWindow?.contentView ?? NSView()
            NSMenu.popUpContextMenu(menu, with: event, for: view)
        } else if let contentView = NSApp.keyWindow?.contentView {
            menu.popUp(positioning: nil, at: NSPoint(x: contentView.bounds.midX, y: contentView.bounds.midY), in: contentView)
        }
    }

    private func populateMenu(_ menu: NSMenu, with items: [CompatMenuItem]) {
        for item in items {
            switch item {
            case .divider:
                menu.addItem(NSMenuItem.separator())
            case .action(let title, let checked, let handler):
                let menuItem = NSMenuItem(
                    title: title,
                    action: #selector(CatalinaMenuActionTarget.invoke(_:)),
                    keyEquivalent: ""
                )
                let target = CatalinaMenuActionTarget(handler: handler)
                menuItem.target = target
                menuItem.representedObject = target
                menuItem.state = checked ? .on : .off
                menu.addItem(menuItem)
            case .submenu(let title, let subItems):
                let parentItem = NSMenuItem(title: title, action: nil, keyEquivalent: "")
                let subMenu = NSMenu(title: title)
                populateMenu(subMenu, with: subItems)
                parentItem.submenu = subMenu
                menu.addItem(parentItem)
            }
        }
    }
}

private final class CatalinaMenuActionTarget: NSObject {
    let handler: () -> Void
    init(handler: @escaping () -> Void) { self.handler = handler }

    @objc func invoke(_ sender: NSMenuItem) {
        handler()
    }
}
