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

public struct ToolsDialogView: View {
    @ObservedObject var documentManager: DocumentManager
    @State private var selectedTab: Int = 0

    // Shared input/output state
    @State private var inputText: String = ""
    @State private var outputText: String = ""
    @State private var statusNote: String = ""

    // Hash state
    @State private var selectedHashAlgo: HashAlgorithm = .sha256
    @State private var compareHashInput: String = ""
    @State private var hashMatchStatus: String?
    @State private var isFileHashMode: Bool = false
    @State private var selectedFileUrl: URL?
    @State private var selectedFileSizeString: String = ""
    @State private var secondCompareFileUrl: URL?
    @State private var secondCompareFileSizeString: String = ""

    // MIME state
    @State private var isBase64Padding: Bool = true

    // Converter state
    @State private var converterSourceBase: NumberBase = .decimal
    @State private var converterTargetBase: NumberBase = .hexadecimal

    // Encryption state
    @State private var cryptoPassphrase: String = ""
    @State private var passwordStrength: PasswordStrength = PasswordStrength(score: 0, label: "Empty", isStrong: false)

    // Developer tools state
    @State private var jsonIndentSpaces: Int = 2
    @State private var uuidUppercase: Bool = false
    @State private var uuidBraces: Bool = false
    @State private var uuidHyphens: Bool = true

    public init(documentManager: DocumentManager, initialTab: Int = 0) {
        self.documentManager = documentManager
        self._selectedTab = State(initialValue: initialTab)
    }

