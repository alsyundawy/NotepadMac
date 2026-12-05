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
import WebKit

public struct MarkdownPreviewPane: View {
    public let markdown: String
    public let theme: Theme
    public let onClose: () -> Void
    @ObservedObject private var localization = LocalizationManager.shared

    public init(markdown: String, theme: Theme, onClose: @escaping () -> Void) {
        self.markdown = markdown
        self.theme = theme
        self.onClose = onClose
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                CompatSymbol("doc.richtext.fill", size: 12, weight: .semibold)
                    .foregroundColor(Color.accentColor)
                Text(localization.localized("markdown_preview"))
                    .font(.system(size: 11.5, weight: .semibold))
                Spacer()
                ModalCloseButton {
                    onClose()
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(theme.tabBarBgSwiftUIColor)

            Divider()

            MarkdownWebViewRepresentable(markdown: markdown, theme: theme)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(theme.backgroundSwiftUIColor)
    }
}

private struct MarkdownWebViewRepresentable: NSViewRepresentable {
    let markdown: String
    let theme: Theme

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        if #available(macOS 11.0, *) {
            config.defaultWebpagePreferences.allowsContentJavaScript = false
        } else {
            config.preferences.javaScriptEnabled = false
        }

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.setValue(false, forKey: "drawsBackground")
        context.coordinator.scheduleRender(
            markdown: markdown,
            theme: theme,
            in: webView,
            immediate: true
        )
        return webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
        context.coordinator.scheduleRender(
            markdown: markdown,
            theme: theme,
            in: nsView,
            immediate: false
        )
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        private var lastMarkdown: String?
        private var lastThemeID: String?
        private var pendingWorkItem: DispatchWorkItem?

        deinit {
            pendingWorkItem?.cancel()
        }

        func scheduleRender(
            markdown: String,
            theme: Theme,
            in webView: WKWebView,
            immediate: Bool
        ) {
            pendingWorkItem?.cancel()
            pendingWorkItem = nil

            if lastMarkdown == markdown && lastThemeID == theme.id {
                return
            }

            let renderAction = { [weak self, weak webView] in
                guard let self, let webView else { return }
                self.pendingWorkItem = nil
                self.lastMarkdown = markdown
                self.lastThemeID = theme.id
                let html = MarkdownPreviewRenderer.renderHTML(markdown: markdown, theme: theme)
                webView.loadHTMLString(html, baseURL: nil)
            }

            if immediate {
                renderAction()
            } else {
                let item = DispatchWorkItem(block: renderAction)
                pendingWorkItem = item
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: item)
            }
        }

        func webView(
            _ webView: WKWebView,
            decidePolicyFor navigationAction: WKNavigationAction,
            decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
        ) {
            if navigationAction.navigationType == .linkActivated,
               let url = navigationAction.request.url,
               let scheme = url.scheme?.lowercased(),
               scheme == "https" || scheme == "http" {
                NSWorkspace.shared.open(url)
                decisionHandler(.cancel)
                return
            }
            if navigationAction.request.url?.scheme?.lowercased() == "about" {
                decisionHandler(.allow)
                return
            }
            decisionHandler(.cancel)
        }
    }
}
