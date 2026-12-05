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
import SwiftUI

public enum LineEnding: String, CaseIterable, Identifiable {
    case unixLF = "Unix (LF)"
    case windowsCRLF = "Windows (CRLF)"
    case macCR = "Mac (CR)"

    public var id: String { rawValue }

    public var separator: String {
        switch self {
        case .unixLF: return "\n"
        case .windowsCRLF: return "\r\n"
        case .macCR: return "\r"
        }
    }

    public static func detect(in text: String) -> LineEnding {
        if text.contains("\r\n") {
            return .windowsCRLF
        } else if text.contains("\n") {
            return .unixLF
        } else if text.contains("\r") {
            return .macCR
        }
        return .unixLF
    }
}

public final class EditorDocument: Identifiable, ObservableObject, Hashable {
    public let id: UUID
    @Published public var title: String
    @Published public var fileURL: URL?
    @Published public var content: String {
        didSet {
            if oldValue != content {
                isModified = true
            }
        }
    }
    @Published public var isModified: Bool
    @Published public var isReadOnly: Bool
    @Published public var encoding: String.Encoding
    @Published public var lineEnding: LineEnding
    @Published public var language: LanguageDefinition
    @Published public var cursorLine: Int
    @Published public var cursorColumn: Int
    @Published public var selectionLength: Int
    @Published public var zoomOffset: Int
    @Published public var tagColorHex: String?
    @Published public var gitBranch: String?

    public init(
        id: UUID = UUID(),
        title: String = "Untitled",
        fileURL: URL? = nil,
        content: String = "",
        isModified: Bool = false,
        isReadOnly: Bool = false,
        encoding: String.Encoding = .utf8,
        lineEnding: LineEnding = .unixLF,
        language: LanguageDefinition = LexerRegistry.shared.plainTextLanguage,
        cursorLine: Int = 1,
        cursorColumn: Int = 1,
        selectionLength: Int = 0,
        zoomOffset: Int = 0,
        tagColorHex: String? = nil
    ) {
        self.id = id
        self.title = title
        self.fileURL = fileURL
        self.content = content
        self.isModified = isModified
        self.isReadOnly = isReadOnly
        self.encoding = encoding
        self.lineEnding = lineEnding
        self.language = language
        self.cursorLine = cursorLine
        self.cursorColumn = cursorColumn
        self.selectionLength = selectionLength
        self.zoomOffset = zoomOffset
        self.tagColorHex = tagColorHex
    }

    public static func == (lhs: EditorDocument, rhs: EditorDocument) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    public var encodingName: String {
        switch encoding {
        case .utf8: return "UTF-8"
        case .utf16: return "UTF-16"
        case .utf16LittleEndian: return "UTF-16LE"
        case .utf16BigEndian: return "UTF-16BE"
        case .utf32LittleEndian: return "UTF-32LE"
        case .utf32BigEndian: return "UTF-32BE"
        case .ascii: return "ASCII"
        case .isoLatin1: return "ISO-8859-1"
        case .isoLatin2: return "ISO-8859-2"
        case .macOSRoman: return "Mac Roman"
        case .shiftJIS: return "Shift_JIS"
        case .japaneseEUC: return "EUC-JP"
        case .iso2022JP: return "ISO-2022-JP"
        case .windowsCP1250: return "Windows-1250"
        case .windowsCP1251: return "Windows-1251"
        case .windowsCP1252: return "Windows-1252"
        case .windowsCP1253: return "Windows-1253"
        case .windowsCP1254: return "Windows-1254"
        default:
            let cfEncoding = CFStringConvertNSStringEncodingToEncoding(encoding.rawValue)
            if let iana = CFStringConvertEncodingToIANACharSetName(cfEncoding) as String?, !iana.isEmpty {
                return iana.uppercased()
            }
            return "Unicode"
        }
    }

    public var fileSizeDescription: String {
        let bytes = content.utf8.count
        if bytes < 1024 {
            return "\(bytes) B"
        } else if bytes < 1024 * 1024 {
            return String(format: "%.1f KB", Double(bytes) / 1024.0)
        } else {
            return String(format: "%.1f MB", Double(bytes) / (1024.0 * 1024.0))
        }
    }

    public var lineCount: Int {
        if content.isEmpty { return 1 }
        return content.utf8.reduce(1) { $0 + ($1 == UInt8(ascii: "\n") ? 1 : 0) }
    }
}
