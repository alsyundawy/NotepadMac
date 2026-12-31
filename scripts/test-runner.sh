#!/usr/bin/env bash
#
# test-runner.sh
# Empirical unit & integration verification for NotepadMac
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

SWIFT_BUILD_JOBS="${SWIFT_BUILD_JOBS:-2}"
# Force Apple CommandLineTools clang/clang++ and system SDK headers for macOS 10.15 Catalina ABI compatibility
export CC="/usr/bin/clang"
export CXX="/usr/bin/clang++"
unset CPPFLAGS LDFLAGS

echo "=== Running NotepadMac Test Suite (jobs=${SWIFT_BUILD_JOBS}) ==="

cd "${REPO_ROOT}"

# 1. Build debug artifacts & run SwiftPM test target build (runs XCTest on full Xcode runners)
swift test -j "${SWIFT_BUILD_JOBS}"

# 2. Live integration & assertion runner compiled against the real NotepadMac, ScintillaCocoa & CLua objects
BIN_PATH="$(swift build --show-bin-path)"
RUNNER_SRC="$(mktemp /tmp/notepadmac_live_verify.XXXXXX.swift)"
RUNNER_BIN="$(mktemp /tmp/notepadmac_live_verify_bin.XXXXXX)"

cleanup() {
  rm -f "${RUNNER_SRC}" "${RUNNER_BIN}"
}
trap cleanup EXIT

cat <<'SWIFT_TEST_EOF' >"${RUNNER_SRC}"
import Foundation
import AppKit
@testable import NotepadMac
import ScintillaCocoa
import CLua

func require(_ condition: Bool, _ message: @autoclosure () -> String) {
    if !condition {
        fputs("❌ ASSERTION FAILED: \(message())\n", stderr)
        exit(1)
    }
}

final class TestEditorDelegate: EditorActionDelegate {
    var text = "Hello NotepadMac\nLine 2\nLine 3"
    var selection = "NotepadMac"
    var lineCount = 3
    var currentLine = 1

    func editorGetText() -> String { text }
    func editorSetText(_ newText: String) { text = newText }
    func editorGetSelection() -> String { selection }
    func editorReplaceSelection(_ newText: String) {
        text = text.replacingOccurrences(of: selection, with: newText)
    }
    func editorGetLineCount() -> Int { lineCount }
    func editorGetCurrentLine() -> Int { currentLine }
    func editorInsertText(at position: Int, text: String) { self.text.append(text) }
    func editorClear() { text = "" }
    func editorZoomIn() {}
    func editorZoomOut() {}
}

// Initialize AppKit shared application before instantiating Cocoa views (NSCursor/NSView)
_ = NSApplication.shared

// 1. Metadata & version assertions
let expectedVersion = (try? String(contentsOfFile: "VERSION", encoding: .utf8))?
    .trimmingCharacters(in: .whitespacesAndNewlines) ?? AppMetadata.version
require(!expectedVersion.isEmpty, "VERSION file missing or empty")
require(AppMetadata.version == expectedVersion, "AppMetadata.version != \(expectedVersion)")
require(AppMetadata.minimumMacOS == "macOS 10.15", "minimumMacOS != macOS 10.15")
require(AppMetadata.scintillaVersion == "5.7.0", "Scintilla version != 5.7.0")
require(AppMetadata.lexillaVersion == "5.6.0", "Lexilla version != 5.6.0")
require(AppMetadata.luaVersion == "5.5.1", "Lua version != 5.5.1")
require(AppMetadata.cppStandard == "C++20", "C++ standard != C++20")

// 2. Theme assertions (all 15 themes + BGR ColorRef)
require(Theme.allThemes.count == 15, "Expected 15 themes, got \(Theme.allThemes.count)")
require(NSColor(red: 1.0, green: 0.0, blue: 0.0, alpha: 1.0).scintillaColorRef == 255, "Red BGR mismatch")
require(NSColor(red: 0.0, green: 0.0, blue: 1.0, alpha: 1.0).scintillaColorRef == 16711680, "Blue BGR mismatch")
require(abs(NSColor(hex: "ZZZZZZ").redComponent - 0.5) < 0.01, "Invalid hex fallback failed")

// 3. Live Scintilla 5.7.0 + Lexilla 5.6.0 verification across ALL languages in LexerRegistry
let registry = LexerRegistry.shared
require(registry.languages.count >= 160, "Expected >=160 languages, got \(registry.languages.count)")

var seenIDs = Set<String>()
for lang in registry.languages {
    require(!seenIDs.contains(lang.id), "Duplicate language ID: \(lang.id)")
    seenIDs.insert(lang.id)

    let lexerPtr = lang.lexerID.withCString { ScintillaCreateLexer($0) }
    require(lexerPtr != nil, "Lexilla 5.6.0 failed to create lexer '\(lang.lexerID)' for '\(lang.id)'")
    require(
        LexerSyntaxStyleMap.hasExplicitMapping(forLexerID: lang.lexerID),
        "Missing syntax style mapping for '\(lang.lexerID)'"
    )
    if lang.lexerID != "null" {
        require(!LexerSyntaxStyleMap.rules(forLexerID: lang.lexerID).isEmpty, "Empty rules for '\(lang.lexerID)'")
    }
}

