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
import CUchardet

public struct DetectedEncoding: Equatable {
    public let encoding: String.Encoding
    public let ianaName: String
    public let hasBOM: Bool

    public init(encoding: String.Encoding, ianaName: String, hasBOM: Bool) {
        self.encoding = encoding
        self.ianaName = ianaName
        self.hasBOM = hasBOM
    }
}

public enum EncodingDetector {
    private static let sampleLimit = 65_536

    public static func detect(data: Data) -> DetectedEncoding {
        guard !data.isEmpty else {
            return DetectedEncoding(encoding: .utf8, ianaName: "UTF-8", hasBOM: false)
        }

        if let bomResult = detectBOM(in: data) {
            return bomResult
        }

        // Valid UTF-8 / ASCII text is structurally unambiguous and stays UTF-8.
        if String(bytes: data, encoding: .utf8) != nil {
            return DetectedEncoding(encoding: .utf8, ianaName: "UTF-8", hasBOM: false)
        }

        let sample = data.prefix(sampleLimit)
        // Binary/NUL-heavy non-BOM buffers should not be misclassified as legacy 8-bit encodings.
        if sample.contains(0) {
            return DetectedEncoding(encoding: .utf8, ianaName: "UTF-8", hasBOM: false)
        }

        if let charsetName = detectCharsetViaUchardet(sample: sample),
           let mapped = mapIANACharset(charsetName, sample: sample) {
            let highByteCount = sample.lazy.filter { $0 >= 0x80 }.count
            if highByteCount < 4 && !Self.isMultiByteCharset(mapped.ianaName) {
                if sample.contains(where: { (0x80...0x9F).contains($0) }) {
                    return DetectedEncoding(encoding: .windowsCP1252, ianaName: "WINDOWS-1252", hasBOM: false)
                }
                return DetectedEncoding(encoding: .isoLatin1, ianaName: "ISO-8859-1", hasBOM: false)
            }
            return DetectedEncoding(encoding: mapped.encoding, ianaName: mapped.ianaName, hasBOM: false)
        }

        if sample.contains(where: { (0x80...0x9F).contains($0) }) {
            return DetectedEncoding(encoding: .windowsCP1252, ianaName: "WINDOWS-1252", hasBOM: false)
        }
        return DetectedEncoding(encoding: .isoLatin1, ianaName: "ISO-8859-1", hasBOM: false)
    }

    private static func isMultiByteCharset(_ upperIanaName: String) -> Bool {
        switch upperIanaName {
        case "UTF-8", "SHIFT_JIS", "EUC-JP", "ISO-2022-JP", "EUC-KR", "GB18030", "GBK", "BIG5", "UTF-16LE", "UTF-16BE":
            return true
        default:
            return false
        }
    }

    private static func detectBOM(in data: Data) -> DetectedEncoding? {
        let base = data.startIndex
        if data.count >= 3,
           data[base] == 0xEF,
           data[base + 1] == 0xBB,
           data[base + 2] == 0xBF {
            return DetectedEncoding(encoding: .utf8, ianaName: "UTF-8", hasBOM: true)
        }
        if data.count >= 2 {
            let bom = (data[base], data[base + 1])
            if bom == (0xFF, 0xFE) {
                if data.count >= 4, data[base + 2] == 0x00, data[base + 3] == 0x00 {
                    return DetectedEncoding(encoding: .utf32LittleEndian, ianaName: "UTF-32LE", hasBOM: true)
                }
                return DetectedEncoding(encoding: .utf16, ianaName: "UTF-16LE", hasBOM: true)
            }
            if bom == (0xFE, 0xFF) {
                return DetectedEncoding(encoding: .utf16, ianaName: "UTF-16BE", hasBOM: true)
            }
        }
        if data.count >= 4,
           data[base] == 0x00,
           data[base + 1] == 0x00,
           data[base + 2] == 0xFE,
           data[base + 3] == 0xFF {
            return DetectedEncoding(encoding: .utf32BigEndian, ianaName: "UTF-32BE", hasBOM: true)
        }
        return nil
    }

    private static func detectCharsetViaUchardet(sample: Data) -> String? {
        var buffer = [CChar](repeating: 0, count: 128)
        let status: Int32 = sample.withUnsafeBytes { rawPtr in
            guard let base = rawPtr.bindMemory(to: CChar.self).baseAddress else {
                return -1
            }
            return np_detect_encoding(base, sample.count, &buffer, buffer.count)
        }
        guard status > 0 else { return nil }
        let name = String(cString: buffer).trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
    }

    private static func mapIANACharset(
        _ rawName: String,
        sample: Data
    ) -> (encoding: String.Encoding, ianaName: String)? {
        let upper = rawName.uppercased()
        let hasCp1252Controls = sample.contains(where: { (0x80...0x9F).contains($0) })

        switch upper {
        case "UTF-8", "ASCII", "US-ASCII":
            return (.utf8, "UTF-8")
        case "SHIFT_JIS", "SHIFT-JIS", "SJIS", "CP932", "WINDOWS-31J":
            return (.shiftJIS, "SHIFT_JIS")
        case "EUC-JP":
            return (.japaneseEUC, "EUC-JP")
        case "ISO-2022-JP":
            return (.iso2022JP, "ISO-2022-JP")
        case "WINDOWS-1252", "CP1252":
            return hasCp1252Controls ? (.windowsCP1252, "WINDOWS-1252") : (.isoLatin1, "ISO-8859-1")
        case "ISO-8859-1", "LATIN1", "ISO_8859-1":
            return hasCp1252Controls ? (.windowsCP1252, "WINDOWS-1252") : (.isoLatin1, "ISO-8859-1")
        case "ISO-8859-2":
            return (.isoLatin2, "ISO-8859-2")
        case "WINDOWS-1250":
            return (.windowsCP1250, "WINDOWS-1250")
        case "WINDOWS-1251":
            return (.windowsCP1251, "WINDOWS-1251")
        case "WINDOWS-1253":
            return (.windowsCP1253, "WINDOWS-1253")
        case "WINDOWS-1254":
            return (.windowsCP1254, "WINDOWS-1254")
        case "MACINTOSH", "MACROMAN":
            return (.macOSRoman, "MACINTOSH")
        default:
            let cfEncoding = CFStringConvertIANACharSetNameToEncoding(upper as CFString)
            guard cfEncoding != kCFStringEncodingInvalidId else { return nil }
            let nsEncoding = CFStringConvertEncodingToNSStringEncoding(cfEncoding)
            return (String.Encoding(rawValue: nsEncoding), upper)
        }
    }
}
