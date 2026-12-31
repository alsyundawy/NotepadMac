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
import ScintillaCocoa

enum SciMsg {
    static let setMultipleSelection: UInt32 = 2563
    static let setAdditionalSelectionTyping: UInt32 = 2565
    static let setAdditionalCaretsBlink: UInt32 = 2567
    static let setAdditionalCaretsVisible: UInt32 = 2608
    static let styleSetFont: UInt32 = 2056
    static let styleSetSize: UInt32 = 2055
    static let styleSetFore: UInt32 = 2051
    static let styleSetBack: UInt32 = 2052
    static let styleSetBold: UInt32 = 2053
    static let styleSetItalic: UInt32 = 2054
    static let styleSetEolFilled: UInt32 = 2057
    static let styleSetUnderline: UInt32 = 2059
    static let styleClearAll: UInt32 = 2050
    static let setCaretFore: UInt32 = 2069
    static let setCaretPeriod: UInt32 = 2076
    static let setCaretLineVisible: UInt32 = 2096
    static let setCaretLineBack: UInt32 = 2098
    static let setCaretLineBackAlpha: UInt32 = 2470
    static let setSelBack: UInt32 = 2068
    static let setSelFore: UInt32 = 2067
    static let setAdditionalSelBack: UInt32 = 2601
    static let setAdditionalSelFore: UInt32 = 2600
    static let setMarginBackN: UInt32 = 2250
    static let setFoldMarginColour: UInt32 = 2290
    static let setFoldMarginHiColour: UInt32 = 2291
    static let markerSetFore: UInt32 = 2041
    static let markerSetBack: UInt32 = 2042
    static let indicSetStyle: UInt32 = 2080
    static let indicSetFore: UInt32 = 2082
    static let setIndicatorCurrent: UInt32 = 2500
    static let indicatorFillRange: UInt32 = 2504
    static let indicatorClearRange: UInt32 = 2505
    static let positionFromPointClose: UInt32 = 2023
    static let beginUndoAction: UInt32 = 2078
    static let endUndoAction: UInt32 = 2079
    static let setTargetStart: UInt32 = 2190
    static let setTargetEnd: UInt32 = 2192
    static let replaceTarget: UInt32 = 2194
    static let getLineCount: UInt32 = 2154
}

public struct ScintillaEditorRepresentable: NSViewRepresentable {
    @Binding public var text: String
    @Binding public var cursorLine: Int
    @Binding public var cursorColumn: Int
    @Binding public var selectionLength: Int
    @Binding public var isModified: Bool

    public var fontName: String
    public var fontSize: Int
    public var tabIndentSpaces: Int
    public var useSpacesForTab: Bool
    public var isWordWrapEnabled: Bool
    public var showLineNumbers: Bool
    public var showFolding: Bool
    public var showWhiteSpace: Bool
    public var showIndentGuides: Bool
    public var isSpellCheckEnabled: Bool
    public var theme: Theme
    public var language: LanguageDefinition
    public var zoomOffset: Int
    public var fileURL: URL?
    public var documentManager: DocumentManager?
    public var onGitBranchUpdated: ((String?) -> Void)?

