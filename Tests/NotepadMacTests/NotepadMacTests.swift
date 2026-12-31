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

#if canImport(XCTest)
import XCTest
@testable import NotepadMac
import ScintillaCocoa
import CLua

// MARK: - Mock Editor Delegate

final class MockEditorDelegate: EditorActionDelegate {
    var text: String = "Hello NotepadMac\nLine 2\nLine 3"
    var selection: String = "NotepadMac"
    var lineCount: Int = 3
    var currentLine: Int = 1

    func editorGetText() -> String {
        return text
    }

    func editorSetText(_ newText: String) {
        self.text = newText
    }

    func editorGetSelection() -> String {
        return selection
    }

    func editorReplaceSelection(_ newText: String) {
        self.text = self.text.replacingOccurrences(of: selection, with: newText)
    }

    func editorGetLineCount() -> Int {
        return lineCount
    }

    func editorGetCurrentLine() -> Int {
        return currentLine
    }

    func editorInsertText(at position: Int, text: String) {
        self.text.append(text)
    }

    func editorClear() {
        self.text = ""
    }

    func editorZoomIn() {}
    func editorZoomOut() {}
}

// MARK: - Main Test Suite

final class NotepadMacTests: XCTestCase {

    // MARK: - Pillar 1-4: Theme color correctness (Bug, Syntax, Logic)

    func testThemeScintillaColorRef() {
        let sparkLight = Theme.sparkNotepadLight
        XCTAssertFalse(sparkLight.isDark)
        XCTAssertEqual(sparkLight.name, "SparkNotePad Light")
        XCTAssertEqual(sparkLight.backgroundHex, "#fafbfc")
        XCTAssertEqual(sparkLight.lineNumberBgHex, "#f0f2f5")
        XCTAssertEqual(sparkLight.caretHex, "#0969da")

        let sparkDark = Theme.sparkNotepadDark
        XCTAssertTrue(sparkDark.isDark)
        XCTAssertEqual(sparkDark.name, "SparkNotePad Dark")
        XCTAssertEqual(sparkDark.backgroundHex, "#1e1e2e")

        let oneDark = Theme.oneDarkPro
        XCTAssertTrue(oneDark.isDark)
        XCTAssertEqual(oneDark.name, "One Dark Pro")

        // Scintilla BGR encoding: red=(R=255,G=0,B=0) → BGR=0x0000FF=255
        let red = NSColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0)
        XCTAssertEqual(red.scintillaColorRef, 255)

        // Scintilla BGR encoding: blue=(R=0,G=0,B=255) → BGR=0xFF0000=16711680
        let blue = NSColor(red: 0.0, green: 0.0, blue: 1.0, alpha: 1.0)
        XCTAssertEqual(blue.scintillaColorRef, 16711680)

