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
import CTreeSitter

/// Category of an AST symbol extracted for the Document Symbol Outline.
public enum SymbolKind: String, Codable, Equatable, Hashable {
    case `class`
    case `struct`
    case `enum`
    case `protocol`
    case function
    case method
    case property
    case module
    case constant
    case key

    public var badgeText: String {
        switch self {
        case .class: return "C"
        case .struct: return "S"
        case .enum: return "E"
        case .protocol: return "P"
        case .function: return "ƒ"
        case .method: return "M"
        case .property: return "p"
        case .module: return "mod"
        case .constant: return "K"
        case .key: return "{}"
        }
    }
}

/// Hierarchical code or structure symbol with 1-based source coordinates.
public struct DocumentSymbol: Identifiable, Equatable, Hashable {
    public let id: String
    public let name: String
    public let kind: SymbolKind
    public let startLine: Int
    public let startColumn: Int
    public let endLine: Int
    public let children: [DocumentSymbol]

    public init(
        id: String,
        name: String,
        kind: SymbolKind,
        startLine: Int,
        startColumn: Int,
        endLine: Int,
        children: [DocumentSymbol] = []
    ) {
        self.id = id
        self.name = name
        self.kind = kind
        self.startLine = startLine
        self.startColumn = startColumn
        self.endLine = endLine
        self.children = children
    }
}

private enum OutlineGrammar {
    case swift
    case cFamily
    case python
    case javascript
    case lua
    case json
    case rust

    init?(languageID: String) {
        switch languageID {
        case "swift":
            self = .swift
        case "c", "cpp", "objc":
            // Uses the bundled MIT tree-sitter-c grammar for C-family structural outline extraction.
            self = .cFamily
        case "python":
            self = .python
        case "javascript", "typescript", "jsx":
            self = .javascript
        case "lua":
            self = .lua
        case "json":
            self = .json
        case "rust":
            self = .rust
        default:
            return nil
        }
    }
}

private final class OutlineExtractionContext {
    let grammar: OutlineGrammar
    let utf8: [UInt8]
    var counter: Int = 0

    init(grammar: OutlineGrammar, utf8: [UInt8]) {
        self.grammar = grammar
        self.utf8 = utf8
    }

    func makeSymbol(
        node: TSNode,
        name: String,
        kind: SymbolKind,
        children: [DocumentSymbol] = []
    ) -> DocumentSymbol {
        counter += 1
        let start = ts_node_start_point(node)
        let end = ts_node_end_point(node)
        let startLine = Int(start.row) + 1
        let startColumn = Int(start.column) + 1
        let endLine = max(startLine, Int(end.row) + 1)
        return DocumentSymbol(
            id: "\(counter):\(startLine):\(startColumn):\(name)",
            name: name,
            kind: kind,
            startLine: startLine,
            startColumn: startColumn,
            endLine: endLine,
            children: children
        )
    }

    func sliceText(_ node: TSNode) -> String {
        let start = Int(ts_node_start_byte(node))
        let end = Int(ts_node_end_byte(node))
        guard start >= 0, end > start, end <= utf8.count else { return "" }
        guard let decoded = String(bytes: utf8[start..<end], encoding: .utf8) else {
            return ""
        }
        return decoded.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// Thread-safe tree-sitter parser service producing hierarchical document outlines.
public final class SymbolOutlineService {
    public static let shared = SymbolOutlineService()

    private static let maxSourceBytes = 2_000_000
    private static let maxRecursionDepth = 32
    private let workQueue = DispatchQueue(
        label: "com.alsyundawy.notepadmac.treesitter.outline",
        qos: .userInitiated
    )

    public init() {}

    public func supportsLanguage(languageID: String) -> Bool {
        OutlineGrammar(languageID: languageID) != nil &&
            languageID.withCString { cts_supports_language($0) == 1 }
    }

    public func parseSymbolsAsync(
        source: String,
        languageID: String,
        generation: Int,
        completion: @escaping ([DocumentSymbol], Int) -> Void
    ) {
        workQueue.async {
            let symbols = self.extractSymbols(source: source, languageID: languageID)
            DispatchQueue.main.async {
                completion(symbols, generation)
            }
        }
    }

    public func extractSymbols(source: String, languageID: String) -> [DocumentSymbol] {
        guard let grammar = OutlineGrammar(languageID: languageID),
              !source.isEmpty else {
            return []
        }
        let utf8 = Array(source.utf8)
        guard utf8.count <= Self.maxSourceBytes else {
            return []
        }

        guard let tsLang = languageID.withCString({ cts_language_for_id($0) }),
              let parser = ts_parser_new() else {
            return []
        }
        defer { ts_parser_delete(parser) }

        guard ts_parser_set_language(parser, tsLang) else {
            return []
        }

        let tree: OpaquePointer? = utf8.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return nil }
            return base.withMemoryRebound(to: CChar.self, capacity: utf8.count) { cPtr in
                ts_parser_parse_string(parser, nil, cPtr, UInt32(utf8.count))
            }
        }
        guard let parsedTree = tree else {
            return []
        }
        defer { ts_tree_delete(parsedTree) }

        let root = ts_tree_root_node(parsedTree)
        guard !ts_node_is_null(root) else {
            return []
        }

        let context = OutlineExtractionContext(grammar: grammar, utf8: utf8)
        return collectChildren(of: root, context: context, inContainer: false, depth: 0)
    }

