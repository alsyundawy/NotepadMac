// swift-tools-version: 5.9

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

import PackageDescription

let package = Package(
    name: "NotepadMac",
    platforms: [
        .macOS(.v10_15)
    ],
    products: [
        .executable(
            name: "NotepadMac",
            targets: ["NotepadMac"]
        ),
        .library(
            name: "ScintillaCocoa",
            targets: ["ScintillaCocoa"]
        ),
        .library(
            name: "CLua",
            targets: ["CLua"]
        ),
        .library(
            name: "CLuaExtensions",
            targets: ["CLuaExtensions"]
        ),
        .library(
            name: "CUchardet",
            targets: ["CUchardet"]
        ),
        .library(
            name: "CPCRE2",
            targets: ["CPCRE2"]
        ),
        .library(
            name: "CMarkdown",
            targets: ["CMarkdown"]
        ),
        .library(
            name: "CTreeSitter",
            targets: ["CTreeSitter"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/tonyarnold/Differ.git", exact: "1.4.6")
    ],
    targets: [
        .target(
            name: "CLua",
            path: "Sources/CLua",
            publicHeadersPath: "include",
            cSettings: [
                .define("LUA_USE_MACOSX"),
                .headerSearchPath("include")
            ]
        ),
        .target(
            name: "ScintillaCocoa",
            path: "Sources/ScintillaCocoa",
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("include"),
                .headerSearchPath("src"),
                .headerSearchPath("cocoa"),
                .headerSearchPath("lexilla/include"),
                .headerSearchPath("lexilla/lexlib"),
                .headerSearchPath("lexilla/src"),
                .define("SCI_NAMESPACE"),
                .define("SCINTILLA_QT", to: "0")
            ],
            cxxSettings: [
                .headerSearchPath("include"),
                .headerSearchPath("src"),
                .headerSearchPath("cocoa"),
                .headerSearchPath("lexilla/include"),
                .headerSearchPath("lexilla/lexlib"),
                .headerSearchPath("lexilla/src"),
                .define("SCI_NAMESPACE"),
                .define("SCINTILLA_QT", to: "0"),
                .unsafeFlags(["-fobjc-arc"])
            ]
        ),
        .target(
            name: "CUchardet",
            path: "Sources/CUchardet",
            exclude: [
                "COPYING",
                "src/Big5Freq.tab",
                "src/EUCKRFreq.tab",
                "src/EUCTWFreq.tab",
                "src/GB2312Freq.tab",
                "src/JISFreq.tab"
            ],
            sources: [
                "src"
            ],
            publicHeadersPath: "include",
            cxxSettings: [
                .headerSearchPath("src"),
                .define("BUILDING_UCHARDET")
            ]
        ),
        .target(
            name: "CPCRE2",
            path: "Sources/CPCRE2",
            exclude: [
                "LICENCE.md",
                "src/pcre2_ucptables.c"
            ],
            sources: [
                "src"
            ],
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("src"),
                .define("HAVE_CONFIG_H"),
                .define("SUPPORT_UNICODE"),
                .define("PCRE2_CODE_UNIT_WIDTH", to: "8"),
                .define("PCRE2_STATIC")
            ]
        ),
        .target(
            name: "CMarkdown",
            path: "Sources/CMarkdown",
            exclude: [
                "COPYING",
                "src/case_fold_switch.inc",
                "src/entities.inc"
            ],
            sources: [
                "src"
            ],
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("src"),
                .headerSearchPath("src/extensions"),
                .define("CMARK_GFM_STATIC_DEFINE"),
                .define("CMARK_GFM_EXTENSIONS_STATIC_DEFINE")
            ]
        ),
        .target(
            name: "CLuaExtensions",
            dependencies: ["CLua"],
            path: "Sources/CLuaExtensions",
            exclude: [
                "LICENSE_lpeg.html",
                "LICENSE_luautf8"
            ],
            sources: [
                "src"
            ],
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("src"),
                .headerSearchPath("include")
            ]
        ),
        .target(
            name: "CTreeSitter",
            path: "Sources/CTreeSitter",
            exclude: [
                "licenses",
                "src/runtime/alloc.c",
                "src/runtime/get_changed_ranges.c",
                "src/runtime/language.c",
                "src/runtime/lexer.c",
                "src/runtime/node.c",
                "src/runtime/parser.c",
                "src/runtime/point.c",
                "src/runtime/query.c",
                "src/runtime/stack.c",
                "src/runtime/subtree.c",
                "src/runtime/tree_cursor.c",
                "src/runtime/tree.c",
                "src/runtime/wasm_store.c"
            ],
            sources: [
                "src"
            ],
            publicHeadersPath: "include",
            cSettings: [
                .headerSearchPath("include"),
                .headerSearchPath("src/runtime")
            ]
        ),
        .executableTarget(
            name: "NotepadMac",
            dependencies: [
                "ScintillaCocoa",
                "CLua",
                "CLuaExtensions",
                "CUchardet",
                "CPCRE2",
                "CMarkdown",
                "CTreeSitter",
                .product(name: "Differ", package: "Differ")
            ],
            path: "Sources/NotepadMac"
        ),
        .testTarget(
            name: "NotepadMacTests",
            dependencies: [
                "NotepadMac",
                "ScintillaCocoa",
                "CLua",
                "CLuaExtensions",
                "CUchardet",
                "CPCRE2",
                "CMarkdown",
                "CTreeSitter",
                .product(name: "Differ", package: "Differ")
            ],
            path: "Tests/NotepadMacTests"
        )
    ],
    cxxLanguageStandard: .cxx20
)
