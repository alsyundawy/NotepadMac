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

public struct AboutView: View {
    @ObservedObject var documentManager: DocumentManager
    @State private var selectedTab: Int = 0

    public init(documentManager: DocumentManager) {
        self.documentManager = documentManager
    }

    public var body: some View {
        VStack(spacing: 0) {
            headerSection
            Divider()
            tabPickerSection
            Divider()
            selectedTabContent
            Divider()
            footerSection
        }
        .frame(width: 540, height: 480)
        .background(Color(NSColor.windowBackgroundColor))
        .foregroundColor(Color(NSColor.labelColor))
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 16) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 64, height: 64)
                .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
                .accessibility(label: Text(AppMetadata.appName))

            VStack(alignment: .leading, spacing: 3) {
                Text(AppMetadata.appName)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(Color(NSColor.labelColor))

                Text("Version \(AppMetadata.bundleShortVersion) (Build \(AppMetadata.buildNumber)) • \(AppMetadata.license)")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(Color(NSColor.secondaryLabelColor))

                Text("Universal Mach-O (Apple Silicon arm64 & Intel x86_64) • \(AppMetadata.minimumMacOS)+")
                    .font(.system(size: 10))
                    .foregroundColor(Color.accentColor)
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
    }

    // MARK: - Tab Picker

    private var tabPickerSection: some View {
        HStack {
            Picker("", selection: $selectedTab) {
                Text(loc("about_tab")).tag(0)
                Text(loc("credits_sources_tab")).tag(1)
                Text(loc("license_tab")).tag(2)
            }
            .pickerStyle(SegmentedPickerStyle())
            .frame(maxWidth: 360)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.4))
    }

    // MARK: - Content Selector

    @ViewBuilder
    private var selectedTabContent: some View {
        switch selectedTab {
        case 0:
            aboutTabContent
        case 1:
            creditsTabContent
        case 2:
            licenseTabContent
        default:
            aboutTabContent
        }
    }

    // MARK: - Tab 1: About

    private var aboutTabContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Architecture & Components")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(NSColor.labelColor))

                VStack(spacing: 8) {
                    EngineInfoRow(
                        title: "Scintilla Cocoa",
                        version: "v\(AppMetadata.scintillaVersion)",
                        detail: "Native \(AppMetadata.cppStandard) editing engine, line layout & styling"
                    )
                    EngineInfoRow(
                        title: "Lexilla Lexers",
                        version: "v\(AppMetadata.lexillaVersion)",
                        detail: "\(LexerRegistry.shared.languages.count) language profiles with lexer-aware highlighting & folding"
                    )
                    EngineInfoRow(
                        title: "Embedded Lua",
                        version: "v\(AppMetadata.luaVersion)",
                        detail: "High-performance editor scripting & macro automation"
                    )
                    EngineInfoRow(
                        title: "Native Chrome",
                        version: "SwiftUI + AppKit",
                        detail: "Pure macOS cocoa application with zero Electron overhead"
                    )
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(NSColor.controlBackgroundColor).opacity(0.5))
                )

                Text("Key Highlights")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(NSColor.labelColor))

                VStack(alignment: .leading, spacing: 4) {
                    FeatureCheckRow(text: "\(LexerRegistry.shared.languages.count) Lexilla \(AppMetadata.lexillaVersion) language definitions with lexer-aware syntax highlighting & folding")
                    FeatureCheckRow(text: "Dedicated Find, Replace & Mark Hub with line bookmarks and indicator 8")
                    FeatureCheckRow(text: "Developer & Security Tools Hub (HTML/CSS/JS/JSON Minifier, HTML Encrypt/Decrypt, File Checksums)")
                    FeatureCheckRow(text: "Data Loss Prevention Guard with native confirmation alerts on close and quit (⌘Q)")
                    FeatureCheckRow(text: "\(Theme.allThemes.count) handcrafted developer color themes with dark/light auto-sync")
                    FeatureCheckRow(text: "Native Format menu with case conversions and block indent/outdent")
                    FeatureCheckRow(text: "NotepadNext-style attached tabs with custom colors, quick-jump switcher, reorder & zero focus ring")
                    FeatureCheckRow(text: "Autosave snapshot daemon & crash recovery manager with SHA-256 integrity")
                    FeatureCheckRow(text: "Tab renaming (untitled & disk files) and custom tab coloring with 10 presets & ColorPicker")
                    FeatureCheckRow(text: "Embedded sandboxed Lua \(AppMetadata.luaVersion) scripting console with direct editor.* APIs")
                }
            }
            .padding(18)
        }
    }

    // MARK: - Tab 2: Credits & Sources

    private var creditsTabContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Third-Party Open Source Components")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color(NSColor.labelColor))

                Text(
                    "NotepadMac integrates and links against the following open source " +
                    "works in strict compliance with their respective permissive licenses:"
                )
                .font(.system(size: 11))
                .foregroundColor(Color(NSColor.secondaryLabelColor))

                CreditBlockView(
                    name: "Scintilla (v\(AppMetadata.scintillaVersion)) & Lexilla (v\(AppMetadata.lexillaVersion))",
                    author: "Neil Hodgson & Contributors <neilh@scintilla.org>",
                    licenseName: "HPND (Historical Permission Notice and Disclaimer)",
                    description: (
                        "Provides the native \(AppMetadata.cppStandard) document buffer, styling, " +
                        "bidi layout, margin rendering, and \(LexerRegistry.shared.languages.count) configured language lexers."
                    )
                )

                CreditBlockView(
                    name: "Lua Programming Language (v5.5.1)",
                    author: "Roberto Ierusalimschy, Waldemar Celes, Luiz Henrique de Figueiredo (PUC-Rio)",
                    licenseName: "MIT License",
                    description: (
                        "Provides the embedded scripting engine for macros, " +
                        "automation, and editor state manipulation via CLua bridge."
                    )
                )

                CreditBlockView(
                    name: "SparkNotePad",
                    author: "Harry Dertin Sutisna Alsyundawy (@alsyundawy) & ALSYUNDAWY IT SOLUTION",
                    licenseName: "GPL-3.0-or-later",
                    description: (
                        "Provides the architectural design, \(Theme.allThemes.count) curated themes, " +
                        "multi-category Developer Tools, and desktop editor ergonomics."
                    )
                )

                CreditBlockView(
                    name: "NotepadNext",
                    author: "Alexey Shcherbakov & Contributors",
                    licenseName: "GPL-3.0-or-later",
                    description: (
                        "Inspired the attached top-rounded document tab silhouette, accent stripes, " +
                        "and quick-actions tab strip ergonomics."
                    )
                )

                CreditBlockView(
                    name: "Notepad++",
                    author: "Don Ho & Notepad++ Contributors",
                    licenseName: "GPL-3.0-or-later",
                    description: (
                        "Pioneered the classic desktop tabbed editing paradigm, " +
                        "Find/Replace/Mark indicators, and line bookmarking workflows."
                    )
                )

                CreditBlockView(
                    name: "Notepad--",
                    author: "cxasm & Contributors",
                    licenseName: "GPL-3.0-or-later",
                    description: (
                        "Cross-platform desktop text editor inspiring clean, fast " +
                        "native C++/Qt and Cocoa architecture and modern utility tools."
                    )
                )

                CreditBlockView(
                    name: "Notepad2 / Notepad3 / Notepad4",
                    author: "Florian Balmer, Kai Liu, Rizonesoft, Zufuliu",
                    licenseName: "BSD-3-Clause",
                    description: (
                        "Pioneered lightweight Scintilla desktop editor optimizations, " +
                        "encoding auto-detection, and streamlined developer ergonomics."
                    )
                )

                CreditBlockView(
                    name: "Apple AppKit & SwiftUI Frameworks",
                    author: "Apple Inc.",
                    licenseName: "macOS Platform SDK",
                    description: (
                        "Provides the native Cocoa windowing system, menu hierarchies, " +
                        "accessibility features, and modern declarative user interface."
                    )
                )
            }
            .padding(18)
        }
    }

    // MARK: - Tab 3: GPLv3 License

    private var licenseTabContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    CompatSymbol("checkmark.seal", size: 12)
                        .foregroundColor(.blue)
                    Text("GNU General Public License v3.0 (GPLv3)")
                        .font(.system(size: 12, weight: .bold))
                }

                Text(
                    "NotepadMac is free software: you can redistribute it and/or " +
                    "modify it under the terms of the GNU General Public License as " +
                    "published by the Free Software Foundation, either version 3 of the " +
                    "License, or (at your option) any later version."
                )
                .font(.system(size: 11))
                .foregroundColor(Color(NSColor.secondaryLabelColor))

                Text(
                    "This program is distributed in the hope that it will be useful, " +
                    "but WITHOUT ANY WARRANTY; without even the implied warranty of " +
                    "MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the " +
                    "GNU General Public License for more details."
                )
                .font(.system(size: 10, design: .monospaced))
                .padding(8)
                .background(Color(NSColor.controlBackgroundColor).opacity(0.6))
                .cornerRadius(6)

                Text("License Compatibility Notice")
                    .font(.system(size: 11, weight: .bold))

                Text(
                    "Scintilla/Lexilla (HPND) and Lua (MIT) are permissive open source " +
                    "licenses fully compatible with GPLv3. Linking against these libraries " +
                    "preserves original author copyrights and attribution without conflict."
                )
                .font(.system(size: 10))
                .foregroundColor(Color(NSColor.secondaryLabelColor))
            }
            .padding(18)
        }
    }

    // MARK: - Footer

    private var footerSection: some View {
        HStack {
            Button(
                action: {
                    if let url = URL(string: "https://github.com/alsyundawy/NotepadMac") {
                        NSWorkspace.shared.open(url)
                    }
                },
                label: {
                    HStack(spacing: 4) {
                        CompatSymbol("link", size: 10)
                        Text("GitHub Repository")
                            .font(.system(size: 11))
                    }
                }
            )
            .buttonStyle(SecondaryButtonStyle())

            Button(loc("check_updates")) {
                documentManager.isAboutPresented = false
                documentManager.showCheckForUpdates()
            }
            .buttonStyle(SecondaryButtonStyle())
            .font(.system(size: 11))

            Spacer()

            Button(loc("done")) {
                documentManager.isAboutPresented = false
            }
            .buttonStyle(ProminentButtonStyle())
            .font(.system(size: 11))
            .compatDefaultAction()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.8))
    }
}

// MARK: - Helper Views

struct EngineInfoRow: View {
    let title: String
    let version: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color(NSColor.labelColor))
                    Text(version)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.blue.opacity(0.15))
                        .foregroundColor(.blue)
                        .cornerRadius(3)
                }
                Text(detail)
                    .font(.system(size: 10))
                    .foregroundColor(Color(NSColor.secondaryLabelColor))
            }
            Spacer()
        }
    }
}

struct CreditBlockView: View {
    let name: String
    let author: String
    let licenseName: String
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(name)
                    .font(.system(size: 11, weight: .bold))
                Spacer()
                Text(licenseName)
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Color.green.opacity(0.15))
                    .foregroundColor(.green)
                    .cornerRadius(3)
            }
            Text(author)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color(NSColor.secondaryLabelColor))
            Text(description)
                .font(.system(size: 10))
                .foregroundColor(Color(NSColor.secondaryLabelColor))
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(NSColor.controlBackgroundColor).opacity(0.5))
        )
    }
}

struct FeatureCheckRow: View {
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            CompatSymbol("checkmark.circle", size: 10)
                .foregroundColor(.green)
            Text(text)
                .font(.system(size: 11))
                .foregroundColor(Color(NSColor.secondaryLabelColor))
        }
    }
}