    public var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider().background(Color.white.opacity(0.12))
            tabSelector
            Divider().background(Color.white.opacity(0.12))
            tabContentSection
            Divider().background(Color.white.opacity(0.12))
            footerBar
        }
        .frame(width: 680, height: 530)
        .background(Color(NSColor.windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .onAppear {
            loadInitialText()
        }
    }

    // MARK: - Header Bar

    private var headerBar: some View {
        HStack {
            CompatSymbol("wrench.and.screwdriver", size: 15)
                .foregroundColor(.blue)

            Text(loc("tools_hub"))
                .font(.system(size: 14, weight: .bold))

            Spacer()

            ModalCloseButton {
                documentManager.isToolsDialogPresented = false
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(NSColor.controlBackgroundColor))
    }

    // MARK: - Tab Selector

    private var tabSelector: some View {
        Picker("", selection: $selectedTab) {
            Text(loc("hash_tools")).tag(0)
            Text(loc("mime_tools")).tag(1)
            Text(loc("converter")).tag(2)
            Text(loc("encryption")).tag(3)
            Text(loc("developer_tools")).tag(4)
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
    }

    // MARK: - Tab Content

    @ViewBuilder
    private var tabContentSection: some View {
        VStack(spacing: 12) {
            switch selectedTab {
            case 0: hashTab
            case 1: mimeTab
            case 2: converterTab
            case 3: cryptoTab
            default: devToolsTab
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    // MARK: - Tab 0: Hash & Checksums

    private var hashTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Picker("", selection: $isFileHashMode) {
                    Text(loc("text_hash")).tag(false)
                    Text(loc("file_checksum")).tag(true)
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(width: 220)

                Spacer()

                Text(loc("hash_algorithm") + ":")
                    .font(.subheadline)

                Picker("", selection: $selectedHashAlgo) {
                    ForEach(HashAlgorithm.allCases) { algo in
                        Text(algo.rawValue).tag(algo)
                    }
                }
                .frame(width: 120)
                .compatOnChange(of: selectedHashAlgo) { _ in
                    if isFileHashMode, let url = selectedFileUrl {
                        runFileHash(url: url)
                    }
                }

                if !isFileHashMode {
                    Button(loc("generate_hash")) {
                        outputText = HashTools.computeHash(inputText, algorithm: selectedHashAlgo)
                        checkHashComparison()
                    }
                    .buttonStyle(ProminentButtonStyle())
                }
            }

            if isFileHashMode {
                fileHashSection
            } else {
                inputEditorBox(placeholder: "Enter text to compute checksum...")
            }

            outputDisplayBox(title: "\(loc("computed_digest")) (\(selectedHashAlgo.rawValue)):")

            HStack {
                Text(loc("verify_hash"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("Paste expected hash to verify match...", text: $compareHashInput)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.system(size: 11, design: .monospaced))
                    .compatOnChange(of: compareHashInput) { _ in checkHashComparison() }

                if let match = hashMatchStatus {
                    Text(match)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(match.contains("MATCH") ? .green : .red)
                }
            }
        }
    }

    private var fileHashSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Button(loc("choose_file")) {
                    chooseMainFile()
                }
                .buttonStyle(ProminentButtonStyle())

                if let url = selectedFileUrl {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(url.lastPathComponent)
                            .font(.system(size: 12, weight: .bold))
                            .lineLimit(1)
                        Text("\(url.path) • \(selectedFileSizeString)")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                } else {
                    Text("No file chosen yet. Click to select any file to hash.")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button(loc("compare_file")) {
                    chooseSecondFileAndCompare()
                }
                .disabled(selectedFileUrl == nil)
            }
            .padding(10)
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            .cornerRadius(6)

            if let secondUrl = secondCompareFileUrl {
                HStack(spacing: 8) {
                    CompatSymbol("doc", size: 11)
                        .foregroundColor(.secondary)
                    Text("Compared against: \(secondUrl.lastPathComponent) (\(secondCompareFileSizeString))")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                    Spacer()
                }
            }
        }
    }

    private func chooseMainFile() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        if panel.runModal() == .OK, let url = panel.url {
            selectedFileUrl = url
            if let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
               let size = attrs[.size] as? Int64 {
                selectedFileSizeString = ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
            }
            runFileHash(url: url)
        }
    }

    private func chooseSecondFileAndCompare() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.message = "Select a second file to compare checksums"
        if panel.runModal() == .OK, let url = panel.url {
            secondCompareFileUrl = url
            if let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
               let size = attrs[.size] as? Int64 {
                secondCompareFileSizeString = ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
            }
            if let secondHash = try? HashTools.computeFileHash(at: url, algorithm: selectedHashAlgo) {
                compareHashInput = secondHash
                checkHashComparison()
            }
        }
    }

    private func runFileHash(url: URL) {
        do {
            let digest = try HashTools.computeFileHash(at: url, algorithm: selectedHashAlgo)
            outputText = digest
            checkHashComparison()
        } catch {
            outputText = "Error reading file: \(error.localizedDescription)"
        }
    }

    private func checkHashComparison() {
        guard !compareHashInput.isEmpty && !outputText.isEmpty else {
            hashMatchStatus = nil
            return
        }
        let cleanExpected = compareHashInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let cleanOutput = outputText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if cleanExpected == cleanOutput {
            hashMatchStatus = "✓ MATCH"
        } else {
            hashMatchStatus = "✗ MISMATCH"
        }
    }

    // MARK: - Tab 1: MIME & Encoding

    private var mimeTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            inputEditorBox(placeholder: "Enter text to encode/decode...")

            HStack(spacing: 8) {
                toolsDropdownMenu("Base64") {
                    [
                        .action(title: loc("base64_encode")) {
                            outputText = MimeTools.base64Encode(inputText, withPadding: isBase64Padding)
                        },
                        .action(title: loc("base64_encode_by_line")) {
                            outputText = MimeTools.base64EncodeByLine(inputText)
                        },
                        .action(title: loc("base64_decode")) {
                            outputText = MimeTools.base64Decode(inputText)
                        },
                        .action(title: loc("base64_decode_by_line")) {
                            outputText = MimeTools.base64DecodeByLine(inputText)
                        }
                    ]
                }

                toolsDropdownMenu("URL (RFC 3986)") {
                    [
                        .action(title: loc("url_encode")) {
                            outputText = MimeTools.urlEncode(inputText)
                        },
                        .action(title: loc("url_decode")) {
                            outputText = MimeTools.urlDecode(inputText)
                        }
                    ]
                }

                toolsDropdownMenu("HTML Entity") {
                    [
                        .action(title: loc("html_entity_encode")) {
                            outputText = MimeTools.htmlEntityEncode(inputText)
                        },
                        .action(title: loc("html_entity_decode")) {
                            outputText = MimeTools.htmlEntityDecode(inputText)
                        }
                    ]
                }

                toolsDropdownMenu("Quoted-Printable") {
                    [
                        .action(title: loc("quoted_printable_encode")) {
                            outputText = MimeTools.quotedPrintableEncode(inputText)
                        },
                        .action(title: loc("quoted_printable_decode")) {
                            outputText = MimeTools.quotedPrintableDecode(inputText)
                        }
                    ]
                }

                Spacer()

                Toggle("Padding (=)", isOn: $isBase64Padding)
                    .toggleStyle(CheckboxToggleStyle())
                    .font(.caption)
            }

            outputDisplayBox(title: "Result:")
        }
    }

    // MARK: - Tab 2: Converter

    private var converterTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            inputEditorBox(placeholder: "Enter value or text to convert...")

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Number Base Conversion:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack {
                        Picker("From:", selection: $converterSourceBase) {
                            ForEach(NumberBase.allCases) { base in
                                Text(base.rawValue).tag(base)
                            }
                        }
                        .frame(width: 140)

                        CompatSymbol("arrow.right", size: 12)
                            .foregroundColor(.secondary)

                        Picker("To:", selection: $converterTargetBase) {
                            ForEach(NumberBase.allCases) { base in
                                Text(base.rawValue).tag(base)
                            }
                        }
                        .frame(width: 140)

                        Button(loc("convert_btn")) {
                            outputText = ConverterTools.convertNumber(
                                inputText,
                                from: converterSourceBase,
                                to: converterTargetBase
                            )
                        }
                    }
                }

                Spacer()
            }

            HStack(spacing: 8) {
                Button(loc("ascii_to_hex")) {
                    outputText = ConverterTools.asciiToHex(inputText)
                }
                Button(loc("hex_to_ascii")) {
                    outputText = ConverterTools.hexToAscii(inputText)
                }
                Button(loc("sentence_case")) {
                    outputText = ConverterTools.toSentenceCase(inputText)
                }
                Button(loc("invert_case")) {
                    outputText = ConverterTools.toInvertCase(inputText)
                }
            }

            outputDisplayBox(title: loc("converted_output"))
        }
    }

    // MARK: - Tab 3: Encryption (AES-256)

    private var cryptoTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SecureField(loc("passphrase") + "...", text: $cryptoPassphrase)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .compatOnChange(of: cryptoPassphrase) { val in
                        passwordStrength = CryptoTools.evaluatePasswordStrength(val)
                    }

                Text("\(loc("strength_label")) \(passwordStrength.label)")
                    .font(.caption)
                    .foregroundColor(passwordStrength.isStrong ? .green : (passwordStrength.score >= 40 ? .orange : .red))

                Spacer()

                Button(loc("encrypt_aes")) {
                    let res = CryptoTools.encrypt(text: inputText, passphrase: cryptoPassphrase)
                    outputText = res.success ? res.data : (res.errorMessage ?? "Error")
                }
                .buttonStyle(ProminentButtonStyle())

                Button(loc("decrypt_aes")) {
                    let res = CryptoTools.decrypt(ciphertext: inputText, passphrase: cryptoPassphrase)
                    outputText = res.success ? res.data : (res.errorMessage ?? "Error")
                }
            }

            inputEditorBox(placeholder: "Enter plain text to encrypt OR ciphertext to decrypt...")

            outputDisplayBox(title: loc("crypto_output"))
        }
    }

    // MARK: - Tab 4: Developer Tools

    private var devToolsTab: some View {
        VStack(alignment: .leading, spacing: 10) {
            inputEditorBox(placeholder: "Paste HTML, CSS, JavaScript, JSON, XML, or JWT token...")

            HStack(spacing: 8) {
                toolsDropdownMenu("HTML") {
                    [
                        .action(title: loc("html_format")) {
                            let res = DeveloperTools.formatHtml(inputText, indentSpaces: jsonIndentSpaces)
                            outputText = res.error ?? res.result
                        },
                        .action(title: loc("html_minify")) {
                            let res = DeveloperTools.minifyHtml(inputText)
                            outputText = res.error ?? res.result
                        },
                        .divider,
                        .action(title: loc("html_encrypt") + " (JS unescape)") {
                            let res = DeveloperTools.encryptHtml(inputText, method: .javascriptEscape)
                            outputText = res.error ?? res.result
                        },
                        .action(title: loc("html_encrypt") + " (Base64)") {
                            let res = DeveloperTools.encryptHtml(inputText, method: .base64)
                            outputText = res.error ?? res.result
                        },
                        .action(title: loc("html_encrypt") + " (Password AES)") {
                            let res = DeveloperTools.encryptHtml(
                                inputText,
                                method: .passwordProtected,
                                password: cryptoPassphrase
                            )
                            outputText = res.error ?? res.result
                        },
                        .divider,
                        .action(title: loc("html_decrypt")) {
                            let res = DeveloperTools.decryptHtml(inputText)
                            outputText = res.error ?? res.result
                        }
                    ]
                }

                toolsDropdownMenu("CSS") {
                    [
                        .action(title: loc("css_format")) {
                            let res = DeveloperTools.formatCss(inputText, indentSpaces: jsonIndentSpaces)
                            outputText = res.error ?? res.result
                        },
                        .action(title: loc("css_minify")) {
                            let res = DeveloperTools.minifyCss(inputText)
                            outputText = res.error ?? res.result
                        }
                    ]
                }

                toolsDropdownMenu("JS") {
                    [
                        .action(title: loc("js_format")) {
                            let res = DeveloperTools.formatJs(inputText, indentSpaces: jsonIndentSpaces)
                            outputText = res.error ?? res.result
                        },
                        .action(title: loc("js_minify")) {
                            let res = DeveloperTools.minifyJs(inputText)
                            outputText = res.error ?? res.result
                        }
                    ]
                }

                toolsDropdownMenu("JSON") {
                    [
                        .action(title: loc("format_json")) {
                            let res = DeveloperTools.formatJson(inputText, indentSpaces: jsonIndentSpaces)
                            outputText = res.error ?? res.result
                        },
                        .action(title: loc("minify_json")) {
                            let res = DeveloperTools.minifyJson(inputText)
                            outputText = res.error ?? res.result
                        }
                    ]
                }

                toolsDropdownMenu("XML") {
                    [
                        .action(title: loc("format_xml")) {
                            let res = DeveloperTools.formatXml(inputText)
                            outputText = res.error ?? res.result
                        },
                        .action(title: loc("minify_xml")) {
                            let res = DeveloperTools.minifyXml(inputText)
                            outputText = res.error ?? res.result
                        }
                    ]
                }

                Button(loc("jwt_decoder")) {
                    let res = DeveloperTools.decodeJwt(inputText)
                    if let err = res.error {
                        outputText = "JWT Error: \(err)"
                    } else if let info = res.info {
                        var out = "=== JWT HEADER ===\n\(info.headerJson)\n\n=== JWT PAYLOAD ===\n\(info.payloadJson)"
                        if let exp = info.expirationDate {
                            out += "\n\nExpiration: \(exp)"
                        }
                        outputText = out
                    }
                }

                Button(loc("generate_uuid")) {
                    outputText = DeveloperTools.generateUuid(
                        uppercase: uuidUppercase,
                        braces: uuidBraces,
                        hyphens: uuidHyphens
                    )
                }

                Button(loc("now_epoch")) {
                    let epoch = Int64(Date().timeIntervalSince1970)
                    outputText = "Epoch: \(epoch)\nISO: \(DeveloperTools.epochToIso(epoch))"
                }

                Spacer()
            }

            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Text("Indent:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Picker("", selection: $jsonIndentSpaces) {
                        Text("2").tag(2)
                        Text("4").tag(4)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .frame(width: 72)
                }

                Divider().frame(height: 14)

                HStack(spacing: 8) {
                    Text("UUID:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Toggle("A-Z", isOn: $uuidUppercase)
                        .toggleStyle(CheckboxToggleStyle())
                        .font(.caption)
                    Toggle("{ }", isOn: $uuidBraces)
                        .toggleStyle(CheckboxToggleStyle())
                        .font(.caption)
                    Toggle("-", isOn: $uuidHyphens)
                        .toggleStyle(CheckboxToggleStyle())
                        .font(.caption)
                }

                Spacer()
            }

            outputDisplayBox(title: loc("processed_output"))
        }
    }

    private func toolsDropdownMenu(
        _ title: String,
        items: @escaping () -> [CompatMenuItem]
    ) -> some View {
        CompatMenuButton(items: items) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.system(size: 12))
                CompatSymbol("chevron.down", size: 9, weight: .semibold)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 5)
                    .fill(Color.primary.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(Color.primary.opacity(0.22), lineWidth: 1)
            )
        }
    }

    // MARK: - Reusable Input & Output Helpers

    private func inputEditorBox(placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(loc("input_label"))
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button(loc("from_active_document")) {
                    inputText = documentManager.activeDocument?.content ?? ""
                }
                .font(.caption)
            }

            ZStack(alignment: .topLeading) {
                CompatTextEditor(text: $inputText, font: .monospacedSystemFont(ofSize: 11, weight: .regular))
                if inputText.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.secondary.opacity(0.65))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .allowsHitTesting(false)
                }
            }
            .frame(height: 100)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gray.opacity(0.3), lineWidth: 1))
        }
    }

    private func outputDisplayBox(title: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                if !outputText.isEmpty {
                    Button(loc("copy")) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(outputText, forType: .string)
                        statusNote = loc("copied")
                    }
                    .font(.caption)
                }
            }

            CompatTextEditor(text: $outputText, font: .monospacedSystemFont(ofSize: 11, weight: .regular))
                .frame(height: 110)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gray.opacity(0.3), lineWidth: 1))
        }
    }

    // MARK: - Footer Bar

    private var footerBar: some View {
        HStack {
            if !statusNote.isEmpty {
                Text(statusNote)
                    .font(.caption)
                    .foregroundColor(.green)
            }

            Spacer()

            Button(loc("apply_to_active_doc")) {
                if !outputText.isEmpty, let doc = documentManager.activeDocument {
                    doc.content = outputText
                    doc.isModified = true
                    statusNote = "Applied to \(doc.title)"
                }
            }
            .disabled(outputText.isEmpty || documentManager.activeDocument == nil)
            .font(.system(size: 12))

            Button(loc("close")) {
                documentManager.isToolsDialogPresented = false
            }
            .buttonStyle(ProminentButtonStyle())
            .font(.system(size: 12))
            .compatDefaultAction()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(NSColor.controlBackgroundColor))
    }

    private func loadInitialText() {
        if let doc = documentManager.activeDocument {
            inputText = doc.content
        }
    }
}