    public init(
        text: Binding<String>,
        cursorLine: Binding<Int>,
        cursorColumn: Binding<Int>,
        selectionLength: Binding<Int>,
        isModified: Binding<Bool>,
        fontName: String = "Menlo",
        fontSize: Int = 13,
        tabIndentSpaces: Int = 4,
        useSpacesForTab: Bool = true,
        isWordWrapEnabled: Bool = false,
        showLineNumbers: Bool = true,
        showFolding: Bool = true,
        showWhiteSpace: Bool = false,
        showIndentGuides: Bool = true,
        isSpellCheckEnabled: Bool = true,
        theme: Theme = .sparkNotepadLight,
        language: LanguageDefinition = LexerRegistry.shared.plainTextLanguage,
        zoomOffset: Int = 0,
        fileURL: URL? = nil,
        documentManager: DocumentManager? = nil,
        onGitBranchUpdated: ((String?) -> Void)? = nil
    ) {
        self._text = text
        self._cursorLine = cursorLine
        self._cursorColumn = cursorColumn
        self._selectionLength = selectionLength
        self._isModified = isModified
        self.fontName = fontName
        self.fontSize = fontSize
        self.tabIndentSpaces = tabIndentSpaces
        self.useSpacesForTab = useSpacesForTab
        self.isWordWrapEnabled = isWordWrapEnabled
        self.showLineNumbers = showLineNumbers
        self.showFolding = showFolding
        self.showWhiteSpace = showWhiteSpace
        self.showIndentGuides = showIndentGuides
        self.isSpellCheckEnabled = isSpellCheckEnabled
        self.theme = theme
        self.language = language
        self.zoomOffset = zoomOffset
        self.fileURL = fileURL
        self.documentManager = documentManager
        self.onGitBranchUpdated = onGitBranchUpdated
    }

    public func makeCoordinator() -> ScintillaEditorCoordinator {
        ScintillaEditorCoordinator(self)
    }

    public static func dismantleNSView(_ view: ScintillaView, coordinator: ScintillaEditorCoordinator) {
        if coordinator.parent.documentManager?.activeEditorCoordinator === coordinator {
            coordinator.parent.documentManager?.activeEditorCoordinator = nil
        }
        view.delegate = nil
        view.menu = nil
        coordinator.scintillaView = nil
    }

    public func makeNSView(context: Context) -> ScintillaView {
        let view = ScintillaView(frame: .zero)
        view.delegate = context.coordinator
        context.coordinator.scintillaView = view
        documentManager?.activeEditorCoordinator = context.coordinator
        view.menu = context.coordinator.buildEditorContextMenu()

        view.appearance = NSAppearance(named: theme.isDark ? .darkAqua : .aqua)

        configureEditorMargins(view: view)
        configureMultiSelection(view: view)
        applyIndentationSettings(view: view)
        context.coordinator.setupHighlightIndicator()
        context.coordinator.setupSpellCheckIndicator()
        applyFont(view: view, fontName: fontName, fontSize: fontSize)
        applyTheme(view: view, theme: theme, language: language)
        applyLanguage(view: view, language: language)

        context.coordinator.lastFontName = fontName
        context.coordinator.lastFontSize = fontSize
        context.coordinator.lastThemeID = theme.id
        context.coordinator.lastLanguageID = language.id
        context.coordinator.lastSpellCheckEnabled = isSpellCheckEnabled
        context.coordinator.lastFileURL = fileURL
        context.coordinator.lastLocaleRawValue = LocalizationManager.shared.currentLanguage.rawValue

        view.setString(text)
        view.message(UInt32(4003), wParam: 0, lParam: -1) // SCI_COLOURISE
        view.message(UInt32(SCI_SETSAVEPOINT))
        view.message(UInt32(SCI_EMPTYUNDOBUFFER))
        context.coordinator.scheduleSpellCheck(immediate: true)
        context.coordinator.scheduleGitGutterRefresh(immediate: true)

        return view
    }