        // All 15 themes registered (including SparkNotePad ported themes)
        XCTAssertEqual(Theme.allThemes.count, 15)
        XCTAssertEqual(Theme.catppuccinMocha.name, "Catppuccin Mocha")
        XCTAssertTrue(Theme.catppuccinMocha.isDark)
        XCTAssertEqual(Theme.catppuccinLatte.name, "Catppuccin Latte")
        XCTAssertFalse(Theme.catppuccinLatte.isDark)
        XCTAssertEqual(Theme.tokyoNight.name, "Tokyo Night")
        XCTAssertEqual(Theme.nordDark.name, "Nord Dark")
    }

    // MARK: - Pillar 4: LexerRegistry logic correctness

    func testLexerRegistryLanguageLookup() {
        let registry = LexerRegistry.shared
        XCTAssertFalse(registry.languages.isEmpty)

        // Extension-based lookup
        XCTAssertEqual(registry.language(forExtension: "swift").id, "swift")
        XCTAssertEqual(registry.language(forExtension: "py").id, "python")
        XCTAssertEqual(registry.language(forExtension: "js").id, "javascript")
        XCTAssertEqual(registry.language(forExtension: "json").id, "json")
        XCTAssertEqual(registry.language(forExtension: "md").id, "markdown")
        XCTAssertEqual(registry.language(forExtension: "cpp").id, "cpp")
        XCTAssertEqual(registry.language(forExtension: "sh").id, "bash")
        XCTAssertEqual(registry.language(forExtension: "html").id, "html")
        XCTAssertEqual(registry.language(forExtension: "xml").id, "xml")
        XCTAssertEqual(registry.language(forExtension: "yml").id, "yaml")

        // Unknown extension falls back to first language (plain_text)
        XCTAssertEqual(registry.language(forExtension: "unknown_ext").id, "plain_text")

        // Case-insensitive extension match
        XCTAssertEqual(registry.language(forExtension: ".PY").id, "python")
        XCTAssertEqual(registry.language(forExtension: "SWIFT").id, "swift")

        // ID-based lookup
        XCTAssertEqual(registry.language(forId: "lua").id, "lua")
        XCTAssertEqual(registry.language(forId: "rust").id, "rust")
        XCTAssertEqual(registry.language(forId: "nonexistent").id, "plain_text")
    }

    // MARK: - Pillar 1-4: Lua engine execution (Bug, Logic, Runtime)

    func testLuaEngineExecution() {
        let engine = LuaEngine()
        let mock = MockEditorDelegate()

        let script = """
        local text = editor.getText()
        editor.setText(text .. "\\nAppended by Lua 5.5.1")
        print("Script executed successfully")
        """

        let result = engine.execute(script: script, delegate: mock)
        XCTAssertTrue(result.success, "Lua script should execute without error. Error: \(result.error ?? "none")")
        XCTAssertTrue(result.output.contains("Script executed successfully"))
        XCTAssertTrue(mock.text.contains("Appended by Lua 5.5.1"))
    }

    func testLuaEngineGetLineCount() {
        let engine = LuaEngine()
        let mock = MockEditorDelegate()

        let result = engine.execute(
            script: "local n = editor.getLineCount(); print(tostring(n))",
            delegate: mock
        )
        XCTAssertTrue(result.success)
        XCTAssertTrue(result.output.contains("3"))
    }

    func testLuaEngineClear() {
        let engine = LuaEngine()
        let mock = MockEditorDelegate()

        let result = engine.execute(script: "editor.clear()", delegate: mock)
        XCTAssertTrue(result.success)
        XCTAssertEqual(mock.text, "")
    }

    func testLuaEngineReset() {
        let engine = LuaEngine()
        let mock = MockEditorDelegate()

        _ = engine.execute(script: "x = 42", delegate: mock)
        engine.reset()

        // After reset the global x should be gone
        let result = engine.execute(
            script: "if x == nil then print(\"x is nil\") end",
            delegate: mock
        )
        XCTAssertTrue(result.success)
        XCTAssertTrue(result.output.contains("x is nil"))
    }

    func testLuaEngineSyntaxError() {
        let engine = LuaEngine()
        let result = engine.execute(script: "if then end", delegate: nil)
        XCTAssertFalse(result.success)
        XCTAssertNotNil(result.error)
    }

    // MARK: - Pillar 5: DocumentManager (Memory, Object lifecycle)

    func testDocumentManager() {
        let manager = DocumentManager()
        XCTAssertFalse(manager.documents.isEmpty)
        let initialDocCount = manager.documents.count

        manager.newDocument()
        XCTAssertEqual(manager.documents.count, initialDocCount + 1)

        let activeDoc = manager.activeDocument
        XCTAssertNotNil(activeDoc)

        // Modify document
        activeDoc?.content = "Updated content"
        XCTAssertTrue(activeDoc?.isModified ?? false)

        // Close document (modified doc blocked cleanly without modal in headless tests; force closes cleanly)
        if let docID = activeDoc?.id {
            XCTAssertFalse(manager.closeDocument(id: docID))
            XCTAssertTrue(manager.closeDocument(id: docID, force: true))
            XCTAssertEqual(manager.documents.count, initialDocCount)
        }
    }

    func testFindReplaceDialogState() {
        let manager = DocumentManager()
        XCTAssertFalse(manager.isFindReplaceDialogPresented)
        XCTAssertEqual(manager.findDialogTab, 0)
        XCTAssertTrue(manager.isWrapAround)
        XCTAssertFalse(manager.searchDirectionUp)

        // Open Find dialog
        manager.findDialogTab = 0
        manager.isFindReplaceDialogPresented = true
        XCTAssertTrue(manager.isFindReplaceDialogPresented)
        XCTAssertEqual(manager.findDialogTab, 0)

        // Switch to Replace dialog
        manager.findDialogTab = 1
        XCTAssertEqual(manager.findDialogTab, 1)

        // Query state
        manager.searchQuery = "test"
        manager.replaceQuery = "replacement"
        manager.isMatchCase = true
        manager.isWholeWord = true
        manager.isRegex = true
        XCTAssertEqual(manager.searchQuery, "test")
        XCTAssertEqual(manager.replaceQuery, "replacement")
        XCTAssertTrue(manager.isMatchCase)
        XCTAssertTrue(manager.isWholeWord)
        XCTAssertTrue(manager.isRegex)
    }

    func testExtendedLanguagesCatalog() {
        let registry = LexerRegistry.shared
        XCTAssertGreaterThanOrEqual(registry.languages.count, 50)

        // Extended language extension lookups
        XCTAssertEqual(registry.language(forExtension: "ada").id, "ada")
        XCTAssertEqual(registry.language(forExtension: "asm").id, "asm")
        XCTAssertEqual(registry.language(forExtension: "pas").id, "pascal")
        XCTAssertEqual(registry.language(forExtension: "f90").id, "fortran")
        XCTAssertEqual(registry.language(forExtension: "kt").id, "kotlin")
        XCTAssertEqual(registry.language(forExtension: "jl").id, "julia")
        XCTAssertEqual(registry.language(forExtension: "r").id, "r")
        XCTAssertEqual(registry.language(forExtension: "v").id, "verilog")
        XCTAssertEqual(registry.language(forExtension: "vhd").id, "vhdl")
        XCTAssertEqual(registry.language(forExtension: "vb").id, "vb")

        // Alphabetical groupings
        XCTAssertEqual(registry.plainTextLanguage.id, "plain_text")
        let groups = registry.alphabeticalGroups
        XCTAssertFalse(groups.isEmpty)
        let letters = groups.map { $0.letter }
        XCTAssertEqual(letters, letters.sorted())
        for group in groups {
            XCTAssertFalse(group.languages.isEmpty)
            let names = group.languages.map { $0.displayName }
            XCTAssertEqual(
                names,
                names.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
            )
        }
    }

    func testDocumentManagerViewOptions() {
        let manager = DocumentManager()
        XCTAssertFalse(manager.showWhiteSpace)
        XCTAssertTrue(manager.showIndentGuides)

        manager.showWhiteSpace.toggle()
        XCTAssertTrue(manager.showWhiteSpace)

        manager.showIndentGuides.toggle()
        XCTAssertFalse(manager.showIndentGuides)
    }

    // MARK: - Pillar 10: Security — hex parser edge cases (CWE-20 Input Validation)

    func testNSColorHexParserEdgeCases() {
        // Valid 6-char hex
        let white = NSColor(hex: "#ffffff")
        XCTAssertEqual(white.redComponent, 1.0, accuracy: 0.01)
        XCTAssertEqual(white.greenComponent, 1.0, accuracy: 0.01)
        XCTAssertEqual(white.blueComponent, 1.0, accuracy: 0.01)

        // Valid without # prefix
        let black = NSColor(hex: "000000")
        XCTAssertEqual(black.redComponent, 0.0, accuracy: 0.01)

        // Invalid hex → fallback gray (0.5, 0.5, 0.5)
        let invalid = NSColor(hex: "ZZZZZZ")
        XCTAssertEqual(invalid.redComponent, 0.5, accuracy: 0.01)
        XCTAssertEqual(invalid.greenComponent, 0.5, accuracy: 0.01)
        XCTAssertEqual(invalid.blueComponent, 0.5, accuracy: 0.01)

        // Empty string → fallback gray
        let empty = NSColor(hex: "")
        XCTAssertEqual(empty.redComponent, 0.5, accuracy: 0.01)
    }

    // MARK: - New Tools Suite Tests (Hash, MIME, Converter, Crypto, Developer)

    func testHashTools() {
        let input = "SparkNotePad & NotepadMac 2026"
        let md5 = HashTools.computeHash(input, algorithm: .md5)
        let sha1 = HashTools.computeHash(input, algorithm: .sha1)
        let sha256 = HashTools.computeHash(input, algorithm: .sha256)
        let sha384 = HashTools.computeHash(input, algorithm: .sha384)
        let sha512 = HashTools.computeHash(input, algorithm: .sha512)
        let crc32 = HashTools.computeHash(input, algorithm: .crc32)

        XCTAssertEqual(md5.count, 32)
        XCTAssertEqual(sha1.count, 40)
        XCTAssertEqual(sha256.count, 64)
        XCTAssertEqual(sha384.count, 96)
        XCTAssertEqual(sha512.count, 128)
        XCTAssertEqual(crc32.count, 8)

        // Empty input known hashes
        XCTAssertEqual(HashTools.computeHash("", algorithm: .md5), "d41d8cd98f00b204e9800998ecf8427e")
        XCTAssertEqual(HashTools.computeHash("", algorithm: .sha256), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
    }

    func testMimeTools() {
        let plain = "Hello NotepadMac!\nSpecial: äöü & 123"
        let b64 = MimeTools.base64Encode(plain)
        XCTAssertEqual(MimeTools.base64Decode(b64), plain)

        // URL encode / decode
        let url = "https://example.com/search?q=notepad mac & key=val"
        let urlEnc = MimeTools.urlEncode(url)
        XCTAssertFalse(urlEnc.contains(" "))
        XCTAssertEqual(MimeTools.urlDecode(urlEnc), url)

        // HTML entities
        let html = "<div class=\"test\">Tom & Jerry 'fun'</div>"
        let htmlEnc = MimeTools.htmlEntityEncode(html)
        XCTAssertTrue(htmlEnc.contains("&lt;"))
        XCTAssertTrue(htmlEnc.contains("&amp;"))
        XCTAssertEqual(MimeTools.htmlEntityDecode(htmlEnc), html)

        // Quoted printable
        let qpEnc = MimeTools.quotedPrintableEncode("Hello = World!")
        XCTAssertTrue(qpEnc.contains("=3D"))
        XCTAssertEqual(MimeTools.quotedPrintableDecode(qpEnc), "Hello = World!")
    }

    func testConverterTools() {
        // ASCII <-> HEX
        let text = "ABC 123"
        let hex = ConverterTools.asciiToHex(text)
        XCTAssertEqual(hex, "41 42 43 20 31 32 33")
        XCTAssertEqual(ConverterTools.hexToAscii(hex), text)

        // Number base
        XCTAssertEqual(ConverterTools.convertNumber("255", from: .decimal, to: .hexadecimal), "0xFF")
        XCTAssertEqual(ConverterTools.convertNumber("0xFF", from: .hexadecimal, to: .decimal), "255")
        XCTAssertEqual(ConverterTools.convertNumber("10", from: .decimal, to: .binary), "0b1010")
        XCTAssertEqual(ConverterTools.convertNumber("0b1010", from: .binary, to: .decimal), "10")

        // Case conversions
        XCTAssertEqual(ConverterTools.toUpperCase("test"), "TEST")
        XCTAssertEqual(ConverterTools.toLowerCase("TEST"), "test")
        XCTAssertEqual(ConverterTools.toTitleCase("hello world"), "Hello World")
        XCTAssertEqual(ConverterTools.toInvertCase("Hello World"), "hELLO wORLD")
        XCTAssertEqual(ConverterTools.toSentenceCase("hello. world."), "Hello. World.")
    }

    func testCryptoTools() {
        let plain = "TopSecretPassword#2026!"
        let pass = "MasterKey_NotepadMac"

        let enc = CryptoTools.encrypt(text: plain, passphrase: pass)
        XCTAssertTrue(enc.success)
        XCTAssertTrue(CryptoTools.isEncryptedText(enc.data))

        // Correct decryption
        let dec = CryptoTools.decrypt(ciphertext: enc.data, passphrase: pass)
        XCTAssertTrue(dec.success)
        XCTAssertEqual(dec.data, plain)

        // Wrong passphrase rejection
        let decWrong = CryptoTools.decrypt(ciphertext: enc.data, passphrase: "WrongPassword")
        XCTAssertFalse(decWrong.success)

        // Password strength
        let weak = CryptoTools.evaluatePasswordStrength("123")
        XCTAssertFalse(weak.isStrong)
        let strong = CryptoTools.evaluatePasswordStrength("N0t3p@dM@c_2026!ProSecret")
        XCTAssertTrue(strong.isStrong)
    }

    func testDeveloperTools() {
        // JSON Prettify & Minify
        let raw = "{\"name\":\"NotepadMac\",\"version\":\"1.0.0\",\"items\":[1,2,3]}"
        let formatted = DeveloperTools.formatJson(raw, indentSpaces: 2)
        XCTAssertNil(formatted.error)
        XCTAssertTrue(formatted.result.contains("\n"))

        let minified = DeveloperTools.minifyJson(formatted.result)
        XCTAssertNil(minified.error)
        XCTAssertFalse(minified.result.contains("\n"))

        // XML Formatter
        let rawXml = "<root><item id=\"1\">test</item></root>"
        let formattedXml = DeveloperTools.formatXml(rawXml)
        XCTAssertNil(formattedXml.error)
        XCTAssertTrue(formattedXml.result.contains("<root>"))

        // UUID
        let uuid = DeveloperTools.generateUuid(uppercase: true, braces: true, hyphens: true)
        XCTAssertTrue(uuid.hasPrefix("{"))
        XCTAssertTrue(uuid.hasSuffix("}"))

        // Epoch
        let epoch: Int64 = 1767225600
        let iso = DeveloperTools.epochToIso(epoch)
        XCTAssertTrue(iso.contains("2026"))
        let roundtrip = DeveloperTools.isoToEpoch(iso)
        XCTAssertEqual(roundtrip, epoch)
    }

    func testLocalizationManager() {
        let manager = LocalizationManager.shared
        let prev = manager.currentLanguage
        defer { manager.currentLanguage = prev }
        manager.currentLanguage = .english
        XCTAssertEqual(manager.localized("ready"), "Ready")
        XCTAssertEqual(manager.localized("new_tab"), "New Tab")

        manager.currentLanguage = .indonesian
        XCTAssertEqual(manager.localized("ready"), "Siap")
        XCTAssertEqual(manager.localized("new_tab"), "Tab Baru")
    }

    func testAutoHighlightAndLexerDetection() {
        let registry = LexerRegistry.shared

        // Shebang detection
        let bashContent = "#!/bin/bash\necho 'hello'"
        XCTAssertEqual(registry.detectLanguage(forFilename: "myscript", content: bashContent).id, "bash")

        let pythonContent = "#!/usr/bin/env python3\nprint('hello')"
        XCTAssertEqual(registry.detectLanguage(forFilename: "runner", content: pythonContent).id, "python")

        let phpContent = "<?php\necho 'hello';"
        XCTAssertEqual(registry.detectLanguage(forFilename: "index", content: phpContent).id, "php")

        // Exact filenames
        XCTAssertEqual(registry.detectLanguage(forFilename: "Makefile", content: "").id, "makefile")
        XCTAssertEqual(registry.detectLanguage(forFilename: "Dockerfile", content: "").id, "dockerfile")
        XCTAssertEqual(registry.detectLanguage(forFilename: "CMakeLists.txt", content: "").id, "cmake")
    }

    func testDocumentModificationAndCloseGuards() {
        let docMgr = DocumentManager()
        guard let doc = docMgr.activeDocument else {
            XCTFail("Active document should exist")
            return
        }

        XCTAssertFalse(doc.isModified)
        // Closing unmodified document should succeed immediately
        let closedUnmodified = docMgr.closeDocument(id: doc.id)
        XCTAssertTrue(closedUnmodified)

        // Create new doc and modify
        let newDoc = docMgr.newDocument(title: "TestDoc", content: "Initial content")
        XCTAssertFalse(newDoc.isModified)
        newDoc.content = "Modified content"
        XCTAssertTrue(newDoc.isModified)

        // confirmCloseDocument on unmodified doc returns true
        newDoc.isModified = false
        XCTAssertTrue(docMgr.confirmCloseDocument(newDoc))
    }

    func testFindReplaceAndMarkProperties() {
        let docMgr = DocumentManager()
        docMgr.searchQuery = "hello"
        docMgr.replaceQuery = "world"
        docMgr.isMatchCase = true
        docMgr.isWholeWord = true
        docMgr.isRegex = true
        docMgr.isWrapAround = true
        docMgr.isBookmarkLine = true
        docMgr.isPurgeOnSearch = true
        docMgr.findDialogTab = 2

        XCTAssertEqual(docMgr.searchQuery, "hello")
        XCTAssertEqual(docMgr.replaceQuery, "world")
        XCTAssertTrue(docMgr.isMatchCase)
        XCTAssertTrue(docMgr.isWholeWord)
        XCTAssertTrue(docMgr.isRegex)
        XCTAssertTrue(docMgr.isWrapAround)
        XCTAssertTrue(docMgr.isBookmarkLine)
        XCTAssertTrue(docMgr.isPurgeOnSearch)
        XCTAssertEqual(docMgr.findDialogTab, 2)
    }

    func testHtmlMinifyAndFormat() {
        let raw = "<div>\n  <!-- comment -->\n  <p>Hello   World</p>\n</div>"
        let minified = DeveloperTools.minifyHtml(raw).result
        XCTAssertFalse(minified.contains("<!-- comment -->"))
        XCTAssertTrue(minified.contains("<p>Hello World</p>"))

        let formatted = DeveloperTools.formatHtml(minified).result
        XCTAssertTrue(formatted.contains("<p>"))
    }

    func testCssMinifyAndFormat() {
        let raw = "body {\n  color: red;\n  margin: 0px;\n}"
        let minified = DeveloperTools.minifyCss(raw).result
        XCTAssertEqual(minified, "body{color:red;margin:0px}")

        let formatted = DeveloperTools.formatCss(minified).result
        XCTAssertTrue(formatted.contains("body {"))
        XCTAssertTrue(formatted.contains("color: red;"))
    }

    func testJsMinifyAndFormat() {
        let raw = "function add(a, b) {\n  // add two numbers\n  return a + b;\n}"
        let minified = DeveloperTools.minifyJs(raw).result
        XCTAssertFalse(minified.contains("// add two numbers"))
        XCTAssertTrue(minified.contains("return a+b;"))

        let formatted = DeveloperTools.formatJs(minified).result
        XCTAssertTrue(formatted.contains("function add(a, b)"))
    }

    func testHtmlEncryptAndDecrypt() {
        let rawHtml = "<div class=\"hero\"><h1>NotepadMac</h1><p>Test</p></div>"
        // Test JS escape encryption & decryption
        let encRes = DeveloperTools.encryptHtml(rawHtml, method: .javascriptEscape)
        XCTAssertNil(encRes.error)
        XCTAssertTrue(encRes.result.contains("unescape("))

        let decRes = DeveloperTools.decryptHtml(encRes.result)
        XCTAssertNil(decRes.error)
        XCTAssertEqual(decRes.result, rawHtml)

        // Test Base64 obfuscation & decryption
        let b64Res = DeveloperTools.encryptHtml(rawHtml, method: .base64)
        XCTAssertNil(b64Res.error)
        XCTAssertTrue(b64Res.result.contains("window.atob("))

        let decB64Res = DeveloperTools.decryptHtml(b64Res.result)
        XCTAssertNil(decB64Res.error)
        XCTAssertEqual(decB64Res.result, rawHtml)
    }

    func testFileHashComputation() {
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test_hash_\(UUID().uuidString).txt")
        let content = "NotepadMac Universal Test Content 2026"
        try? content.data(using: .utf8)?.write(to: tempFile)

        defer {
            try? FileManager.default.removeItem(at: tempFile)
        }

        let sha256 = try? HashTools.computeFileHash(at: tempFile, algorithm: .sha256)
        XCTAssertNotNil(sha256)
        XCTAssertEqual(sha256, HashTools.computeHash(content, algorithm: .sha256))
    }

    // MARK: - Pillar 10 & 14: Autosave & Crash Recovery Tests

    func testAutosaveSnapshotCreationAndRecovery() {
        let tempRecoveryDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("test_recovery_\(UUID().uuidString)")
        let recoveryManager = AutosaveRecoveryManager(recoveryDirectory: tempRecoveryDir, interval: 60)

        defer {
            try? FileManager.default.removeItem(at: tempRecoveryDir)
        }

        let docId = UUID()
        let doc = EditorDocument(
            id: docId,
            title: "UnsavedTest.swift",
            content: "func recoverMe() { print(\"Safe!\") }",
            isModified: true
        )

        let saved = recoveryManager.saveSnapshot(for: doc)
        XCTAssertTrue(saved)

        // Verify pending snapshots loaded correctly
        let snapshots = recoveryManager.loadPendingSnapshots()
        XCTAssertEqual(snapshots.count, 1)
        XCTAssertEqual(snapshots.first?.title, "UnsavedTest.swift")
        XCTAssertEqual(snapshots.first?.content, "func recoverMe() { print(\"Safe!\") }")
        XCTAssertEqual(snapshots.first?.documentId, docId)
    }

    func testAutosaveCorruptedSnapshotRejection() {
        let tempRecoveryDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("test_recovery_corrupt_\(UUID().uuidString)")
        let recoveryManager = AutosaveRecoveryManager(recoveryDirectory: tempRecoveryDir, interval: 60)

        defer {
            try? FileManager.default.removeItem(at: tempRecoveryDir)
        }

        let docId = UUID()
        let doc = EditorDocument(
            id: docId,
            title: "TamperedDoc.txt",
            content: "Original Content",
            isModified: true
        )

        XCTAssertTrue(recoveryManager.saveSnapshot(for: doc))

        // Tamper with the snapshot JSON directly to simulate corruption (checksum mismatch)
        let snapshotFile = tempRecoveryDir.appendingPathComponent("\(docId.uuidString).snapshot.json")
        XCTAssertTrue(FileManager.default.fileExists(atPath: snapshotFile.path))

        if let data = try? Data(contentsOf: snapshotFile),
           var jsonStr = String(data: data, encoding: .utf8) {
            jsonStr = jsonStr.replacingOccurrences(of: "Original Content", with: "Tampered Malicious Content")
            try? jsonStr.data(using: .utf8)?.write(to: snapshotFile)
        }

        // When loading, corrupted snapshot with mismatched SHA-256 must be rejected and pruned
        let pending = recoveryManager.loadPendingSnapshots()
        XCTAssertEqual(pending.count, 0, "Corrupted snapshot must be rejected due to SHA-256 mismatch")
        XCTAssertFalse(
            FileManager.default.fileExists(atPath: snapshotFile.path),
            "Corrupted snapshot file must be pruned from disk"
        )
    }

    func testAutosaveSnapshotRemovalOnSave() {
        let tempRecoveryDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("test_recovery_remove_\(UUID().uuidString)")
        let recoveryManager = AutosaveRecoveryManager(recoveryDirectory: tempRecoveryDir, interval: 60)

        defer {
            try? FileManager.default.removeItem(at: tempRecoveryDir)
        }

        let doc = EditorDocument(title: "SaveClean.txt", content: "Clean Content", isModified: true)
        XCTAssertTrue(recoveryManager.saveSnapshot(for: doc))
        XCTAssertTrue(recoveryManager.hasPendingSnapshots())

        recoveryManager.removeSnapshot(for: doc.id)
        XCTAssertFalse(recoveryManager.hasPendingSnapshots())
    }

    func testAutosaveClearAllSnapshots() {
        let tempRecoveryDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("test_recovery_clear_\(UUID().uuidString)")
        let recoveryManager = AutosaveRecoveryManager(recoveryDirectory: tempRecoveryDir, interval: 60)

        defer {
            try? FileManager.default.removeItem(at: tempRecoveryDir)
        }

        let doc1 = EditorDocument(title: "Doc1.txt", content: "Doc 1", isModified: true)
        let doc2 = EditorDocument(title: "Doc2.txt", content: "Doc 2", isModified: true)

        XCTAssertTrue(recoveryManager.saveSnapshot(for: doc1))
        XCTAssertTrue(recoveryManager.saveSnapshot(for: doc2))
        XCTAssertEqual(recoveryManager.loadPendingSnapshots().count, 2)

        recoveryManager.clearAllSnapshots()
        XCTAssertEqual(recoveryManager.loadPendingSnapshots().count, 0)
    }

    // MARK: - Pillar 4 & 14: Tab Rename and Tab Color Tests

    func testRenameUntitledDocument() {
        let manager = DocumentManager()
        let doc = manager.newDocument(title: "New 99", content: "let x = 42")
        manager.promptRenameDocument(doc)
        manager.renameTabInput = "CustomScript.swift"
        let success = manager.applyRenameDocument()
        XCTAssertTrue(success)
        XCTAssertEqual(doc.title, "CustomScript.swift")
        XCTAssertEqual(doc.language.id, "swift")
        XCTAssertNil(manager.renameTabError)
    }

    func testRenameEmptyTitleRejected() {
        let manager = DocumentManager()
        let doc = manager.newDocument(title: "DraftDoc", content: "")
        manager.promptRenameDocument(doc)
        manager.renameTabInput = "   "
        let success = manager.applyRenameDocument()
        XCTAssertFalse(success)
        XCTAssertNotNil(manager.renameTabError)
        XCTAssertEqual(doc.title, "DraftDoc")
    }

    func testRenameDiskDocument() {
        let tempDir = FileManager.default.temporaryDirectory
        let oldURL = tempDir.appendingPathComponent("old_name_\(UUID().uuidString).txt")
        let content = "Hello disk rename"
        try? content.data(using: .utf8)?.write(to: oldURL)

        let manager = DocumentManager()
        manager.openDocument(from: oldURL)
        guard let doc = manager.documents.first(where: { $0.fileURL == oldURL }) else {
            XCTFail("Failed to open temp document")
            return
        }

        let newFileName = "renamed_\(UUID().uuidString).txt"
        let expectedNewURL = tempDir.appendingPathComponent(newFileName)

        manager.promptRenameDocument(doc)
        manager.renameTabInput = newFileName
        let success = manager.applyRenameDocument()

        XCTAssertTrue(success)
        XCTAssertEqual(doc.title, newFileName)
        XCTAssertEqual(doc.fileURL?.path, expectedNewURL.path)
        XCTAssertTrue(FileManager.default.fileExists(atPath: expectedNewURL.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: oldURL.path))

        // Cleanup
        try? FileManager.default.removeItem(at: expectedNewURL)
    }

    func testTabColorPreservationAndHex() {
        let manager = DocumentManager()
        let doc = manager.newDocument(title: "ColorDoc", content: "")
        XCTAssertNil(doc.tagColorHex)

        manager.setTabColor(for: doc, colorHex: "#28C840")
        XCTAssertEqual(doc.tagColorHex, "#28C840")

        let testColor = NSColor(hex: "#FF5F57")
        XCTAssertEqual(testColor.toHex(), "#FF5F57")
    }

    // MARK: - v1.4.0 Scintilla 5.7.0, Lexilla 5.6.0 & Audit Hardening Tests

    func testAppMetadataV140() {
        XCTAssertEqual(AppMetadata.version, "1.4.0")
        XCTAssertEqual(AppMetadata.minimumMacOS, "macOS 10.15")
        XCTAssertEqual(AppMetadata.scintillaVersion, "5.7.0")
        XCTAssertEqual(AppMetadata.lexillaVersion, "5.6.0")
        XCTAssertEqual(AppMetadata.luaVersion, "5.5.1")
        XCTAssertEqual(AppMetadata.cppStandard, "C++20")
    }

    func testAllLanguagesResolveInLexilla560AndHaveStyleMaps() {
        let registry = LexerRegistry.shared
        XCTAssertGreaterThanOrEqual(registry.languages.count, 160)
        let uniqueLexers = Set(registry.languages.map(\.lexerID))
        XCTAssertEqual(uniqueLexers.count, 139)

        // Verify unique IDs and live Lexilla 5.6.0 C++ instantiation + style mapping
        var seenIDs = Set<String>()
        for lang in registry.languages {
            XCTAssertFalse(seenIDs.contains(lang.id), "Duplicate language id: \(lang.id)")
            seenIDs.insert(lang.id)

            let lexerPtr = lang.lexerID.withCString { ScintillaCreateLexer($0) }
            XCTAssertNotNil(lexerPtr, "Lexilla 5.6.0 failed to instantiate lexer '\(lang.lexerID)' for '\(lang.id)'")
            XCTAssertTrue(
                LexerSyntaxStyleMap.hasExplicitMapping(forLexerID: lang.lexerID),
                "Missing explicit syntax style mapping for lexer '\(lang.lexerID)'"
            )
            XCTAssertFalse(
                LexerSyntaxStyleMap.rules(forLexerID: lang.lexerID).isEmpty && lang.lexerID != "null",
                "Empty syntax rules for lexer '\(lang.lexerID)'"
            )
        }
    }

    func testModernLanguagesKeywordsAndProperties() {
        let registry = LexerRegistry.shared

        let lua = registry.language(forId: "lua")
        XCTAssertTrue(lua.keywords.contains("global"))
        XCTAssertFalse(lua.keywordSets[1]?.isEmpty ?? true)

        let ts = registry.language(forExtension: "ts")
        XCTAssertEqual(ts.id, "typescript")
        XCTAssertEqual(ts.lexerProperties["lexer.cpp.digit.separator"], "_")

        let go = registry.language(forExtension: "go")
        XCTAssertEqual(go.id, "go")
        XCTAssertEqual(go.lexerProperties["lexer.cpp.digit.separator"], "_")

        let rust = registry.language(forExtension: "rs")
        XCTAssertEqual(rust.lexerProperties["fold.rust.syntax.based"], "1")

        let gd = registry.language(forExtension: "gd")
        XCTAssertEqual(gd.id, "gdscript")
        XCTAssertEqual(gd.lexerID, "gdscript")

        let bib = registry.language(forExtension: "bib")
        XCTAssertEqual(bib.id, "bibtex")
        XCTAssertEqual(bib.lexerID, "bib")

        XCTAssertEqual(registry.language(forExtension: "adoc").id, "asciidoc")
        XCTAssertEqual(registry.language(forExtension: "raku").id, "raku")
        XCTAssertEqual(registry.language(forExtension: "tf").id, "terraform")
        XCTAssertEqual(registry.language(forExtension: "proto").id, "protobuf")
        XCTAssertEqual(registry.language(forExtension: "au3").id, "au3")
        XCTAssertEqual(registry.language(forExtension: "vbs").id, "vbscript")
        XCTAssertEqual(registry.language(forExtension: "lhs").id, "literatehaskell")
        XCTAssertEqual(registry.language(forExtension: "hex").id, "ihex")
        XCTAssertEqual(registry.language(forExtension: "man").id, "troff")
        XCTAssertEqual(registry.language(forExtension: "sas").id, "sas")
        XCTAssertEqual(registry.language(forExtension: "ansi").id, "escseq")
        XCTAssertEqual(registry.language(forExtension: "68k").id, "a68k")
        XCTAssertEqual(registry.language(forExtension: "plm").id, "plm")
        XCTAssertEqual(registry.language(forExtension: "edi").id, "edifact")
        XCTAssertEqual(registry.language(forExtension: "srec").id, "srec")
        XCTAssertEqual(registry.language(forExtension: "r").lexerProperties["lexer.r.escape.sequence"], "1")
        XCTAssertEqual(registry.detectLanguage(forFilename: "/tmp/Cargo.toml").id, "toml")
        XCTAssertEqual(registry.detectLanguage(forFilename: "/tmp/build.gradle").id, "groovy")
    }

    func testTabReorderActions() {
        let manager = DocumentManager()
        let first = manager.documents[0]
        let second = manager.newDocument(title: "Second.txt", content: "2")
        let third = manager.newDocument(title: "Third.txt", content: "3")

        XCTAssertFalse(manager.canMoveDocumentLeft(id: first.id))
        XCTAssertTrue(manager.canMoveDocumentRight(id: first.id))
        XCTAssertFalse(manager.moveDocumentLeft(id: first.id))

        XCTAssertTrue(manager.moveDocumentLeft(id: third.id))
        XCTAssertEqual(manager.documents.map(\.id), [first.id, third.id, second.id])

        XCTAssertTrue(manager.moveDocumentRight(id: first.id))
        XCTAssertEqual(manager.documents.map(\.id), [third.id, first.id, second.id])
        XCTAssertFalse(manager.moveDocumentRight(id: second.id))
    }

    func testSecurityAndReliabilityRegressions() throws {
        // 1. Lua print() with zero arguments must not crash range 1...0
        let lua = LuaEngine()
        let emptyPrintRes = lua.execute(script: "print()", delegate: nil)
        XCTAssertTrue(emptyPrintRes.success)

        // 2. DeveloperTools Base64URL JWT decode & safe JSON indent clamp
        // Header: {"alg":"HS256","typ":"JWT"} -> eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9
        // Payload containing '+' / '/' in Base64URL form ('-' / '_'): {"sub":"123?a>b"}
        let payloadRaw = "{\"sub\":\"123?a>b\"}"
        let payloadB64Url = Data(payloadRaw.utf8).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        let jwt = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.\(payloadB64Url).sig"
        let decodedJwt = DeveloperTools.decodeJwt(jwt)
        XCTAssertNil(decodedJwt.error)
        XCTAssertTrue(decodedJwt.info?.payloadJson.contains("123?a>b") ?? false)

        let jsonRes = DeveloperTools.formatJson("{\"a\":1}", indentSpaces: -4)
        XCTAssertNil(jsonRes.error)

        // 3. DocumentManager non-UTF-8 file fallback & path-traversal rejection on rename
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("notepadmac-test-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let latinURL = tempDir.appendingPathComponent("latin1.txt")
        let latinData = "Café".data(using: .isoLatin1)!
        try latinData.write(to: latinURL)

        let manager = DocumentManager()
        manager.openDocument(from: latinURL)
        let opened = manager.documents.first(where: { $0.fileURL == latinURL })
        XCTAssertNotNil(opened)
        XCTAssertEqual(opened?.content, "Café")
        XCTAssertEqual(opened?.encoding, .isoLatin1)

        manager.documentToRename = opened
        manager.renameTabInput = "../escaped.txt"
        XCTAssertFalse(manager.applyRenameDocument())
        XCTAssertNotNil(manager.renameTabError)

        // Negative Lua insertText offset must clamp cleanly
        manager.activeDocumentID = opened?.id
        manager.editorInsertText(at: -5, text: "Hi ")
        let expectPrefix = expectation(description: "async insertText clamped")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            XCTAssertTrue(opened?.content.hasPrefix("Hi ") ?? false)
            expectPrefix.fulfill()
        }
        wait(for: [expectPrefix], timeout: 1.0)

        // 4. Localization bilingual completeness for v1.1.0 keys
        let locManager = LocalizationManager.shared
        let prevLang = locManager.currentLanguage
        defer { locManager.currentLanguage = prevLang }

        locManager.currentLanguage = .english
        XCTAssertEqual(locManager.localized("file_menu"), "File")
        XCTAssertEqual(locManager.localized("no_matches_found"), "No matches found")

        locManager.currentLanguage = .indonesian
        XCTAssertEqual(locManager.localized("file_menu"), "Berkas")
        XCTAssertEqual(locManager.localized("no_matches_found"), "Tidak ada kecocokan ditemukan")
    }

    // MARK: - v1.2.0 Task 1: EncodingDetector (uchardet)

    func testEncodingDetectorHandlesBomShiftJisWindows1252AndFallback() throws {
        // 1. UTF-8 BOM
        let utf8BomData = Data([0xEF, 0xBB, 0xBF]) + Data("Hello UTF-8 BOM".utf8)
        let utf8Bom = EncodingDetector.detect(data: utf8BomData)
        XCTAssertEqual(utf8Bom.encoding, .utf8)
        XCTAssertEqual(utf8Bom.ianaName, "UTF-8")
        XCTAssertTrue(utf8Bom.hasBOM)

        // 2. UTF-16LE / UTF-16BE BOM
        let utf16LeData = Data([0xFF, 0xFE, 0x48, 0x00, 0x69, 0x00])
        let utf16Le = EncodingDetector.detect(data: utf16LeData)
        XCTAssertEqual(utf16Le.encoding, .utf16)
        XCTAssertEqual(utf16Le.ianaName, "UTF-16LE")
        XCTAssertTrue(utf16Le.hasBOM)

        let utf16BeData = Data([0xFE, 0xFF, 0x00, 0x48, 0x00, 0x69])
        let utf16Be = EncodingDetector.detect(data: utf16BeData)
        XCTAssertEqual(utf16Be.encoding, .utf16)
        XCTAssertEqual(utf16Be.ianaName, "UTF-16BE")
        XCTAssertTrue(utf16Be.hasBOM)

        // 3. Shift-JIS multi-byte Japanese text
        let sjisText = "日本語の文字コード自動判定テスト。NotepadMac は Shift-JIS を正しく読み込みます。"
        let sjisData = try XCTUnwrap(sjisText.data(using: .shiftJIS))
        let sjisDetected = EncodingDetector.detect(data: sjisData)
        XCTAssertEqual(sjisDetected.encoding, .shiftJIS)
        XCTAssertEqual(sjisDetected.ianaName, "SHIFT_JIS")
        XCTAssertFalse(sjisDetected.hasBOM)

        // 4. Windows-1252 text with CP1252-only punctuation (0x80..0x9F)
        let cp1252Text = "Total: €125 — “Quoted”"
        let cp1252Data = try XCTUnwrap(cp1252Text.data(using: .windowsCP1252))
        let cp1252Detected = EncodingDetector.detect(data: cp1252Data)
        XCTAssertEqual(cp1252Detected.encoding, .windowsCP1252)
        XCTAssertFalse(cp1252Detected.hasBOM)

        // 5. Empty & binary ambiguous data fall back safely to UTF-8
        let emptyDetected = EncodingDetector.detect(data: Data())
        XCTAssertEqual(emptyDetected.encoding, .utf8)
        XCTAssertFalse(emptyDetected.hasBOM)

        let binaryDetected = EncodingDetector.detect(data: Data([0x00, 0xFF, 0x01, 0x81, 0x00, 0xFE]))
        XCTAssertEqual(binaryDetected.encoding, .utf8)
        XCTAssertFalse(binaryDetected.hasBOM)

        // 6. DocumentManager opens Shift-JIS file end-to-end
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("notepadmac-sjis-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let sjisURL = tempDir.appendingPathComponent("sample-sjis.txt")
        try sjisData.write(to: sjisURL)
        let manager = DocumentManager()
        manager.openDocument(from: sjisURL)
        let opened = manager.documents.first(where: { $0.fileURL == sjisURL })
        XCTAssertEqual(opened?.content, sjisText)
        XCTAssertEqual(opened?.encoding, .shiftJIS)
    }

    // MARK: - v1.2.0 Task 2: PCRE2RegexEngine

    func testPCRE2LookbehindUnicodeReplacementInvalidAndReDoSBounds() throws {
        // 1. Positive and negative lookbehind (unsupported cleanly before PCRE2)
        let lookMatch = try PCRE2RegexEngine.findFirst(pattern: "(?<=foo)bar", in: "bazbar foobar")
        XCTAssertEqual(lookMatch?.utf8Range, 10..<13)

        let negLookMatch = try PCRE2RegexEngine.findFirst(pattern: "(?<!foo)bar", in: "foobar bazbar")
        XCTAssertEqual(negLookMatch?.utf8Range, 10..<13)

        // 2. Case-insensitive Unicode + UTF-8 byte ranges
        let text = "Intro: CAFÉ naïve"
        let uniMatch = try PCRE2RegexEngine.findFirst(
            pattern: "café\\s+(\\p{L}+)",
            in: text,
            matchCase: false
        )
        let match = try XCTUnwrap(uniMatch)
        let utf8 = Array(text.utf8)
        let matchedStr = String(bytes: utf8[match.utf8Range], encoding: .utf8)
        XCTAssertEqual(matchedStr, "CAFÉ naïve")
        let groupRange = try XCTUnwrap(match.groups[1])
        XCTAssertEqual(String(bytes: utf8[groupRange], encoding: .utf8), "naïve")

        // 3. Capture replacement
        let replMatch = try XCTUnwrap(PCRE2RegexEngine.findFirst(pattern: "(\\w+)-(\\d+)", in: "item-42"))
        let expanded = PCRE2RegexEngine.expandReplacement(template: "$2:$1", in: "item-42", match: replMatch)
        XCTAssertEqual(expanded, "42:item")

        // 4. Invalid pattern throws error with descriptive offset
        XCTAssertThrowsError(try PCRE2RegexEngine.findFirst(pattern: "(unclosed", in: "abc")) { err in
            XCTAssertFalse(err.localizedDescription.isEmpty)
        }

        // 5. ReDoS pattern hits match_limit safely without hang
        let evilInput = String(repeating: "a", count: 32) + "!"
        XCTAssertThrowsError(try PCRE2RegexEngine.findFirst(pattern: "(a+)+$", in: evilInput))
    }

    // MARK: - v1.2.0 Task 3: DocumentDiffService (Differ)

    func testDocumentDiffServiceCompareAndCRLFNormalization() {
        let identical = DocumentDiffService.compare(left: "alpha\nbeta", right: "alpha\nbeta")
        XCTAssertEqual(identical.count, 2)
        XCTAssertTrue(identical.allSatisfy { $0.kind == .unchanged && $0.leftLine == $0.rightLine })

        let inserted = DocumentDiffService.compare(left: "a\nc", right: "a\nb\nc")
        XCTAssertEqual(inserted.map(\.kind), [.unchanged, .inserted, .unchanged])
        XCTAssertNil(inserted[1].leftLine)
        XCTAssertEqual(inserted[1].rightLine, 2)
        XCTAssertEqual(inserted[1].rightText, "b")

        let deleted = DocumentDiffService.compare(left: "a\nb\nc", right: "a\nc")
        XCTAssertEqual(deleted.map(\.kind), [.unchanged, .deleted, .unchanged])
        XCTAssertEqual(deleted[1].leftLine, 2)
        XCTAssertNil(deleted[1].rightLine)
        XCTAssertEqual(deleted[1].leftText, "b")

        let modified = DocumentDiffService.compare(left: "a\nold\nc", right: "a\nnew\nc")
        XCTAssertEqual(modified.map(\.kind), [.unchanged, .modified, .unchanged])
        XCTAssertEqual(modified[1].leftLine, 2)
        XCTAssertEqual(modified[1].rightLine, 2)
        XCTAssertEqual(modified[1].leftText, "old")
        XCTAssertEqual(modified[1].rightText, "new")

        let crlfNormalized = DocumentDiffService.compare(left: "line1\r\nline2", right: "line1\nline2")
        XCTAssertTrue(crlfNormalized.allSatisfy { $0.kind == .unchanged })

        let mgr = DocumentManager()
        let rightDoc = mgr.newDocument(title: "CompareRight.txt", content: "v2")
        let leftDoc = mgr.documents[0]
        mgr.openCompare(left: leftDoc.id, right: rightDoc.id)
        XCTAssertTrue(mgr.isDocumentComparePresented)
        XCTAssertEqual(mgr.compareLeftDocumentID, leftDoc.id)
        XCTAssertEqual(mgr.compareRightDocumentID, rightDoc.id)
    }

    // MARK: - v1.2.0 Task 4: MarkdownPreviewRenderer (cmark-gfm)

    func testMarkdownPreviewRendererGFMThemeAndXSSNeutralization() {
        let gfmInput = """
        # NotepadMac Preview

        | Feature | Status |
        | :--- | :--- |
        | Tables | Ready |

        - [x] Task Complete
        - [ ] Task Open

        ~~Deprecated~~

        ```swift
        let x = 1
        ```

        <script>alert('xss')</script>
        [Click](javascript:alert(1))
        """

        let darkHtml = MarkdownPreviewRenderer.renderHTML(markdown: gfmInput, theme: .oneDarkPro)
        XCTAssertTrue(darkHtml.contains("<h1>"))
        XCTAssertTrue(darkHtml.contains("<table>"))
        XCTAssertTrue(darkHtml.contains("type=\"checkbox\""))
        XCTAssertTrue(darkHtml.contains("<del>"))
        XCTAssertTrue(darkHtml.contains("<code"))
        XCTAssertTrue(darkHtml.contains(Theme.oneDarkPro.backgroundHex))
        XCTAssertFalse(darkHtml.contains("<script>"))
        XCTAssertFalse(darkHtml.lowercased().contains("javascript:alert"))

        let lightHtml = MarkdownPreviewRenderer.renderHTML(markdown: "# Light", theme: .sparkNotepadLight)
        XCTAssertTrue(lightHtml.contains(Theme.sparkNotepadLight.backgroundHex))
    }

    func testLuaExtensionsLPegLuaUtf8AndStrictSandbox() {
        let lua = LuaEngine()

        let lpegRes = lua.execute(
            script: """
            local lpeg = require("lpeg")
            local p = lpeg.P("hello") * lpeg.C(lpeg.R("09")^1)
            print("cap=" .. tostring(p:match("hello42")))
            """,
            delegate: nil
        )
        XCTAssertTrue(lpegRes.success, lpegRes.error ?? "")
        XCTAssertTrue(lpegRes.output.contains("cap=42"))

        let utf8Res = lua.execute(
            script: """
            local u8 = require("luautf8")
            local stdU8 = require("utf8")
            print("u8len=" .. tostring(u8.len("Halo 👋")))
            print("u8rev=" .. u8.reverse("ab👋"))
            print("stdlen=" .. tostring(stdU8.len("Halo 👋")))
            """,
            delegate: nil
        )
        XCTAssertTrue(utf8Res.success, utf8Res.error ?? "")
        XCTAssertTrue(utf8Res.output.contains("u8len=6"))
        XCTAssertTrue(utf8Res.output.contains("u8rev=👋ba"))
        XCTAssertTrue(utf8Res.output.contains("stdlen=6"))

        let sandboxRes = lua.execute(script: "local lfs = require('lfs')", delegate: nil)
        XCTAssertFalse(sandboxRes.success)
    }

    func testTreeSitterSymbolOutlineAcrossLanguages() {
        let service = SymbolOutlineService.shared
        XCTAssertTrue(service.supportsLanguage(languageID: "swift"))
        XCTAssertTrue(service.supportsLanguage(languageID: "cpp"))
        XCTAssertTrue(service.supportsLanguage(languageID: "python"))
        XCTAssertTrue(service.supportsLanguage(languageID: "javascript"))
        XCTAssertTrue(service.supportsLanguage(languageID: "lua"))
        XCTAssertTrue(service.supportsLanguage(languageID: "json"))
        XCTAssertTrue(service.supportsLanguage(languageID: "rust"))
        XCTAssertFalse(service.supportsLanguage(languageID: "plain_text"))

        let swiftSrc = """
        // 👋 unicode offset check
        struct Point {
            func distance() -> Int { return 0 }
        }
        func topHelper() {}
        """
        let swiftSyms = service.extractSymbols(source: swiftSrc, languageID: "swift")
        XCTAssertEqual(swiftSyms.map(\.name), ["Point", "topHelper"])
        XCTAssertEqual(swiftSyms.first?.kind, .struct)
        XCTAssertEqual(swiftSyms.first?.startLine, 2)
        XCTAssertEqual(swiftSyms.first?.children.map(\.name), ["distance"])
        XCTAssertEqual(swiftSyms.last?.startLine, 5)

        let pySrc = "class Engine:\n    def run(self):\n        pass\ndef boot():\n    return 1\n"
        let pySyms = service.extractSymbols(source: pySrc, languageID: "python")
        XCTAssertEqual(pySyms.map(\.name), ["Engine", "boot"])
        XCTAssertEqual(pySyms.first?.children.map(\.name), ["run"])

        let jsSrc = "class Widget { render() {} }\nfunction initApp() {}\n"
        let jsSyms = service.extractSymbols(source: jsSrc, languageID: "javascript")
        XCTAssertEqual(jsSyms.map(\.name), ["Widget", "initApp"])
        XCTAssertEqual(jsSyms.first?.children.map(\.name), ["render"])

        let cSrc = "struct Node { int v; };\nint compute(int n) { return n; }\n"
        let cSyms = service.extractSymbols(source: cSrc, languageID: "cpp")
        XCTAssertTrue(cSyms.contains { $0.name == "Node" && $0.startLine == 1 })
        XCTAssertTrue(cSyms.contains { $0.name == "compute" && $0.startLine == 2 })

        let luaSrc = "local function helper(a) return a end\nfunction Foo:bar() end\n"
        let luaSyms = service.extractSymbols(source: luaSrc, languageID: "lua")
        XCTAssertTrue(luaSyms.contains { $0.name == "helper" && $0.startLine == 1 })
        XCTAssertTrue(luaSyms.contains { $0.name.contains("bar") && $0.startLine == 2 })

        let rustSrc = "struct Config { port: u16 }\nimpl Config { fn load() {} }\nfn main() {}\n"
        let rustSyms = service.extractSymbols(source: rustSrc, languageID: "rust")
        XCTAssertTrue(rustSyms.contains { $0.name == "Config" && $0.kind == .struct })
        XCTAssertTrue(rustSyms.contains { $0.name == "main" && $0.kind == .function })

        let jsonSrc = "{\n  \"server\": {\n    \"host\": \"localhost\",\n    \"port\": 8080\n  },\n  \"debug\": true\n}"
        let jsonSyms = service.extractSymbols(source: jsonSrc, languageID: "json")
        XCTAssertEqual(jsonSyms.map(\.name), ["server", "debug"])
        XCTAssertEqual(jsonSyms.first?.children.map(\.name), ["host", "port"])

        XCTAssertTrue(service.extractSymbols(source: "", languageID: "swift").isEmpty)
        XCTAssertTrue(service.extractSymbols(source: "struct A {}", languageID: "plain_text").isEmpty)
        _ = service.extractSymbols(source: "func broken( { {", languageID: "swift")
    }

    func testSpellCheckServiceDetectionByteOffsetsAndSuggestions() {
        let service = SpellCheckService()
        defer { service.closeDocument() }

        let sample = "Hello writting 👋 recieve snake_case_tok foo_bar_baz myCamelVar https://example.com/writting"
        let misses = service.misspelledRanges(in: sample)
        let words = misses.map(\.word)
        XCTAssertTrue(words.contains("writting"))
        XCTAssertTrue(words.contains("recieve"))
        XCTAssertFalse(words.contains("snake_case_tok"))
        XCTAssertFalse(words.contains("foo_bar_baz"))
        XCTAssertFalse(words.contains("myCamelVar"))

        if let recMiss = misses.first(where: { $0.word == "recieve" }) {
            let utf8 = Array(sample.utf8)
            let sliced = String(bytes: utf8[recMiss.byteLocation..<(recMiss.byteLocation + recMiss.byteLength)], encoding: .utf8)
            XCTAssertEqual(sliced, "recieve")
        }

        let guesses = service.suggestions(for: "recieve")
        XCTAssertTrue(guesses.contains { $0.caseInsensitiveCompare("receive") == .orderedSame })

        XCTAssertTrue(service.misspelledRanges(in: "This sentence is valid English.").isEmpty)

        service.ignoreWord("recieve")
        let afterIgnore = service.misspelledRanges(in: "recieve")
        XCTAssertFalse(afterIgnore.contains { $0.word == "recieve" })
    }

    func testGitGutterUnifiedDiffAndTempRepository() throws {
        let diff = """
        diff --git a/file.swift b/file.swift
        --- a/file.swift
        +++ b/file.swift
        @@ -3,0 +4,2 @@
        +line4
        +line5
        @@ -10 +12 @@
        -old
        +new
        @@ -15,3 +17,5 @@
        -1
        -2
        -3
        +a
        +b
        +c
        +d
        +e
        @@ -22,2 +23,0 @@
        -del1
        -del2
        """
        let markers = GitGutterService.shared.parseUnifiedDiff(diff)
        XCTAssertTrue(markers.contains(GitLineMarker(line: 4, status: .added)))
        XCTAssertTrue(markers.contains(GitLineMarker(line: 5, status: .added)))
        XCTAssertTrue(markers.contains(GitLineMarker(line: 12, status: .modified)))
        XCTAssertTrue(markers.contains(GitLineMarker(line: 17, status: .modified)))
        XCTAssertTrue(markers.contains(GitLineMarker(line: 19, status: .modified)))
        XCTAssertTrue(markers.contains(GitLineMarker(line: 20, status: .added)))
        XCTAssertTrue(markers.contains(GitLineMarker(line: 21, status: .added)))
        XCTAssertTrue(markers.contains(GitLineMarker(line: 23, status: .deleted)))

        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("notepadmac_git_unit_\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let fileURL = tempDir.appendingPathComponent("sample.txt")
        try "a\nb\nc\n".write(to: fileURL, atomically: true, encoding: .utf8)

        let noRepo = GitGutterService.shared.inspectFile(at: fileURL)
        XCTAssertNil(noRepo.repo)
        XCTAssertTrue(noRepo.markers.isEmpty)

        func runGit(_ args: [String]) throws {
            let proc = Process()
            proc.executableURL = URL(fileURLWithPath: "/usr/bin/git")
            proc.arguments = args
            proc.currentDirectoryURL = tempDir
            try proc.run()
            proc.waitUntilExit()
        }

        try runGit(["init", "-b", "main"])
        try runGit(["config", "user.name", "NotepadMac Test"])
        try runGit(["config", "user.email", "test@example.com"])
        try runGit(["add", "sample.txt"])
        try runGit(["commit", "-m", "init"])

        try "a\nb_mod\nc\nd_added\n".write(to: fileURL, atomically: true, encoding: .utf8)
        let inspected = GitGutterService.shared.inspectFile(at: fileURL)
        XCTAssertEqual(inspected.repo?.branch, "main")
        XCTAssertTrue(inspected.markers.contains(GitLineMarker(line: 2, status: .modified)))
        XCTAssertTrue(inspected.markers.contains(GitLineMarker(line: 4, status: .added)))
    }

    func testSecurityAuditHardeningRegressions() {
        // 1. Strict Lua 5.5.1 sandbox verification
        let lua = LuaEngine()
        XCTAssertFalse(lua.execute(script: "os.execute('id')", delegate: nil).success)
        XCTAssertFalse(lua.execute(script: "return io.open('/etc/passwd')", delegate: nil).success)
        XCTAssertFalse(lua.execute(script: "return debug.getregistry()", delegate: nil).success)
        XCTAssertFalse(lua.execute(script: "dofile('/etc/passwd')", delegate: nil).success)
        XCTAssertFalse(lua.execute(script: "while true do end", delegate: nil).success)
        XCTAssertTrue(lua.execute(script: "print(os.date('%Y'))", delegate: nil).success)
        // Ensure stack stays clean across return values & non-string errors
        for _ in 0..<50 {
            XCTAssertTrue(lua.execute(script: "return 1, 2, 3, 4", delegate: nil).success)
            XCTAssertFalse(lua.execute(script: "error({ code = 1 })", delegate: nil).success)
        }

        // 2. PCRE2 runtime match limit error classification past offset 0
        do {
            _ = try PCRE2RegexEngine.findFirst(
                pattern: "(a|aa)+$",
                in: "prefix " + String(repeating: "a", count: 40) + "!",
                startByteOffset: 7
            )
            XCTFail("Expected executionLimit")
        } catch let PCRE2RegexError.executionLimit(message) {
            XCTAssertFalse(message.isEmpty)
        } catch {
            XCTFail("Unexpected error classification: \(error)")
        }

        // 3. Markdown preview strict offline CSP (no remote https image tracking)
        let mdHtml = MarkdownPreviewRenderer.renderHTML(markdown: "![x](https://example.com/a.png)", theme: .sparkNotepadLight)
        XCTAssertTrue(mdHtml.contains("img-src data:;"))
        XCTAssertFalse(mdHtml.contains("img-src data: https:"))

        // 4. EditorDocument.encodingName & Data slice BOM detection
        let sjisDoc = EditorDocument(encoding: .shiftJIS)
        XCTAssertEqual(sjisDoc.encodingName, "Shift_JIS")
        let slicedBom = Data([0xAA, 0xEF, 0xBB, 0xBF, 0x61]).dropFirst()
        let bomDetected = EncodingDetector.detect(data: slicedBom)
        XCTAssertTrue(bomDetected.hasBOM && bomDetected.encoding == .utf8)
    }

    func testFinderExternalDocumentOpenReplacesUntouchedBlankAndDeduplicates() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("notepadmac_finder_open_\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let firstFile = tempDir.appendingPathComponent("hello.py")
        try "print('hello finder')\n".write(to: firstFile, atomically: true, encoding: .utf8)

        let secondFile = tempDir.appendingPathComponent("notes.md")
        try "# Finder Notes\n".write(to: secondFile, atomically: true, encoding: .utf8)

        let symlinkFile = tempDir.appendingPathComponent("hello_link.py")
        try FileManager.default.createSymbolicLink(at: symlinkFile, withDestinationURL: firstFile)

        // 1. Fresh DocumentManager with untouched initial blank "New 1" replaces blank cleanly
        let freshMgr = DocumentManager()
        XCTAssertEqual(freshMgr.documents.count, 1)
        XCTAssertEqual(freshMgr.openExternalDocuments(from: [firstFile]), 1)
        XCTAssertEqual(freshMgr.documents.count, 1)
        XCTAssertEqual(freshMgr.activeDocument?.title, "hello.py")
        XCTAssertEqual(freshMgr.activeDocument?.content, "print('hello finder')\n")
        XCTAssertEqual(freshMgr.activeDocument?.language.id, "python")

        // 2. Duplicate / symlink external opens do not spawn duplicate tabs
        XCTAssertEqual(freshMgr.openExternalDocuments(from: [firstFile, symlinkFile]), 1)
        XCTAssertEqual(freshMgr.documents.count, 1)

        // 3. Opening another external file appends without losing active tabs
        XCTAssertEqual(freshMgr.openExternalDocuments(from: [secondFile]), 1)
        XCTAssertEqual(freshMgr.documents.count, 2)
        XCTAssertEqual(freshMgr.activeDocument?.title, "notes.md")

        // 4. Modified initial "New 1" must NOT be discarded when Finder opens a file
        let editedMgr = DocumentManager()
        editedMgr.activeDocument?.content = "Unsaved work"
        editedMgr.activeDocument?.isModified = true
        XCTAssertEqual(editedMgr.openExternalDocuments(from: [firstFile]), 1)
        XCTAssertEqual(editedMgr.documents.count, 2)
        XCTAssertEqual(editedMgr.activeDocument?.title, "hello.py")

        // 5. Directories and missing files must fail safely without removing blank tab
        let guardMgr = DocumentManager()
        let missingFile = tempDir.appendingPathComponent("missing.txt")
        XCTAssertEqual(guardMgr.openExternalDocuments(from: [tempDir, missingFile]), 0)
        XCTAssertEqual(guardMgr.documents.count, 1)
    }

    func testV140AuditFixesAndSandboxHardening() throws {
        // 1. Lua 5.5.1 memory cap blocks excessive allocation cleanly
        let lua = LuaEngine()
        let oomRes = lua.execute(script: "return string.rep('a', 80 * 1024 * 1024)", delegate: nil)
        XCTAssertFalse(oomRes.success, "Lua sandbox must reject >64MB allocation")

        // 2. Synchronous Lua editor.setText / editor.getText inside single script
        let mgr = DocumentManager()
        let syncRes = lua.execute(
            script: "editor.setText('synced_v140')\nprint(editor.getText())",
            delegate: mgr
        )
        XCTAssertTrue(syncRes.success)
        XCTAssertTrue(syncRes.output.contains("synced_v140"))

        // 3. UTF-8 byte boundary stepping avoids mid-codepoint PCRE2 BADUTFOFFSET
        let emojiText = "👋abc"
        XCTAssertEqual(ScintillaEditorCoordinator.advanceUTF8ByteOffset(in: emojiText, from: 0), 4)
        XCTAssertEqual(ScintillaEditorCoordinator.retreatUTF8ByteOffset(in: emojiText, from: 4), 0)

        // 4. Shebang interpreter parsing avoids wish/ssh -> bash false positives
        let registry = LexerRegistry.shared
        XCTAssertEqual(registry.detectLanguage(forFilename: "gui", content: "#!/usr/bin/wish\n").id, "tcl")
        XCTAssertEqual(registry.detectLanguage(forFilename: "cfg", content: "#!/usr/bin/env ssh\n").id, "plain_text")
        XCTAssertEqual(registry.detectLanguage(forFilename: "run", content: "#!/usr/bin/env bash\n").id, "bash")

        // 5. Converter uppercase 0X prefix & JWT invalid Base64 error reporting
        XCTAssertEqual(ConverterTools.hexToAscii("0X4142"), "AB")
        XCTAssertNotNil(DeveloperTools.decodeJwt("!!!.!!!.sig").error)

        // 6. Read-only document cannot overwrite its source path
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("notepadmac_ro_\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }
        let roFile = tempDir.appendingPathComponent("readonly.txt")
        try "original".write(to: roFile, atomically: true, encoding: .utf8)
        let roDoc = EditorDocument(title: "readonly.txt", fileURL: roFile, content: "mutated", isReadOnly: true)
        XCTAssertFalse(mgr.saveDocument(roDoc, to: roFile))
        XCTAssertEqual(try String(contentsOf: roFile, encoding: .utf8), "original")

        // 7. Recovery snapshot preserves encoding name (Shift_JIS)
        let recDir = tempDir.appendingPathComponent("rec")
        let recMgr = AutosaveRecoveryManager(recoveryDirectory: recDir, interval: 60)
        let sjisDoc = EditorDocument(title: "jp.txt", content: "日本語", isModified: true, encoding: .shiftJIS)
        XCTAssertTrue(recMgr.saveSnapshot(for: sjisDoc))
        let snaps = recMgr.loadPendingSnapshots()
        XCTAssertEqual(snaps.first?.encodingName, "Shift_JIS")
        mgr.recoverSnapshots(snaps)
        XCTAssertEqual(mgr.activeDocument?.encoding, .shiftJIS)

        // 8. Follow-up audit hardening: read-only Lua guard, QP combining marks, strict GitHub release URL check
        let roGuardMgr = DocumentManager()
        roGuardMgr.activeDocument?.content = "locked"
        roGuardMgr.activeDocument?.isReadOnly = true
        roGuardMgr.editorSetText("hacked")
        roGuardMgr.editorReplaceSelection("!")
        roGuardMgr.editorInsertText(at: 0, text: "X")
        roGuardMgr.editorClear()
        XCTAssertEqual(roGuardMgr.activeDocument?.content, "locked")
        XCTAssertEqual(MimeTools.quotedPrintableDecode("e\u{0301}=21"), "e\u{0301}!")
        XCTAssertTrue(CheckUpdateDialogView.isAllowedReleaseURL("https://github.com/alsyundawy/NotepadMac/releases/tag/v1.4.0"))
        XCTAssertFalse(CheckUpdateDialogView.isAllowedReleaseURL("https://github.com/alsyundawy/NotepadMac.evil.com/releases"))
        XCTAssertFalse(CheckUpdateDialogView.isAllowedReleaseURL("https://github.com/alsyundawy/NotepadMac/../other/releases"))
        XCTAssertFalse(CheckUpdateDialogView.isAllowedReleaseURL("http://github.com/alsyundawy/NotepadMac/releases"))
    }
}
#endif