// Live ScintillaView highlighting check on MainActor / AppKit main thread
let testView = ScintillaView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
let representable = ScintillaEditorRepresentable(
    text: .constant("fn main() { let x = 1_000; }"),
    cursorLine: .constant(1),
    cursorColumn: .constant(1),
    selectionLength: .constant(0),
    isModified: .constant(false),
    theme: .oneDarkPro,
    language: registry.language(forExtension: "rs")
)
representable.applyTheme(view: testView, theme: .oneDarkPro, language: registry.language(forExtension: "rs"))
representable.applyLanguage(view: testView, language: registry.language(forExtension: "rs"))
testView.setString("fn main() { let x: u32 = 1_000; }")
testView.message(UInt32(4003), wParam: 0, lParam: -1) // SCI_COLOURISE
let styledKeywordFore = testView.message(UInt32(2481), wParam: 6) // SCI_STYLEGETFORE(SCE_RUST_WORD)
require(styledKeywordFore != 0, "ScintillaView keyword style slot 6 should be set for Rust")

// 4. Language lookup, keyword sets & Lexilla properties
require(registry.language(forExtension: "swift").id == "swift", "Swift lookup failed")
require(registry.language(forExtension: "js").id == "javascript", "JS lookup failed")
require(registry.language(forExtension: "ts").id == "typescript", "TS lookup failed")
require(registry.language(forExtension: "gd").lexerID == "gdscript", "GDScript should use native gdscript lexer")
require(registry.language(forExtension: "bib").id == "bibtex", "BibTeX lookup failed")
require(registry.language(forExtension: "adoc").id == "asciidoc", "AsciiDoc lookup failed")
require(registry.language(forExtension: "raku").id == "raku", "Raku lookup failed")
require(registry.language(forExtension: "tf").id == "terraform", "Terraform lookup failed")
require(registry.language(forId: "lua").keywords.contains("global"), "Lua 5.5.1 missing 'global' keyword")
require(registry.detectLanguage(forFilename: "/tmp/Cargo.toml").id == "toml", "Cargo.toml detection failed")
require(registry.detectLanguage(forFilename: "/tmp/Makefile").id == "makefile", "Makefile detection failed")
require(registry.detectLanguage(forFilename: "run", content: "#!/usr/bin/env python3\n").id == "python", "Shebang python failed")

// 5. Embedded Lua 5.5.1 Engine
let lua = LuaEngine()
let mock = TestEditorDelegate()
let luaRes = lua.execute(
    script: "local global check = 551\nlocal t = editor.getText()\neditor.setText(t .. '\\nLua=' .. tostring(check))\nprint('OK')",
    delegate: mock
)
require(luaRes.success, "Lua 5.5.1 script failed: \(luaRes.error ?? "unknown")")
require(mock.text.contains("Lua=551"), "Lua editor.setText failed")
require(!lua.execute(script: "if then end", delegate: nil).success, "Lua syntax error should fail")

// 6. DocumentManager, Tab Reorder, Rename & Coloring
let docMgr = DocumentManager()
let d1 = docMgr.documents[0]
let d2 = docMgr.newDocument(title: "Alpha.swift", content: "let x = 1")
let d3 = docMgr.newDocument(title: "Beta.rs", content: "fn main() {}")
require(!docMgr.canMoveDocumentLeft(id: d1.id), "First tab cannot move left")
require(docMgr.moveDocumentLeft(id: d3.id), "Move tab left failed")
require(docMgr.documents[1].id == d3.id, "Tab reorder position mismatch")
require(docMgr.moveDocumentRight(id: d1.id), "Move tab right failed")
docMgr.setTabColor(for: d2, colorHex: "#28C840")
require(d2.tagColorHex == "#28C840", "Tab color assignment failed")
docMgr.promptRenameDocument(d2)
docMgr.renameTabInput = "Renamed.py"
require(docMgr.applyRenameDocument(), "Rename document failed")
require(d2.language.id == "python", "Language did not update on rename")