    public func updateNSView(_ view: ScintillaView, context: Context) {
        context.coordinator.parent = self
        documentManager?.activeEditorCoordinator = context.coordinator

        if !context.coordinator.isUpdatingFromScintilla {
            let currentText = view.string() ?? ""
            if currentText != text {
                view.setString(text)
                view.message(UInt32(4003), wParam: 0, lParam: -1) // SCI_COLOURISE
                context.coordinator.scheduleSpellCheck(immediate: true)
                context.coordinator.scheduleGitGutterRefresh(immediate: true)
            }
        }

        if context.coordinator.lastFileURL != fileURL {
            context.coordinator.lastFileURL = fileURL
            context.coordinator.scheduleGitGutterRefresh(immediate: true)
        }

        if context.coordinator.lastSpellCheckEnabled != isSpellCheckEnabled {
            context.coordinator.lastSpellCheckEnabled = isSpellCheckEnabled
            if isSpellCheckEnabled {
                context.coordinator.scheduleSpellCheck(immediate: true)
            } else {
                context.coordinator.clearSpellCheckIndicators(view: view)
            }
        }

        let currentWrap = view.message(UInt32(SCI_GETWRAPMODE))
        let targetWrap = isWordWrapEnabled ? UInt32(SC_WRAP_WORD) : UInt32(SC_WRAP_NONE)
        if currentWrap != targetWrap {
            view.message(UInt32(SCI_SETWRAPMODE), wParam: UInt(targetWrap))
        }

        let lineMarginWidth = showLineNumbers ? calculateLineMarginWidth(view: view) : 0
        view.message(UInt32(SCI_SETMARGINWIDTHN), wParam: 0, lParam: lineMarginWidth)

        let foldMarginWidth = showFolding ? 16 : 0
        view.message(UInt32(SCI_SETMARGINWIDTHN), wParam: 2, lParam: foldMarginWidth)

        let wsMode = showWhiteSpace ? UInt32(1) : UInt32(0) // SCWS_VISIBLEALWAYS : SCWS_INVISIBLE
        view.message(UInt32(2021), wParam: UInt(wsMode)) // SCI_SETVIEWWS
        view.message(UInt32(2356), wParam: showWhiteSpace ? 1 : 0) // SCI_SETVIEWEOL

        let guideMode = showIndentGuides ? UInt32(3) : UInt32(0) // SC_IV_LOOKBOTH : SC_IV_NONE
        view.message(UInt32(2132), wParam: UInt(guideMode)) // SCI_SETINDENTATIONGUIDES

        let currentLocale = LocalizationManager.shared.currentLanguage.rawValue
        if context.coordinator.lastLocaleRawValue != currentLocale {
            view.menu = context.coordinator.buildEditorContextMenu()
            context.coordinator.lastLocaleRawValue = currentLocale
        }

        applyIndentationSettings(view: view)
        updateAppearance(view: view, context: context)
        view.message(UInt32(SCI_SETZOOM), wParam: UInt(bitPattern: zoomOffset))
    }

    private func updateAppearance(view: ScintillaView, context: Context) {
        let fontChanged = context.coordinator.lastFontName != fontName ||
            context.coordinator.lastFontSize != fontSize
        let themeChanged = context.coordinator.lastThemeID != theme.id
        let languageChanged = context.coordinator.lastLanguageID != language.id

        if fontChanged {
            applyFont(view: view, fontName: fontName, fontSize: fontSize)
            context.coordinator.lastFontName = fontName
            context.coordinator.lastFontSize = fontSize
        }

        if themeChanged || languageChanged || fontChanged {
            view.appearance = NSAppearance(named: theme.isDark ? .darkAqua : .aqua)
            applyTheme(view: view, theme: theme, language: language)
            context.coordinator.lastThemeID = theme.id
        }

        if languageChanged {
            applyLanguage(view: view, language: language)
            context.coordinator.lastLanguageID = language.id
        } else if themeChanged {
            view.message(UInt32(4003), wParam: 0, lParam: -1) // SCI_COLOURISE
        }
    }
}

// MARK: - Styling & Lexer Configuration