    // MARK: - AST Traversal

    private func collectChildren(
        of parent: TSNode,
        context: OutlineExtractionContext,
        inContainer: Bool,
        depth: Int
    ) -> [DocumentSymbol] {
        guard depth < Self.maxRecursionDepth else { return [] }
        let count = ts_node_named_child_count(parent)
        var results: [DocumentSymbol] = []
        for idx in 0..<count {
            let child = ts_node_named_child(parent, idx)
            results.append(contentsOf: extractNode(
                child,
                context: context,
                inContainer: inContainer,
                depth: depth + 1
            ))
        }
        return results
    }

    private func extractNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        inContainer: Bool,
        depth: Int
    ) -> [DocumentSymbol] {
        guard depth < Self.maxRecursionDepth, !ts_node_is_null(node) else {
            return []
        }
        switch context.grammar {
        case .swift:
            return extractSwiftNode(node, context: context, inContainer: inContainer, depth: depth)
        case .cFamily:
            return extractCNode(node, context: context, inContainer: inContainer, depth: depth)
        case .python:
            return extractPythonNode(node, context: context, inContainer: inContainer, depth: depth)
        case .javascript:
            return extractJSNode(node, context: context, inContainer: inContainer, depth: depth)
        case .lua:
            return extractLuaNode(node, context: context, depth: depth)
        case .json:
            return extractJSONNode(node, context: context, depth: depth)
        case .rust:
            return extractRustNode(node, context: context, inContainer: inContainer, depth: depth)
        }
    }

    // MARK: - Language Extractors

    private func extractSwiftNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        inContainer: Bool,
        depth: Int
    ) -> [DocumentSymbol] {
        let type = nodeType(node)
        switch type {
        case "class_declaration", "protocol_declaration":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            let kind = swiftContainerKind(for: node, nodeType: type, context: context)
            let bodyChildren = childByField(node, "body").map {
                collectChildren(of: $0, context: context, inContainer: true, depth: depth)
            } ?? []
            return [context.makeSymbol(node: node, name: name, kind: kind, children: bodyChildren)]
        case "function_declaration", "protocol_function_declaration":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: inContainer ? .method : .function)]
        case "init_declaration":
            return [context.makeSymbol(node: node, name: "init", kind: .method)]
        case "deinit_declaration":
            return [context.makeSymbol(node: node, name: "deinit", kind: .method)]
        case "typealias_declaration":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .struct)]
        case "property_declaration":
            guard inContainer, let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .property)]
        default:
            return []
        }
    }

    private func swiftContainerKind(
        for node: TSNode,
        nodeType: String,
        context: OutlineExtractionContext
    ) -> SymbolKind {
        if nodeType == "protocol_declaration" {
            return .protocol
        }
        guard let declKindNode = childByField(node, "declaration_kind") else {
            return .class
        }
        switch context.sliceText(declKindNode) {
        case "struct": return .struct
        case "enum": return .enum
        case "protocol": return .protocol
        default: return .class
        }
    }

    private func extractCNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        inContainer: Bool,
        depth: Int
    ) -> [DocumentSymbol] {
        switch nodeType(node) {
        case "function_definition":
            guard let declarator = childByField(node, "declarator"),
                  let name = unwrapCDeclaratorName(declarator, context: context) else {
                return []
            }
            return [context.makeSymbol(node: node, name: name, kind: .function)]
        case "struct_specifier", "union_specifier":
            guard childByField(node, "body") != nil,
                  let nameNode = childByField(node, "name") else {
                return []
            }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .struct)]
        case "enum_specifier":
            guard childByField(node, "body") != nil,
                  let nameNode = childByField(node, "name") else {
                return []
            }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .enum)]
        case "type_definition":
            guard let declNode = childByField(node, "declarator"),
                  let name = unwrapCDeclaratorName(declNode, context: context) else {
                return []
            }
            let nested = collectChildren(of: node, context: context, inContainer: inContainer, depth: depth)
            return nested + [context.makeSymbol(node: node, name: name, kind: .struct)]
        case "declaration", "preproc_ifdef", "preproc_if", "preproc_else", "preproc_elif", "linkage_specification":
            return collectChildren(of: node, context: context, inContainer: inContainer, depth: depth)
        default:
            return []
        }
    }

    private func unwrapCDeclaratorName(_ node: TSNode, context: OutlineExtractionContext) -> String? {
        var current = node
        for _ in 0..<12 {
            let type = nodeType(current)
            if type == "identifier" || type == "type_identifier" || type == "field_identifier" {
                let text = context.sliceText(current)
                return text.isEmpty ? nil : text
            }
            if let next = childByField(current, "declarator") {
                current = next
            } else if ts_node_named_child_count(current) > 0 {
                current = ts_node_named_child(current, 0)
            } else {
                return nil
            }
        }
        return nil
    }

    private func extractPythonNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        inContainer: Bool,
        depth: Int
    ) -> [DocumentSymbol] {
        switch nodeType(node) {
        case "class_definition":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            let children = childByField(node, "body").map {
                collectChildren(of: $0, context: context, inContainer: true, depth: depth)
            } ?? []
            return [context.makeSymbol(node: node, name: name, kind: .class, children: children)]
        case "function_definition":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            let children = childByField(node, "body").map {
                collectChildren(of: $0, context: context, inContainer: false, depth: depth)
            } ?? []
            return [context.makeSymbol(
                node: node,
                name: name,
                kind: inContainer ? .method : .function,
                children: children
            )]
        case "decorated_definition":
            guard let defNode = childByField(node, "definition") else { return [] }
            return extractPythonNode(defNode, context: context, inContainer: inContainer, depth: depth + 1)
        case "block":
            return collectChildren(of: node, context: context, inContainer: inContainer, depth: depth)
        default:
            return []
        }
    }

    private func extractJSNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        inContainer: Bool,
        depth: Int
    ) -> [DocumentSymbol] {
        switch nodeType(node) {
        case "class_declaration", "class":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            let children = childByField(node, "body").map {
                collectChildren(of: $0, context: context, inContainer: true, depth: depth)
            } ?? []
            return [context.makeSymbol(node: node, name: name, kind: .class, children: children)]
        case "method_definition":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .method)]
        case "function_declaration", "generator_function_declaration":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: inContainer ? .method : .function)]
        case "lexical_declaration", "variable_declaration":
            return extractJSVariableFunctions(node, context: context, depth: depth)
        case "export_statement":
            return collectChildren(of: node, context: context, inContainer: inContainer, depth: depth)
        default:
            return []
        }
    }

    private func extractJSVariableFunctions(
        _ decl: TSNode,
        context: OutlineExtractionContext,
        depth: Int
    ) -> [DocumentSymbol] {
        var results: [DocumentSymbol] = []
        let count = ts_node_named_child_count(decl)
        for idx in 0..<count {
            let item = ts_node_named_child(decl, idx)
            guard nodeType(item) == "variable_declarator",
                  let nameNode = childByField(item, "name"),
                  let valNode = childByField(item, "value") else {
                continue
            }
            let valType = nodeType(valNode)
            guard valType == "arrow_function" || valType == "function_expression" || valType == "generator_function" || valType == "class" else {
                continue
            }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { continue }
            let kind: SymbolKind = valType == "class" ? .class : .function
            let nested = childByField(valNode, "body").map {
                collectChildren(of: $0, context: context, inContainer: valType == "class", depth: depth + 1)
            } ?? []
            results.append(context.makeSymbol(node: item, name: name, kind: kind, children: nested))
        }
        return results
    }

    private func extractLuaNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        depth: Int
    ) -> [DocumentSymbol] {
        switch nodeType(node) {
        case "function_declaration":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            let kind: SymbolKind = nodeType(nameNode) == "method_index_expression" ? .method : .function
            return [context.makeSymbol(node: node, name: name, kind: kind)]
        case "assignment_statement":
            return extractLuaFunctionAssignment(node, context: context)
        case "block", "do_statement":
            return collectChildren(of: node, context: context, inContainer: false, depth: depth)
        default:
            return []
        }
    }

    private func extractLuaFunctionAssignment(
        _ node: TSNode,
        context: OutlineExtractionContext
    ) -> [DocumentSymbol] {
        let count = ts_node_named_child_count(node)
        var varList: TSNode?
        var exprList: TSNode?
        for idx in 0..<count {
            let child = ts_node_named_child(node, idx)
            let type = nodeType(child)
            if type == "variable_list" {
                varList = child
            } else if type == "expression_list" {
                exprList = child
            }
        }
        guard let vList = varList,
              let eList = exprList,
              ts_node_named_child_count(vList) > 0,
              ts_node_named_child_count(eList) > 0 else {
            return []
        }
        let firstExpr = ts_node_named_child(eList, 0)
        guard nodeType(firstExpr) == "function_definition" else { return [] }
        let name = context.sliceText(ts_node_named_child(vList, 0))
        guard !name.isEmpty else { return [] }
        return [context.makeSymbol(node: node, name: name, kind: .function)]
    }

    private func extractJSONNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        depth: Int
    ) -> [DocumentSymbol] {
        switch nodeType(node) {
        case "object", "array":
            return collectChildren(of: node, context: context, inContainer: true, depth: depth)
        case "pair":
            guard let keyNode = childByField(node, "key") else { return [] }
            let unquoted = unquoteJSON(context.sliceText(keyNode))
            guard !unquoted.isEmpty else { return [] }
            let children: [DocumentSymbol]
            if let valueNode = childByField(node, "value") {
                let valueType = nodeType(valueNode)
                if valueType == "object" || valueType == "array" {
                    children = collectChildren(of: valueNode, context: context, inContainer: true, depth: depth)
                } else {
                    children = []
                }
            } else {
                children = []
            }
            return [context.makeSymbol(node: node, name: unquoted, kind: .key, children: children)]
        default:
            return []
        }
    }

    private func extractRustNode(
        _ node: TSNode,
        context: OutlineExtractionContext,
        inContainer: Bool,
        depth: Int
    ) -> [DocumentSymbol] {
        switch nodeType(node) {
        case "struct_item", "union_item", "type_item":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .struct)]
        case "enum_item":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .enum)]
        case "trait_item":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            let bodyChildren = childByField(node, "body").map {
                collectChildren(of: $0, context: context, inContainer: true, depth: depth)
            } ?? []
            return [context.makeSymbol(node: node, name: name, kind: .protocol, children: bodyChildren)]
        case "impl_item":
            guard let typeNode = childByField(node, "type") else { return [] }
            let typeName = context.sliceText(typeNode)
            let label: String
            if let traitNode = childByField(node, "trait") {
                label = "\(context.sliceText(traitNode)) for \(typeName)"
            } else {
                label = "impl \(typeName)"
            }
            let children = childByField(node, "body").map {
                collectChildren(of: $0, context: context, inContainer: true, depth: depth)
            } ?? []
            return [context.makeSymbol(node: node, name: label, kind: .class, children: children)]
        case "mod_item":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            let children = childByField(node, "body").map {
                collectChildren(of: $0, context: context, inContainer: false, depth: depth)
            } ?? []
            return [context.makeSymbol(node: node, name: name, kind: .module, children: children)]
        case "function_item", "function_signature_item":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: inContainer ? .method : .function)]
        case "macro_definition":
            guard let nameNode = childByField(node, "name") else { return [] }
            let name = context.sliceText(nameNode)
            guard !name.isEmpty else { return [] }
            return [context.makeSymbol(node: node, name: name, kind: .function)]
        default:
            return []
        }
    }

    // MARK: - Low-Level Helpers

    private func childByField(_ node: TSNode, _ field: String) -> TSNode? {
        let child = field.withCString { ptr in
            ts_node_child_by_field_name(node, ptr, UInt32(field.utf8.count))
        }
        return ts_node_is_null(child) ? nil : child
    }

    private func nodeType(_ node: TSNode) -> String {
        guard let cStr = ts_node_type(node) else { return "" }
        return String(cString: cStr)
    }

    private func unquoteJSON(_ text: String) -> String {
        guard text.count >= 2, text.hasPrefix("\""), text.hasSuffix("\"") else {
            return text
        }
        return String(text.dropFirst().dropLast())
    }
}