// 7. Tools & Autosave Tamper Protection
require(HashTools.computeHash("", algorithm: .sha256) == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855", "SHA-256 empty mismatch")
let enc = CryptoTools.encrypt(text: "NotepadMac110", passphrase: "StrongPassword_2026!")
require(enc.success && CryptoTools.decrypt(ciphertext: enc.data, passphrase: "StrongPassword_2026!").data == "NotepadMac110", "AES-GCM roundtrip failed")
require(!CryptoTools.decrypt(ciphertext: enc.data, passphrase: "Wrong").success, "AES-GCM wrong key accepted")

// 8. Bilingual LocalizationManager
LocalizationManager.shared.currentLanguage = .english
require(LocalizationManager.shared.localized("move_tab_left") == "Move Tab Left", "English move_tab_left failed")
LocalizationManager.shared.currentLanguage = .indonesian
require(LocalizationManager.shared.localized("move_tab_left") == "Geser Tab ke Kiri", "Indonesian move_tab_left failed")
LocalizationManager.shared.currentLanguage = .english

// Regression assertions executed directly on compiled NotepadMac binary
let luaEngine = LuaEngine()
assert(luaEngine.execute(script: "print()", delegate: nil).success, "Lua print() must succeed")

let jwtPayload = Data("{\"sub\":\"123?a>b\"}".utf8).base64EncodedString()
    .replacingOccurrences(of: "+", with: "-")
    .replacingOccurrences(of: "/", with: "_")
    .replacingOccurrences(of: "=", with: "")
let jwtOut = DeveloperTools.decodeJwt("eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.\(jwtPayload).sig")
assert(jwtOut.error == nil && (jwtOut.info?.payloadJson.contains("123?a>b") ?? false), "Base64URL JWT failed")
assert(DeveloperTools.formatJson("{\"a\":1}", indentSpaces: -4).error == nil, "Negative JSON indent failed")
assert(DeveloperTools.formatXml("<root><item/></root>").error == nil, "XML format failed")

let minHtml = DeveloperTools.minifyHtml("<div>\n  <!-- comment -->\n  <p>Hello   World</p>\n</div>").result
assert(!minHtml.contains("<!-- comment -->") && minHtml.contains("<p>Hello World</p>"), "HTML minify failed: \(minHtml)")
assert(DeveloperTools.formatHtml(minHtml).result.contains("<p>"), "HTML format failed")

let minCss = DeveloperTools.minifyCss("body {\n  color: red;\n  margin: 0px;\n}").result
assert(minCss == "body{color:red;margin:0px}", "CSS minify failed")
let fmtCss = DeveloperTools.formatCss(minCss).result
assert(fmtCss.contains("body {") && fmtCss.contains("color: red;"), "CSS format failed: \(fmtCss)")

let minJs = DeveloperTools.minifyJs("function add(a, b) {\n  // add\n  return a + b;\n}").result
assert(!minJs.contains("// add") && minJs.contains("return a+b;"), "JS minify failed")
assert(DeveloperTools.formatJs(minJs).result.contains("function add(a, b)"), "JS format failed")

let smokeDir = FileManager.default.temporaryDirectory.appendingPathComponent("npmac-\(UUID().uuidString)", isDirectory: true)
try FileManager.default.createDirectory(at: smokeDir, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: smokeDir) }
let latinURL = smokeDir.appendingPathComponent("latin1.txt")
try "Café".data(using: .isoLatin1)!.write(to: latinURL)

let dm = DocumentManager()
dm.openDocument(from: latinURL)
let openedDoc = dm.documents.first(where: { $0.fileURL == latinURL })
assert(openedDoc?.content == "Café" && openedDoc?.encoding == .isoLatin1, "ISO-Latin-1 fallback failed")
dm.documentToRename = openedDoc
dm.renameTabInput = "../escape.txt"
assert(!dm.applyRenameDocument(), "Path traversal rename must fail")

let locMgr = LocalizationManager.shared
locMgr.currentLanguage = .indonesian
assert(locMgr.localized("file_menu") == "Berkas", "Indonesian localization failed")
locMgr.currentLanguage = .english
assert(locMgr.localized("file_menu") == "File", "English localization failed")

// 9. EncodingDetector (uchardet) checks
let utf8BomDet = EncodingDetector.detect(data: Data([0xEF, 0xBB, 0xBF]) + Data("BOM".utf8))
require(utf8BomDet.encoding == .utf8 && utf8BomDet.hasBOM, "UTF-8 BOM detection failed")
let utf16LeDet = EncodingDetector.detect(data: Data([0xFF, 0xFE, 0x41, 0x00]))
require(utf16LeDet.encoding == .utf16 && utf16LeDet.hasBOM, "UTF-16LE BOM detection failed")
let sjisSample = "日本語の文字コード自動判定テスト。NotepadMac は Shift-JIS を正しく読み込みます。"
let sjisBytes = sjisSample.data(using: .shiftJIS)!
let sjisDet = EncodingDetector.detect(data: sjisBytes)
require(sjisDet.encoding == .shiftJIS && !sjisDet.hasBOM, "Shift-JIS detection failed: \(sjisDet.ianaName)")
let cp1252Bytes = "Total: €125 — “Quoted”".data(using: .windowsCP1252)!
require(EncodingDetector.detect(data: cp1252Bytes).encoding == .windowsCP1252, "CP1252 detection failed")
require(EncodingDetector.detect(data: Data()).encoding == .utf8, "Empty data fallback failed")
require(EncodingDetector.detect(data: Data([0x00, 0xFF, 0x01, 0x81, 0x00, 0xFE])).encoding == .utf8, "Binary fallback failed")
let sjisURL = smokeDir.appendingPathComponent("sjis.txt")
try sjisBytes.write(to: sjisURL)
dm.openDocument(from: sjisURL)
let openedSjis = dm.documents.first(where: { $0.fileURL == sjisURL })
require(openedSjis?.content == sjisSample && openedSjis?.encoding == .shiftJIS, "DocumentManager Shift-JIS open failed")