extension ScintillaEditorRepresentable {
    func configureEditorMargins(view: ScintillaView) {
        view.message(UInt32(SCI_SETMARGINTYPEN), wParam: 0, lParam: Int(SC_MARGIN_NUMBER))
        view.message(UInt32(SCI_SETMARGINWIDTHN), wParam: 0, lParam: 42)
        view.message(UInt32(SCI_SETMARGINSENSITIVEN), wParam: 0, lParam: 0)

        view.message(UInt32(SCI_SETMARGINTYPEN), wParam: 1, lParam: Int(SC_MARGIN_SYMBOL))
        view.message(UInt32(SCI_SETMARGINWIDTHN), wParam: 1, lParam: 14)
        view.message(UInt32(SCI_SETMARGINMASKN), wParam: 1, lParam: 1 << 20)
        view.message(UInt32(SCI_SETMARGINSENSITIVEN), wParam: 1, lParam: 1)

        // Bookmark marker definition (Marker 20)
        view.message(UInt32(SCI_MARKERDEFINE), wParam: 20, lParam: Int(SC_MARK_ROUNDRECT))
        view.message(SciMsg.markerSetFore, wParam: 20, lParam: 0xFFFFFF)
        view.message(SciMsg.markerSetBack, wParam: 20, lParam: 0x00A5FF)

        view.message(UInt32(SCI_SETMARGINTYPEN), wParam: 2, lParam: Int(SC_MARGIN_SYMBOL))
        view.message(UInt32(SCI_SETMARGINWIDTHN), wParam: 2, lParam: 16)
        view.message(
            UInt32(SCI_SETMARGINMASKN),
            wParam: 2,
            lParam: Int(bitPattern: UInt(SC_MASK_FOLDERS))
        )
        view.message(UInt32(SCI_SETMARGINSENSITIVEN), wParam: 2, lParam: 1)
        view.message(UInt32(SCI_SETMARGINCURSORN), wParam: 2, lParam: 1)

        configureFolderMarkers(view: view)
        view.message(UInt32(SCI_SETFOLDFLAGS), wParam: 16, lParam: 0)

        // Margin 3: Git diff gutter (4px bar using markers 21=added, 22=modified, 23=deleted)
        view.message(UInt32(SCI_SETMARGINTYPEN), wParam: 3, lParam: Int(SC_MARGIN_SYMBOL))
        view.message(UInt32(SCI_SETMARGINWIDTHN), wParam: 3, lParam: 4)
        let gitMask = (1 << 21) | (1 << 22) | (1 << 23)
        view.message(UInt32(SCI_SETMARGINMASKN), wParam: 3, lParam: gitMask)
        view.message(UInt32(SCI_SETMARGINSENSITIVEN), wParam: 3, lParam: 0)

        view.message(UInt32(SCI_MARKERDEFINE), wParam: 21, lParam: Int(SC_MARK_FULLRECT))
        view.message(SciMsg.markerSetBack, wParam: 21, lParam: 0x50B93F)
        view.message(UInt32(SCI_MARKERDEFINE), wParam: 22, lParam: Int(SC_MARK_FULLRECT))
        view.message(SciMsg.markerSetBack, wParam: 22, lParam: 0xF6823B)
        view.message(UInt32(SCI_MARKERDEFINE), wParam: 23, lParam: Int(SC_MARK_FULLRECT))
        view.message(SciMsg.markerSetBack, wParam: 23, lParam: 0x4951F8)
    }

    func configureFolderMarkers(view: ScintillaView) {
        let markers: [(Int32, Int32)] = [
            (SC_MARKNUM_FOLDEROPEN, SC_MARK_BOXMINUS),
            (SC_MARKNUM_FOLDER, SC_MARK_BOXPLUS),
            (SC_MARKNUM_FOLDERSUB, SC_MARK_VLINE),
            (SC_MARKNUM_FOLDERTAIL, SC_MARK_LCORNERCURVE),
            (SC_MARKNUM_FOLDEREND, SC_MARK_BOXPLUSCONNECTED),
            (SC_MARKNUM_FOLDEROPENMID, SC_MARK_BOXMINUSCONNECTED),
            (SC_MARKNUM_FOLDERMIDTAIL, SC_MARK_TCORNERCURVE)
        ]
        for (num, mark) in markers {
            view.message(UInt32(SCI_MARKERDEFINE), wParam: UInt(num), lParam: Int(mark))
        }
    }

