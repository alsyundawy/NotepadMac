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

import Foundation

public struct LanguageDefinition: Identifiable, Hashable {
    public let id: String
    public let displayName: String
    public let lexerID: String
    public let fileExtensions: [String]
    public let keywords: String
    public let keywordSets: [Int: String]
    public let lexerProperties: [String: String]
    public let isFoldable: Bool

    public var name: String { displayName }

    /// Combined tokens from primary keywords and secondary keyword sets for autocomplete.
    public var autocompleteKeywords: [String] {
        var combined = [keywords]
        for index in keywordSets.keys.sorted() {
            if let extra = keywordSets[index], !extra.isEmpty {
                combined.append(extra)
            }
        }
        return combined
            .joined(separator: " ")
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { $0.count >= 2 }
    }

    public init(
        id: String,
        displayName: String,
        lexerID: String,
        fileExtensions: [String],
        keywords: String = "",
        keywordSets: [Int: String] = [:],
        lexerProperties: [String: String] = [:],
        isFoldable: Bool = true
    ) {
        self.id = id
        self.displayName = displayName
        self.lexerID = lexerID
        self.fileExtensions = fileExtensions
        self.keywords = keywords
        self.keywordSets = keywordSets
        self.lexerProperties = lexerProperties
        self.isFoldable = isFoldable
    }
}

public struct LanguageGroup: Identifiable, Hashable {
    public var id: String { letter }
    public let letter: String
    public let languages: [LanguageDefinition]

    public init(letter: String, languages: [LanguageDefinition]) {
        self.letter = letter
        self.languages = languages
    }
}

public final class LexerRegistry {
    public static let shared = LexerRegistry()

    public let languages: [LanguageDefinition]

    public var plainTextLanguage: LanguageDefinition {
        languages.first(where: { $0.id == "plain_text" }) ?? LexerRegistry.langPlainText
    }

    public var alphabeticalLanguages: [LanguageDefinition] {
        languages.sorted {
            $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending
        }
    }

    public var alphabeticalGroups: [LanguageGroup] {
        let nonPlain = languages.filter { $0.id != "plain_text" }
        let grouped = Dictionary(grouping: nonPlain) { lang -> String in
            String(lang.displayName.prefix(1).uppercased())
        }
        return grouped.keys.sorted().map { letter in
            let sortedLangs = (grouped[letter] ?? []).sorted {
                $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending
            }
            return LanguageGroup(letter: letter, languages: sortedLangs)
        }
    }

    private init() {
        self.languages = LexerRegistry.buildLanguageList()
    }

    public func language(forExtension ext: String) -> LanguageDefinition {
        let cleanExt = ext.lowercased().trimmingCharacters(
            in: CharacterSet(charactersIn: ".")
        )
        for lang in languages where lang.fileExtensions.contains(cleanExt) {
            return lang
        }
        return plainTextLanguage
    }

    public func detectLanguage(forFilename filename: String, content: String = "") -> LanguageDefinition {
        let nsFilename = filename as NSString
        let baseName = nsFilename.lastPathComponent.lowercased()

        // Special exact filename handling first (before extension matching)
        if let exactMatch = detectExactFilename(baseName) {
            return exactMatch
        }

        let ext = nsFilename.pathExtension
        if !ext.isEmpty {
            let found = language(forExtension: ext)
            if found.id != "plain_text" {
                return found
            }
        }

        // Content-based heuristic inspection (shebangs and markup headers)
        if !content.isEmpty, let detected = detectFromContent(content) {
            return detected
        }

        return plainTextLanguage
    }

    private func detectExactFilename(_ lowerName: String) -> LanguageDefinition? {
        switch lowerName {
        case "makefile", "gnumakefile", "justfile":
            return language(forId: "makefile")
        case "dockerfile", "containerfile":
            return language(forId: "dockerfile")
        case "cmakelists.txt":
            return language(forId: "cmake")
        case "cargo.toml", "pyproject.toml", "poetry.toml", "rustfmt.toml":
            return language(forId: "toml")
        case "cargo.lock", "tsconfig.json", "package.json", "composer.json":
            return language(forId: "json")
        case "rakefile", "gemfile", "podfile", "fastfile", "vagrantfile":
            return language(forId: "ruby")
        case "meson.build", "sconstruct", "wscript", "build.bazel":
            return language(forId: "python")
        case "build.gradle", "settings.gradle", "jenkinsfile":
            return language(forId: "groovy")
        case ".bashrc", ".bash_profile", ".zshrc", ".zshenv", ".zprofile", ".profile":
            return language(forId: "bash")
        case ".gitignore", ".gitattributes", ".editorconfig", ".npmrc", ".env":
            return language(forId: "props")
        case "crontab":
            return language(forId: "crontab")
        case "nginx.conf", "httpd.conf", ".htaccess":
            return language(forId: "conf")
        default:
            return nil
        }
    }

    private func detectFromContent(_ content: String) -> LanguageDefinition? {
        let firstLine = content
            .components(separatedBy: .newlines)
            .first?
            .trimmingCharacters(in: .whitespaces) ?? ""

        if firstLine.hasPrefix("#!") {
            let lower = firstLine.lowercased()
            if lower.contains("bash") || lower.contains("zsh") || lower.contains("sh") || lower.contains("fish") {
                return language(forId: "bash")
            }
            if lower.contains("python") {
                return language(forId: "python")
            }
            if lower.contains("ts-node") || lower.contains("tsx") {
                return language(forId: "typescript")
            }
            if lower.contains("node") || lower.contains("deno") || lower.contains("bun") || lower.contains("javascript") {
                return language(forId: "javascript")
            }
            if lower.contains("perl") {
                return language(forId: "perl")
            }
            if lower.contains("ruby") {
                return language(forId: "ruby")
            }
            if lower.contains("lua") {
                return language(forId: "lua")
            }
            if lower.contains("php") {
                return language(forId: "php")
            }
            if lower.contains("pwsh") || lower.contains("powershell") {
                return language(forId: "powershell")
            }
            if lower.contains("julia") {
                return language(forId: "julia")
            }
            if lower.contains("raku") || lower.contains("perl6") {
                return language(forId: "raku")
            }
            if lower.contains("rscript") {
                return language(forId: "r")
            }
        }

        if firstLine.hasPrefix("<?php") {
            return language(forId: "php")
        }
        if firstLine.hasPrefix("<?xml") {
            return language(forId: "xml")
        }
        let lowerFirst = firstLine.lowercased()
        if lowerFirst.contains("<!doctype html") || lowerFirst.contains("<html") {
            return language(forId: "html")
        }

        return nil
    }

    public func language(forId id: String) -> LanguageDefinition {
        return languages.first(where: { $0.id == id }) ?? plainTextLanguage
    }
}