// 10. PCRE2RegexEngine checks (lookbehind, Unicode, capture replace, invalid syntax, ReDoS guard)
let lb = try PCRE2RegexEngine.findFirst(pattern: "(?<=foo)bar", in: "bazbar foobar")
require(lb?.utf8Range == 10..<13, "PCRE2 positive lookbehind failed")
let uniText = "Intro: CAFÉ naïve"
let uniRes = try PCRE2RegexEngine.findFirst(pattern: "café\\s+(\\p{L}+)", in: uniText, matchCase: false)
require(uniRes != nil && uniRes!.groups.count >= 2 && uniRes!.groups[1] != nil, "PCRE2 Unicode match failed")
let replRes = try PCRE2RegexEngine.findFirst(pattern: "(\\w+)-(\\d+)", in: "item-42")!
require(PCRE2RegexEngine.expandReplacement(template: "$2:$1", in: "item-42", match: replRes) == "42:item", "PCRE2 capture expand failed")
var threwInvalid = false
do { _ = try PCRE2RegexEngine.findFirst(pattern: "(unclosed", in: "abc") } catch { threwInvalid = true }
require(threwInvalid, "PCRE2 invalid syntax should throw")
var threwRedos = false
do { _ = try PCRE2RegexEngine.findFirst(pattern: "(a+)+$", in: String(repeating: "a", count: 32) + "!") } catch { threwRedos = true }
require(threwRedos, "PCRE2 ReDoS guard failed")

// 11. DocumentDiffService (Differ) checks
let diffSame = DocumentDiffService.compare(left: "alpha\nbeta", right: "alpha\nbeta")
require(diffSame.count == 2 && diffSame.allSatisfy { $0.kind == .unchanged }, "Identical diff check failed")
let diffMod = DocumentDiffService.compare(left: "a\nold\nc", right: "a\nnew\nc")
require(diffMod.count == 3 && diffMod[1].kind == .modified && diffMod[1].leftLine == 2 && diffMod[1].rightLine == 2, "Modified row check failed")
let diffCrlf = DocumentDiffService.compare(left: "x\r\ny", right: "x\ny")
require(diffCrlf.allSatisfy { $0.kind == .unchanged }, "CRLF normalization diff failed")
dm.openCompare(left: d1.id, right: d2.id)
require(dm.isDocumentComparePresented && dm.compareLeftDocumentID == d1.id && dm.compareRightDocumentID == d2.id, "Compare state check failed")

// 12. MarkdownPreviewRenderer (cmark-gfm) checks
let mdSample = "# Title\n\n| A | B |\n| - | - |\n| 1 | 2 |\n\n- [x] ok\n\n~~old~~\n\n<script>alert(1)</script>\n[bad](javascript:alert(1))"
let renderedMd = MarkdownPreviewRenderer.renderHTML(markdown: mdSample, theme: .oneDarkPro)
require(renderedMd.contains("<h1>") && renderedMd.contains("<table>") && renderedMd.contains("<del>"), "cmark-gfm GFM rendering failed")
require(renderedMd.contains("type=\"checkbox\""), "cmark-gfm tasklist failed")
require(!renderedMd.contains("<script>") && !renderedMd.lowercased().contains("javascript:alert"), "cmark-gfm XSS sanitization failed")
require(renderedMd.contains(Theme.oneDarkPro.backgroundHex), "Markdown theme CSS failed")

// 13. Lua 5.5.1 extensions: LPeg + luautf8 (strict sandbox without lfs)
let luaExt = LuaEngine()
let lpegCheck = luaExt.execute(
    script: "local lpeg = require(\"lpeg\")\nlocal p = lpeg.P(\"hello\") * lpeg.C(lpeg.R(\"09\")^1)\nprint(\"cap=\" .. tostring(p:match(\"hello42\")))",
    delegate: nil
)
require(lpegCheck.success && lpegCheck.output.contains("cap=42"), "LPeg match failed: \(lpegCheck.error ?? lpegCheck.output)")

let utf8Check = luaExt.execute(
    script: "local u8 = require(\"luautf8\")\nlocal stdU8 = require(\"utf8\")\nprint(\"u8len=\" .. tostring(u8.len(\"Halo 👋\")))\nprint(\"u8rev=\" .. u8.reverse(\"ab👋\"))\nprint(\"stdlen=\" .. tostring(stdU8.len(\"Halo 👋\")))",
    delegate: nil
)
require(utf8Check.success && utf8Check.output.contains("u8len=6") && utf8Check.output.contains("u8rev=👋ba") && utf8Check.output.contains("stdlen=6"), "luautf8 check failed: \(utf8Check.error ?? utf8Check.output)")