    func configureMultiSelection(view: ScintillaView) {
        view.message(SciMsg.setMultipleSelection, wParam: 1)
        view.message(SciMsg.setAdditionalSelectionTyping, wParam: 1)
        view.message(SciMsg.setAdditionalCaretsBlink, wParam: 1)
        view.message(SciMsg.setAdditionalCaretsVisible, wParam: 1)
    }

    func applyFont(view: ScintillaView, fontName: String, fontSize: Int) {
        fontName.withCString { cFont in
            _ = view.message(
                SciMsg.styleSetFont,
                wParam: UInt(STYLE_DEFAULT),
                lParam: Int(bitPattern: cFont)
            )
            _ = view.message(
                SciMsg.styleSetFont,
                wParam: UInt(STYLE_LINENUMBER),
                lParam: Int(bitPattern: cFont)
            )
        }
        _ = view.message(SciMsg.styleSetSize, wParam: UInt(STYLE_DEFAULT), lParam: fontSize)
        _ = view.message(
            SciMsg.styleSetSize,
            wParam: UInt(STYLE_LINENUMBER),
            lParam: max(9, fontSize - 1)
        )
    }

    func applyTheme(view: ScintillaView, theme: Theme, language: LanguageDefinition) {
        let bgColor = theme.backgroundColor.scintillaColorRef
        let fgColor = theme.foregroundColor.scintillaColorRef

        view.message(SciMsg.styleSetBack, wParam: UInt(STYLE_DEFAULT), lParam: bgColor)
        view.message(SciMsg.styleSetFore, wParam: UInt(STYLE_DEFAULT), lParam: fgColor)
        view.message(SciMsg.styleClearAll)

        // Restore distinct line-number margin sizing after STYLE_CLEARALL
        _ = view.message(
            SciMsg.styleSetSize,
            wParam: UInt(STYLE_LINENUMBER),
            lParam: max(9, fontSize - 1)
        )

        applyMarginsAndCaretTheme(view: view, theme: theme, baseBgColor: bgColor)
        applySyntaxHighlightTheme(view: view, theme: theme, language: language)
    }

    func applyMarginsAndCaretTheme(
        view: ScintillaView,
        theme: Theme,
        baseBgColor: Int
    ) {
        let caretColor = theme.caretColor.scintillaColorRef
        let selBgColor = theme.selectionColor.scintillaColorRef
        let lineBgColor = theme.lineNumberBgColor.scintillaColorRef
        let lineFgColor = theme.lineNumberFgColor.scintillaColorRef
        let foldBgColor = theme.foldMarginBgColor.scintillaColorRef
        let foldMarker = theme.foldMarkerColor.scintillaColorRef

        view.message(SciMsg.styleSetBack, wParam: UInt(STYLE_LINENUMBER), lParam: lineBgColor)
        view.message(SciMsg.styleSetFore, wParam: UInt(STYLE_LINENUMBER), lParam: lineFgColor)
        view.message(SciMsg.setMarginBackN, wParam: 0, lParam: lineBgColor)
        view.message(SciMsg.setMarginBackN, wParam: 1, lParam: lineBgColor)
        view.message(SciMsg.setMarginBackN, wParam: 2, lParam: foldBgColor)
        view.message(SciMsg.setMarginBackN, wParam: 3, lParam: baseBgColor)

        view.message(SciMsg.setFoldMarginColour, wParam: 1, lParam: foldBgColor)
        view.message(SciMsg.setFoldMarginHiColour, wParam: 1, lParam: foldBgColor)

        view.message(SciMsg.setCaretFore, wParam: UInt(caretColor))
        view.message(SciMsg.setCaretPeriod, wParam: 500)
        view.message(SciMsg.setCaretLineVisible, wParam: 1)

        let caretLineBg = theme.isDark
            ? theme.backgroundColor.blended(withFraction: 0.10, of: .white)?.scintillaColorRef
                ?? baseBgColor
            : theme.backgroundColor.blended(withFraction: 0.05, of: .black)?.scintillaColorRef
                ?? baseBgColor
        view.message(SciMsg.setCaretLineBack, wParam: UInt(caretLineBg))
        view.message(SciMsg.setCaretLineBackAlpha, wParam: 60)

        view.message(SciMsg.setSelBack, wParam: 1, lParam: selBgColor)
        view.message(SciMsg.setSelFore, wParam: 0, lParam: 0)
        view.message(SciMsg.setAdditionalSelBack, wParam: UInt(selBgColor))
        view.message(SciMsg.setAdditionalSelFore, wParam: 0, lParam: 0)

        for marker in [
            SC_MARKNUM_FOLDEROPEN, SC_MARKNUM_FOLDER, SC_MARKNUM_FOLDERSUB,
            SC_MARKNUM_FOLDERTAIL, SC_MARKNUM_FOLDEREND, SC_MARKNUM_FOLDEROPENMID,
            SC_MARKNUM_FOLDERMIDTAIL
        ] {
            view.message(SciMsg.markerSetBack, wParam: UInt(marker), lParam: foldBgColor)
            view.message(SciMsg.markerSetFore, wParam: UInt(marker), lParam: foldMarker)
        }
    }

