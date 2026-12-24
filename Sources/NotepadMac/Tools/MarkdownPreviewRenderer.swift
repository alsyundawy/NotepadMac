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
import CMarkdown

public enum MarkdownPreviewRenderer {
    public static func renderHTML(markdown: String, theme: Theme) -> String {
        let renderedBody = renderGFMFragment(markdown)
        let bg = theme.backgroundHex
        let fg = theme.foregroundHex
        let border = theme.borderHex
        let codeBg = theme.lineNumberBgHex
        let accent = theme.keywordHex
        let quoteBorder = theme.commentHex

        return """
        <!DOCTYPE html>
        <html>
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src data:;">
        <style>
        :root { color-scheme: \(theme.isDark ? "dark" : "light"); }
        *, *::before, *::after { box-sizing: border-box; }
        html, body {
            margin: 0;
            padding: 18px 22px;
            max-width: 100%;
            overflow-x: hidden;
            background-color: \(bg);
            color: \(fg);
            font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Helvetica, Arial, sans-serif;
            font-size: 14px;
            line-height: 1.62;
            word-wrap: break-word;
            overflow-wrap: anywhere;
        }
        h1, h2, h3, h4, h5, h6 {
            margin-top: 1.25em;
            margin-bottom: 0.5em;
            font-weight: 600;
            line-height: 1.25;
        }
        h1, h2 {
            padding-bottom: 0.25em;
            border-bottom: 1px solid \(border);
        }
        a { color: \(accent); text-decoration: none; }
        a:hover { text-decoration: underline; }
        code, pre {
            font-family: Menlo, Monaco, "SF Mono", monospace;
            font-size: 12.5px;
            background-color: \(codeBg);
            border-radius: 4px;
        }
        code { padding: 0.15em 0.35em; }
        pre {
            padding: 12px 14px;
            max-width: 100%;
            overflow-x: auto;
            border: 1px solid \(border);
        }
        pre code { padding: 0; background: transparent; }
        blockquote {
            margin: 0.8em 0;
            padding: 0.2em 1em;
            border-left: 3px solid \(quoteBorder);
            opacity: 0.86;
        }
        table {
            border-collapse: collapse;
            margin: 1em 0;
            display: block;
            overflow-x: auto;
            width: max-content;
            max-width: 100%;
        }
        th, td {
            border: 1px solid \(border);
            padding: 6px 12px;
            text-align: left;
        }
        th { background-color: \(codeBg); }
        hr {
            border: 0;
            border-top: 1px solid \(border);
            margin: 1.25em 0;
        }
        img { max-width: 100%; height: auto; }
        ul, ol { padding-left: 1.6em; }
        @media (max-width: 600px) {
            html, body {
                padding: 12px 14px;
                font-size: 15px;
            }
            th, td { padding: 5px 8px; }
        }
        </style>
        </head>
        <body>
        \(renderedBody)
        </body>
        </html>
        """
    }

    private static func renderGFMFragment(_ markdown: String) -> String {
        guard !markdown.isEmpty else { return "" }
        return markdown.withCString { cStr in
            let byteCount = markdown.utf8.count
            guard let rawPtr = np_cmark_render_gfm_html(cStr, byteCount) else {
                return ""
            }
            defer { np_cmark_free(rawPtr) }
            return String(cString: rawPtr)
        }
    }
}