let globalExtCheck = luaExt.execute(
    script: "local global mode = \"v551\"\nlocal lpeg = require(\"lpeg\")\nlocal u8 = require(\"luautf8\")\nprint(mode .. \":\" .. tostring(lpeg.match(lpeg.P(\"a\")^1, \"aaa\")) .. \":\" .. tostring(u8.len(\"🎉🚀\")))",
    delegate: nil
)
require(globalExtCheck.success && globalExtCheck.output.contains("v551:4:2"), "Lua 5.5.1 + extensions check failed")
require(!luaExt.execute(script: "local lfs = require('lfs')", delegate: nil).success, "lfs must remain unavailable in strict Lua sandbox")

// 14. Tree-sitter SymbolOutlineService checks
let outlineSvc = SymbolOutlineService.shared
require(outlineSvc.supportsLanguage(languageID: "swift"), "SymbolOutline must support swift")
require(outlineSvc.supportsLanguage(languageID: "cpp"), "SymbolOutline must support c/cpp")
require(outlineSvc.supportsLanguage(languageID: "python"), "SymbolOutline must support python")
require(outlineSvc.supportsLanguage(languageID: "javascript"), "SymbolOutline must support javascript")
require(outlineSvc.supportsLanguage(languageID: "lua"), "SymbolOutline must support lua")
require(outlineSvc.supportsLanguage(languageID: "json"), "SymbolOutline must support json")
require(outlineSvc.supportsLanguage(languageID: "rust"), "SymbolOutline must support rust")

let swiftSyms = outlineSvc.extractSymbols(
    source: "// 👋\nstruct Point {\n    func distance() -> Int { return 0 }\n}\nfunc topHelper() {}\n",
    languageID: "swift"
)
require(swiftSyms.map(\.name) == ["Point", "topHelper"] && swiftSyms.first?.startLine == 2, "Swift tree-sitter symbols failed")
require(swiftSyms.first?.children.map(\.name) == ["distance"], "Swift nested method failed")

let pySyms = outlineSvc.extractSymbols(source: "class Engine:\n    def run(self): pass\n", languageID: "python")
require(pySyms.first?.name == "Engine" && pySyms.first?.children.first?.name == "run", "Python tree-sitter symbols failed")

let jsSyms = outlineSvc.extractSymbols(source: "class Widget { render() {} }\nfunction initApp() {}\n", languageID: "javascript")
require(jsSyms.map(\.name) == ["Widget", "initApp"] && jsSyms.first?.children.first?.name == "render", "JS tree-sitter symbols failed")

let cSyms = outlineSvc.extractSymbols(source: "struct Node { int v; };\nint compute(int n) { return n; }\n", languageID: "cpp")
require(cSyms.contains { $0.name == "Node" } && cSyms.contains { $0.name == "compute" }, "C tree-sitter symbols failed")

let luaSyms = outlineSvc.extractSymbols(source: "local function helper(a) return a end\n", languageID: "lua")
require(luaSyms.contains { $0.name == "helper" }, "Lua tree-sitter symbols failed")

let rustSyms = outlineSvc.extractSymbols(source: "struct Config { port: u16 }\nimpl Config { fn load() {} }\nfn main() {}\n", languageID: "rust")
require(rustSyms.contains { $0.name == "Config" } && rustSyms.contains { $0.name == "main" }, "Rust tree-sitter symbols failed")

let jsonSyms = outlineSvc.extractSymbols(source: "{\"server\": {\"host\": \"localhost\"}, \"debug\": true}", languageID: "json")
require(jsonSyms.map(\.name) == ["server", "debug"] && jsonSyms.first?.children.first?.name == "host", "JSON tree-sitter symbols failed")

// 15. Native NSSpellChecker SpellCheckService checks
let spellSvc = SpellCheckService()
defer { spellSvc.closeDocument() }
let spellSample = "Hello writting 👋 recieve snake_case_tok https://example.com/writting"
let spellMisses = spellSvc.misspelledRanges(in: spellSample)
require(spellMisses.contains { $0.word == "writting" }, "SpellCheck missed 'writting'")
require(spellMisses.contains { $0.word == "recieve" }, "SpellCheck missed 'recieve'")
require(!spellMisses.contains { $0.word == "snake_case_tok" }, "SpellCheck should skip snake_case identifiers")
if let recMiss = spellMisses.first(where: { $0.word == "recieve" }) {
    let utf8 = Array(spellSample.utf8)
    let sliced = String(bytes: utf8[recMiss.byteLocation..<(recMiss.byteLocation + recMiss.byteLength)], encoding: .utf8)
    require(sliced == "recieve", "SpellCheck UTF-8 byte offset mismatch after emoji")
}
let spellSuggestions = spellSvc.suggestions(for: "recieve")
require(spellSuggestions.contains { $0.caseInsensitiveCompare("receive") == .orderedSame }, "SpellCheck suggestions failed")
require(spellSvc.misspelledRanges(in: "This sentence is valid English.").isEmpty, "Valid English should not flag typos")
spellSvc.ignoreWord("recieve")
require(!spellSvc.misspelledRanges(in: "recieve").contains { $0.word == "recieve" }, "SpellCheck ignoreWord failed")

