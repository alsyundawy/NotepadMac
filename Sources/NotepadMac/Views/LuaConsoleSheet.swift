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

public struct LuaConsoleSheet: View {
    @ObservedObject var documentManager: DocumentManager
    @State private var scriptText: String = """
-- NotepadMac Lua Automation Script
print("Hello from Lua 5.5.1!")
print("Current document line count: " .. editor.getLineCount())
print("Current cursor line: " .. editor.getCurrentLine())
"""
    @State private var consoleOutput: String = ""
    @State private var isRunning: Bool = false
    @State private var selectedSample: String = "Default"

    public init(documentManager: DocumentManager) {
        self.documentManager = documentManager
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Header Bar
            HStack {
                HStack(spacing: 6) {
                    CompatSymbol("terminal.fill", size: 12)
                        .foregroundColor(.blue)
                    Text(loc("lua_console_header"))
                        .font(.system(size: 13, weight: .bold))
                }

                Spacer()

                // Sample scripts menu
                CompatMenuButton(items: {
                    [
                        .action(title: "Document Statistics") {
                            scriptText = """
                            local count = editor.getLineCount()
                            local text = editor.getText()
                            local bytes = string.len(text)
                            print("=== Document Statistics ===")
                            print("Total lines: " .. count)
                            print("Total characters (bytes): " .. bytes)
                            print("Current line: " .. editor.getCurrentLine())
                            """
                        },
                        .action(title: "Prepend Timestamp Header") {
                            scriptText = """
                            local dateStr = os.date("%Y-%m-%d %H:%M:%S")
                            local header = "# Document Header - " .. dateStr .. "\\n\\n"
                            editor.insertText(0, header)
                            print("Header inserted successfully.")
                            """
                        },
                        .action(title: "Uppercase Document") {
                            scriptText = """
                            local text = editor.getText()
                            editor.setText(string.upper(text))
                            print("Converted all text to UPPERCASE.")
                            """
                        },
                        .action(title: "Lowercase Document") {
                            scriptText = """
                            local text = editor.getText()
                            editor.setText(string.lower(text))
                            print("Converted all text to lowercase.")
                            """
                        },
                        .action(title: "Clear Document") {
                            scriptText = """
                            editor.clear()
                            print("Document cleared.")
                            """
                        }
                    ]
                }) {
                    Text(loc("sample_scripts"))
                        .font(.system(size: 11))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(4)
                }

                Button(loc("close")) {
                    documentManager.isLuaConsolePresented = false
                }
                .buttonStyle(SecondaryButtonStyle())
                .font(.system(size: 11))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(red: 0.14, green: 0.15, blue: 0.17))

            Divider()

            // Script Input & Output Split
            HSplitView {
                // Left: Script Editor
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(loc("script_editor"))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("editor.* API")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.top, 8)

                    CompatTextEditor(text: $scriptText)
                        .padding(6)
                        .background(Color(white: 0.12))
                        .cornerRadius(6)
                        .padding(.horizontal, 8)

                    HStack {
                        Button(action: runScript) {
                            HStack(spacing: 4) {
                                CompatSymbol("play.fill", size: 11, weight: .semibold)
                                Text(loc("run_script"))
                            }
                            .font(.system(size: 11, weight: .semibold))
                        }
                        .buttonStyle(ProminentButtonStyle())
                        .compatCommandReturnShortcut()

                        Spacer()

                        Button(loc("reset_engine")) {
                            documentManager.luaEngine.reset()
                            consoleOutput += "\n[Lua state re-initialized]\n"
                        }
                        .buttonStyle(SecondaryButtonStyle())
                        .font(.system(size: 11))
                    }
                    .padding(.horizontal, 10)
                    .padding(.bottom, 8)
                }
                .frame(minWidth: 320)

                // Right: Console Output Log
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(loc("execution_log"))
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Button(loc("clear_output")) {
                            consoleOutput = ""
                        }
                        .buttonStyle(PlainButtonStyle())
                        .font(.system(size: 10))
                        .foregroundColor(.blue)
                    }
                    .padding(.horizontal, 10)
                    .padding(.top, 8)

                    ScrollView {
                        Text(consoleOutput.isEmpty ? "Ready. Click 'Run Script' to execute." : consoleOutput)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(consoleOutput.contains("[Error]") ? .red : .primary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(8)
                    }
                    .background(Color(white: 0.10))
                    .cornerRadius(6)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 8)
                }
                .frame(minWidth: 280)
            }
        }
        .frame(minWidth: 640, minHeight: 400)
        .background(Color(red: 0.16, green: 0.18, blue: 0.20))
    }

    private func runScript() {
        isRunning = true
        let result = documentManager.luaEngine.execute(script: scriptText, delegate: documentManager)
        isRunning = false

        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        var newLog = "[\(timestamp)] "

        if result.success {
            newLog += "Success\n"
            if !result.output.isEmpty {
                newLog += result.output + "\n"
            }
        } else {
            newLog += "[Error] " + (result.error ?? "Script failed") + "\n"
            if !result.output.isEmpty {
                newLog += "Partial output:\n" + result.output + "\n"
            }
        }

        consoleOutput += newLog + "\n"
    }
}