    func applyLanguage(view: ScintillaView, language: LanguageDefinition) {
        language.lexerID.withCString { cLexer in
            ScintillaSetLexer(view, cLexer)
        }

        // Populate keyword set 0..7 cleanly so switching languages leaves zero stale lists.
        for setIndex in 0...7 {
            let words: String
            if setIndex == 0 {
                words = language.keywordSets[0] ?? language.keywords
            } else {
                words = language.keywordSets[setIndex] ?? ""
            }
            words.withCString { cKw in
                _ = view.message(
                    UInt32(SCI_SETKEYWORDS),
                    wParam: UInt(setIndex),
                    lParam: Int(bitPattern: cKw)
                )
            }
        }

        if language.isFoldable {
            setScintillaProperty(view: view, key: "fold", val: "1")
            setScintillaProperty(view: view, key: "fold.compact", val: "0")
            setScintillaProperty(view: view, key: "fold.comment", val: "1")
            setScintillaProperty(view: view, key: "fold.preprocessor", val: "1")
            setScintillaProperty(view: view, key: "fold.html", val: "1")
        } else {
            setScintillaProperty(view: view, key: "fold", val: "0")
        }

        for (key, value) in language.lexerProperties {
            setScintillaProperty(view: view, key: key, val: value)
        }

        view.message(UInt32(4003), wParam: 0, lParam: -1) // SCI_COLOURISE
    }

    func setScintillaProperty(view: ScintillaView, key: String, val: String) {
        key.withCString { cProp in
            val.withCString { cVal in
                _ = view.message(
                    UInt32(SCI_SETPROPERTY),
                    wParam: UInt(bitPattern: cProp),
                    lParam: Int(bitPattern: cVal)
                )
            }
        }
    }

    func applyIndentationSettings(view: ScintillaView) {
        let clampedTabWidth = max(1, min(tabIndentSpaces, 16))
        view.message(UInt32(2036), wParam: UInt(clampedTabWidth)) // SCI_SETTABWIDTH
        view.message(UInt32(2122), wParam: UInt(clampedTabWidth)) // SCI_SETINDENT
        view.message(UInt32(2124), wParam: useSpacesForTab ? 0 : 1) // SCI_SETUSETABS
    }

    func calculateLineMarginWidth(view: ScintillaView) -> Int {
        let lines = max(view.message(UInt32(SCI_GETLINECOUNT)), 1)
        let digits = String(lines).count
        return max(32, 16 + digits * 8)
    }
}