// 16. Git CLI Gutter Service (GitGutterService) checks
let sampleDiff = """
diff --git a/file.swift b/file.swift
@@ -3,0 +4,2 @@
@@ -10 +12 @@
@@ -15,3 +17,5 @@
@@ -22,2 +23,0 @@
"""
let parsedMarkers = GitGutterService.shared.parseUnifiedDiff(sampleDiff)
require(parsedMarkers.contains(GitLineMarker(line: 4, status: .added)), "Git hunk add failed")
require(parsedMarkers.contains(GitLineMarker(line: 12, status: .modified)), "Git hunk single mod failed")
require(parsedMarkers.contains(GitLineMarker(line: 19, status: .modified)), "Git hunk multi mod failed")
require(parsedMarkers.contains(GitLineMarker(line: 20, status: .added)), "Git hunk trailing add failed")
require(parsedMarkers.contains(GitLineMarker(line: 23, status: .deleted)), "Git hunk delete failed")

let gitRepoDir = FileManager.default.temporaryDirectory.appendingPathComponent("notepadmac_git_\(UUID().uuidString)")
try FileManager.default.createDirectory(at: gitRepoDir, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: gitRepoDir) }
let gitSampleFile = gitRepoDir.appendingPathComponent("sample.txt")
try "a\nb\nc\n".write(to: gitSampleFile, atomically: true, encoding: .utf8)

let outsideRepo = GitGutterService.shared.inspectFile(at: gitSampleFile)
require(outsideRepo.repo == nil && outsideRepo.markers.isEmpty, "Non-repo inspection should be empty")

func runGitSetup(_ args: [String]) throws {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/git")
    p.arguments = args
    p.currentDirectoryURL = gitRepoDir
    try p.run()
    p.waitUntilExit()
    require(p.terminationStatus == 0, "git setup failed for \(args.joined(separator: " "))")
}
try runGitSetup(["init", "-b", "main"])
try runGitSetup(["config", "user.name", "NotepadMac Test"])
try runGitSetup(["config", "user.email", "test@example.com"])
try runGitSetup(["add", "sample.txt"])
try runGitSetup(["commit", "-m", "initial"])

try "a\nb_mod\nc\nd_added\n".write(to: gitSampleFile, atomically: true, encoding: .utf8)
let gitRes = GitGutterService.shared.inspectFile(at: gitSampleFile)
require(gitRes.repo?.branch == "main", "Git branch detection failed: \(gitRes.repo?.branch ?? "nil")")
require(gitRes.markers.contains(GitLineMarker(line: 2, status: .modified)), "Git CLI modified line failed")
require(gitRes.markers.contains(GitLineMarker(line: 4, status: .added)), "Git CLI added line failed")

// 17. Security & Hardening Regression Checks
let sbLua = LuaEngine()
require(!sbLua.execute(script: "os.execute('id')", delegate: nil).success, "Sandbox must block os.execute")
require(!sbLua.execute(script: "return io.open('/etc/passwd')", delegate: nil).success, "Sandbox must omit io")
require(!sbLua.execute(script: "return debug.getregistry()", delegate: nil).success, "Sandbox must omit debug")
require(!sbLua.execute(script: "dofile('/etc/passwd')", delegate: nil).success, "Sandbox must block dofile")
require(!sbLua.execute(script: "while true do end", delegate: nil).success, "Sandbox must enforce instruction limit")
require(sbLua.execute(script: "print(os.date('%Y'))", delegate: nil).success, "Safe os.date must work")
for _ in 0..<50 {
    require(sbLua.execute(script: "return 1, 2, 3, 4", delegate: nil).success, "Stack-safe return failed")
    require(!sbLua.execute(script: "error({ code = 1 })", delegate: nil).success, "Non-string error failed")
}

let redosCaught: Bool
do {
    _ = try PCRE2RegexEngine.findFirst(
        pattern: "(a|aa)+$",
        in: "prefix " + String(repeating: "a", count: 40) + "!",
        startByteOffset: 7
    )
    redosCaught = false
} catch PCRE2RegexError.executionLimit {
    redosCaught = true
} catch {
    redosCaught = false
}
require(redosCaught, "PCRE2 runtime limit past offset 0 must classify as .executionLimit")

let cspCheck = MarkdownPreviewRenderer.renderHTML(markdown: "# hi", theme: .sparkNotepadLight)
require(cspCheck.contains("img-src data:;") && !cspCheck.contains("img-src data: https:"), "Markdown CSP must block remote img-src")
require(EditorDocument(encoding: .shiftJIS).encodingName == "Shift_JIS", "Shift_JIS encodingName mismatch")
let slicedBomData = Data([0xAA, 0xEF, 0xBB, 0xBF, 0x61]).dropFirst()
require(EncodingDetector.detect(data: slicedBomData).hasBOM, "Data slice BOM detection failed")

let finderTmpDir = FileManager.default.temporaryDirectory
    .appendingPathComponent("notepadmac_finder_live_\(UUID().uuidString)")
try FileManager.default.createDirectory(at: finderTmpDir, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: finderTmpDir) }
let finderFile = finderTmpDir.appendingPathComponent("sample.lua")
try "print('finder ok')\n".write(to: finderFile, atomically: true, encoding: .utf8)
let finderMgr = DocumentManager()
require(finderMgr.openExternalDocuments(from: [finderFile]) == 1, "External open failed")
require(finderMgr.documents.count == 1 && finderMgr.activeDocument?.content == "print('finder ok')\n", "Finder replace-blank check failed")
require(finderMgr.openExternalDocuments(from: [finderTmpDir]) == 0, "Directory open should be rejected")
require(MimeTools.base64DecodeByLine("SGVsbG8=\nV29ybGQ=") == "Hello\nWorld", "base64DecodeByLine failed")
require(registry.language(forExtension: "au3").id == "au3", "AutoIt lookup failed")
require(registry.language(forExtension: "vbs").id == "vbscript", "VBScript lookup failed")
require(registry.language(forExtension: "man").id == "troff", "troff lookup failed")

// 18. v1.4.0 Audit, Lua Bridge, UTF-8 Boundary, Wrap Search & Recovery Hardening
let oomLua = LuaEngine()
require(!oomLua.execute(script: "return string.rep('a', 80 * 1024 * 1024)", delegate: nil).success, "Lua memory limit failed")

let liveMgr = DocumentManager()
let liveView = ScintillaView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
let liveRep = ScintillaEditorRepresentable(
    text: .constant("alpha beta alpha"),
    cursorLine: .constant(1),
    cursorColumn: .constant(1),
    selectionLength: .constant(0),
    isModified: .constant(false),
    documentManager: liveMgr
)
let liveCoord = ScintillaEditorCoordinator(liveRep)
liveCoord.scintillaView = liveView
liveMgr.activeEditorCoordinator = liveCoord
liveView.setString("alpha beta alpha")
liveView.message(UInt32(2160), wParam: 6, lParam: 10) // SCI_SETSEL "beta"
require(liveMgr.editorGetSelection() == "beta", "editorGetSelection stub regression")
liveMgr.editorReplaceSelection("GAMMA")
require((liveView.string() ?? "") == "alpha GAMMA alpha", "editorReplaceSelection regression")
let syncLuaRes = oomLua.execute(script: "editor.setText('sync140')\nprint(editor.getText())", delegate: liveMgr)
require(syncLuaRes.success && syncLuaRes.output.contains("sync140"), "Lua sync setText/getText failed")

// Backwards wrap-around search regression in ScintillaView.mm
liveView.setString("alpha one alpha two")
liveView.message(UInt32(2160), wParam: 0, lParam: 0)
let wrappedBack = liveView.findAndHighlightText("alpha", matchCase: true, wholeWord: false, scrollTo: false, wrap: true, backwards: true)
require(wrappedBack && liveView.message(UInt32(2143)) == 10, "Backwards wrap-around search failed")

require(ScintillaEditorCoordinator.advanceUTF8ByteOffset(in: "👋abc", from: 0) == 4, "UTF-8 advance failed")
require(ScintillaEditorCoordinator.retreatUTF8ByteOffset(in: "👋abc", from: 4) == 0, "UTF-8 retreat failed")
require(registry.detectLanguage(forFilename: "gui", content: "#!/usr/bin/wish\n").id == "tcl", "wish shebang failed")
require(registry.detectLanguage(forFilename: "cfg", content: "#!/usr/bin/env ssh\n").id == "plain_text", "ssh shebang false positive")
require(ConverterTools.hexToAscii("0X4142") == "AB", "Uppercase 0X hexToAscii failed")
require(DeveloperTools.decodeJwt("!!!.!!!.sig").error != nil, "Invalid JWT Base64 must error")

let recTmpDir = finderTmpDir.appendingPathComponent("recovery_v140")
let recV140 = AutosaveRecoveryManager(recoveryDirectory: recTmpDir, interval: 60)
let recDoc = EditorDocument(title: "tampered.txt", content: "clean", isModified: true, encoding: .shiftJIS)
require(recV140.saveSnapshot(for: recDoc), "saveSnapshot failed")
let snapFile = recTmpDir.appendingPathComponent("\(recDoc.id.uuidString).snapshot.json")
if let rawSnap = try? String(contentsOf: snapFile, encoding: .utf8) {
    try rawSnap.replacingOccurrences(of: "clean", with: "dirty").write(to: snapFile, atomically: true, encoding: .utf8)
}
require(recV140.loadPendingSnapshots().isEmpty, "Tampered snapshot must be rejected")
require(!FileManager.default.fileExists(atPath: snapFile.path), "Tampered snapshot must be pruned")

let roFile = finderTmpDir.appendingPathComponent("ro.txt")
try "keep".write(to: roFile, atomically: true, encoding: .utf8)
let roDoc = EditorDocument(title: "ro.txt", fileURL: roFile, content: "overwrite", isReadOnly: true)
require(!liveMgr.saveDocument(roDoc, to: roFile), "Read-only overwrite must be blocked")

// Follow-up audit hardening checks
let roLuaMgr = DocumentManager()
roLuaMgr.activeDocument?.content = "locked"
roLuaMgr.activeDocument?.isReadOnly = true
roLuaMgr.editorSetText("mutated")
roLuaMgr.editorClear()
require(roLuaMgr.activeDocument?.content == "locked", "Read-only Lua mutation must be blocked")
require(MimeTools.quotedPrintableDecode("e\u{0301}=21") == "e\u{0301}!", "QP combining scalar lost")
require(CheckUpdateDialogView.isAllowedReleaseURL("https://github.com/alsyundawy/NotepadMac/releases/tag/v1.4.0"), "Valid release URL rejected")
require(!CheckUpdateDialogView.isAllowedReleaseURL("https://github.com/alsyundawy/NotepadMac.evil.com/releases"), "Spoofed release URL prefix allowed")
require(!CheckUpdateDialogView.isAllowedReleaseURL("https://github.com/alsyundawy/NotepadMac/../other/releases"), "Release URL path traversal allowed")

print("✅ All NotepadMac v\(AppMetadata.version) empirical checks PASSED!")
print("   Languages verified in Lexilla \(AppMetadata.lexillaVersion): \(registry.languages.count)")
print("   Scintilla Cocoa \(AppMetadata.scintillaVersion) + CLua \(AppMetadata.luaVersion) verified OK")
SWIFT_TEST_EOF

LINK_LIST_CLEAN=$(
  tr -d '"' <"${BIN_PATH}/NotepadMac.product/Objects.LinkFileList"
)
OBJECT_FILES=()
while IFS= read -r obj_line; do
  [[ -n ${obj_line} ]] && OBJECT_FILES+=("${obj_line}")
done <<<"${LINK_LIST_CLEAN}"

swiftc \
  -j "${SWIFT_BUILD_JOBS}" \
  -I "${BIN_PATH}/Modules" \
  -Xcc -fmodule-map-file="${REPO_ROOT}/Sources/ScintillaCocoa/include/module.modulemap" \
  -Xcc -I -Xcc "${REPO_ROOT}/Sources/ScintillaCocoa/include" \
  -Xcc -fmodule-map-file="${REPO_ROOT}/Sources/CLua/include/module.modulemap" \
  -Xcc -I -Xcc "${REPO_ROOT}/Sources/CLua/include" \
  -Xcc -fmodule-map-file="${REPO_ROOT}/Sources/CLuaExtensions/include/module.modulemap" \
  -Xcc -I -Xcc "${REPO_ROOT}/Sources/CLuaExtensions/include" \
  -Xcc -fmodule-map-file="${REPO_ROOT}/Sources/CUchardet/include/module.modulemap" \
  -Xcc -I -Xcc "${REPO_ROOT}/Sources/CUchardet/include" \
  -Xcc -fmodule-map-file="${REPO_ROOT}/Sources/CPCRE2/include/module.modulemap" \
  -Xcc -I -Xcc "${REPO_ROOT}/Sources/CPCRE2/include" \
  -Xcc -fmodule-map-file="${REPO_ROOT}/Sources/CMarkdown/include/module.modulemap" \
  -Xcc -I -Xcc "${REPO_ROOT}/Sources/CMarkdown/include" \
  -Xcc -fmodule-map-file="${REPO_ROOT}/Sources/CTreeSitter/include/module.modulemap" \
  -Xcc -I -Xcc "${REPO_ROOT}/Sources/CTreeSitter/include" \
  -L "${BIN_PATH}" \
  "${OBJECT_FILES[@]}" \
  "${RUNNER_SRC}" \
  -lc++ -framework AppKit -framework SwiftUI -framework Cocoa -framework QuartzCore -framework Security -framework CryptoKit -framework WebKit \
  -o "${RUNNER_BIN}"

verify_static_linkage() {
  local target_bin="$1"
  [[ -f ${target_bin} ]] || return 0
  local bad_dylibs
  bad_dylibs=$(otool -L "${target_bin}" | tail -n +2 | grep -E '^[[:space:]]*(/usr/local/|/opt/homebrew/|/Users/|/Library/)' || true)
  if [[ -n ${bad_dylibs} ]]; then
    echo "❌ Non-system dynamic library detected in ${target_bin}:" >&2
    echo "${bad_dylibs}" >&2
    exit 1
  fi
}

verify_static_linkage "${RUNNER_BIN}"
verify_static_linkage "${BIN_PATH}/NotepadMac"

python3 "${REPO_ROOT}/scripts/generate_app_icon.py" --verify
if [[ -f "${REPO_ROOT}/build/NotepadMac.app/Contents/Resources/AppIcon.icns" ]]; then
  cmp -s "${REPO_ROOT}/Resources/AppIcon.icns" "${REPO_ROOT}/build/NotepadMac.app/Contents/Resources/AppIcon.icns"
fi

"${RUNNER_BIN}"
echo "=== All NotepadMac Unit & Engine Tests Passed Successfully ==="
