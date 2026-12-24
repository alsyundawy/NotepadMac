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

extension LexerRegistry {
    static func buildLanguageList() -> [LanguageDefinition] {
        let core: [LanguageDefinition] = [
            langPlainText, langLua, langPython, langSwift, langCpp,
            langObjc, langRust, langGo, langZig,
            langJavaScript, langTypeScript, langHtml, langCss, langPhp, langRuby,
            langPerl, langBash, langPowerShell, langBatch,
            langJava, langCsharp, langSql, langXml, langJson,
            langYaml, langToml, langMarkdown, langDiff, langMakefile,
            langCmake, langProps
        ]
        return core + extendedLanguages + modernLanguages + specializedLanguages
    }

    static let langPlainText = LanguageDefinition(
        id: "plain_text",
        displayName: "Plain Text",
        lexerID: "null",
        fileExtensions: ["txt", "text", "log", "ans", "asc"],
        keywords: "",
        isFoldable: false
    )

    static let langLua = LanguageDefinition(
        id: "lua",
        displayName: "Lua (Lua 5.5.1)",
        lexerID: "lua",
        fileExtensions: ["lua", "luau"],
        keywords: (
            "and break do else elseif end false for function global goto " +
            "if in local nil not or repeat return then true until while"
        ),
        keywordSets: [
            1: (
                "_G _VERSION assert collectgarbage dofile error getmetatable " +
                "ipairs load loadfile next pairs pcall print rawequal rawget " +
                "rawlen rawset require select setmetatable tonumber tostring " +
                "type utf8 warn xpcall editor"
            ),
            2: "string table math coroutine io os debug package"
        ],
        isFoldable: true
    )

    static let langPython = LanguageDefinition(
        id: "python",
        displayName: "Python",
        lexerID: "python",
        fileExtensions: ["py", "pyw", "pyi", "pyd", "pyx"],
        keywords: (
            "and as assert async await break case class continue def del " +
            "elif else except False finally for from global if import in " +
            "is lambda match None nonlocal not or pass raise return True " +
            "try type while with yield"
        ),
        keywordSets: [
            1: (
                "abs aiter all anext any ascii bin bool breakpoint bytearray " +
                "bytes callable chr classmethod compile complex delattr dict " +
                "dir divmod enumerate eval exec filter float format frozenset " +
                "getattr globals hasattr hash help hex id input int isinstance " +
                "issubclass iter len list locals map max memoryview min next " +
                "object oct open ord pow print property range repr reversed " +
                "round set setattr slice sorted staticmethod str sum super " +
                "tuple type vars zip __import__ self cls Exception ValueError " +
                "TypeError KeyError IndexError RuntimeError Protocol TypedDict"
            )
        ],
        lexerProperties: [
            "lexer.python.strings.f": "1",
            "lexer.python.strings.f.pep.701": "1",
            "lexer.python.strings.t": "1",
            "lexer.python.strings.u": "1",
            "lexer.python.strings.b": "1",
            "lexer.python.decorator.attributes": "1",
            "lexer.python.keywords2.no.sub.identifiers": "1",
            "lexer.python.literals.binary": "1",
            "lexer.python.unicode.identifiers": "1",
            "fold.quotes.python": "1"
        ],
        isFoldable: true
    )

    static let langSwift = LanguageDefinition(
        id: "swift",
        displayName: "Swift",
        lexerID: "cpp",
        fileExtensions: ["swift"],
        keywords: (
            "actor any as associatedtype async await borrowing break case " +
            "catch class consuming continue default defer deinit distributed " +
            "do dynamicType else enum extension fallthrough false fileprivate " +
            "final for func get guard if import in indirect infix init " +
            "inout internal is isolated lazy let macro mutating nil " +
            "nonisolated nonmutating open operator optional override package " +
            "precedencegroup private protocol public repeat required rethrows " +
            "return self Self sending set some static struct subscript super " +
            "switch throw throws true try typealias unowned var weak where " +
            "while willSet didSet"
        ),
        keywordSets: [
            1: (
                "Any AnyObject Bool Character Data Date Double Error Float Int " +
                "Int8 Int16 Int32 Int64 Never Optional Result Sendable Set " +
                "String Substring Task AsyncStream MainActor UInt UInt8 UInt16 " +
                "UInt32 UInt64 URL Void Array Dictionary View Text VStack HStack " +
                "ZStack State ObservedObject StateObject Published Binding " +
                "NSObject NSView NSColor NSApplication print debugPrint"
            )
        ],
        lexerProperties: [
            "lexer.cpp.digit.separator": "_",
            "lexer.cpp.triplequoted.strings": "1",
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langCpp = LanguageDefinition(
        id: "cpp",
        displayName: "C / C++",
        lexerID: "cpp",
        fileExtensions: [
            "c", "cpp", "cc", "cxx", "h", "hpp", "hxx", "hh", "c++", "h++", "ipp"
        ],
        keywords: (
            "alignas alignof and and_eq asm auto bitand bitor bool break " +
            "case catch char char8_t char16_t char32_t class co_await " +
            "co_return co_yield compl concept const consteval constexpr " +
            "constinit const_cast continue decltype default delete do double " +
            "dynamic_cast else enum explicit export extern false final float " +
            "for friend goto if import inline int long module mutable " +
            "namespace new noexcept not not_eq nullptr operator or or_eq " +
            "override private protected public register reinterpret_cast " +
            "requires return short signed sizeof static static_assert " +
            "static_cast struct switch template this thread_local throw true " +
            "try typedef typeid typename typeof typeof_unqual union unsigned " +
            "using virtual void volatile wchar_t while xor xor_eq"
        ),
        keywordSets: [
            1: (
                "int8_t int16_t int32_t int64_t uint8_t uint16_t uint32_t " +
                "uint64_t intptr_t uintptr_t ptrdiff_t size_t ssize_t std " +
                "string string_view vector array map unordered_map set span " +
                "optional variant expected unique_ptr shared_ptr weak_ptr"
            )
        ],
        lexerProperties: [
            "lexer.cpp.escape.sequence": "1",
            "lexer.cpp.digit.separator": "'",
            "lexer.cpp.track.preprocessor": "0"
        ],
        isFoldable: true
    )

    static let langObjc = LanguageDefinition(
        id: "objc",
        displayName: "Objective-C / C++",
        lexerID: "cpp",
        fileExtensions: ["m", "mm"],
        keywords: (
            "@interface @implementation @end @protocol @optional @required " +
            "@property @synthesize @dynamic @class @selector @encode " +
            "@synchronized @try @catch @finally @throw @autoreleasepool " +
            "@available YES NO nil Nil NULL id instancetype BOOL self super " +
            "auto break case char const continue default do double else enum " +
            "extern float for goto if inline int long return short signed " +
            "sizeof static struct switch typedef union unsigned void volatile while"
        ),
        keywordSets: [
            1: (
                "NSObject NSString NSMutableString NSArray NSMutableArray " +
                "NSDictionary NSMutableDictionary NSData NSNumber NSURL " +
                "NSView NSWindow NSEvent NSMenu NSColor NSFont NSRect NSPoint " +
                "CGFloat CGPoint CGSize CGRect strong weak assign copy nonatomic " +
                "atomic readonly readwrite nullable nonnull"
            )
        ],
        lexerProperties: [
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langRust = LanguageDefinition(
        id: "rust",
        displayName: "Rust",
        lexerID: "rust",
        fileExtensions: ["rs"],
        keywords: (
            "as async await break const continue crate dyn else enum extern " +
            "false fn for gen if impl in let loop match mod move mut pub " +
            "ref return Self self static struct super trait true try type " +
            "unsafe use where while"
        ),
        keywordSets: [
            1: (
                "bool char f16 f32 f64 f128 i8 i16 i32 i64 i128 isize str " +
                "u8 u16 u32 u64 u128 usize Option Some None Result Ok Err " +
                "Vec String Box Rc Arc Cell RefCell Cow Path PathBuf"
            ),
            2: (
                "abstract become box do final macro override priv typeof " +
                "unsized virtual yield"
            )
        ],
        lexerProperties: [
            "fold": "1",
            "fold.at.else": "1",
            "fold.rust.syntax.based": "1",
            "fold.rust.comment.multiline": "1"
        ],
        isFoldable: true
    )

    static let langGo = LanguageDefinition(
        id: "go",
        displayName: "Go",
        lexerID: "cpp",
        fileExtensions: ["go"],
        keywords: (
            "break case chan const continue default defer else fallthrough " +
            "for func go goto if import interface map package range return " +
            "select struct switch type var"
        ),
        keywordSets: [
            1: (
                "any bool byte comparable complex64 complex128 error float32 " +
                "float64 int int8 int16 int32 int64 rune string uint uint8 " +
                "uint16 uint32 uint64 uintptr iota nil true false append cap " +
                "clear close complex copy delete imag len make max min new " +
                "panic print println real recover"
            )
        ],
        lexerProperties: [
            "lexer.cpp.digit.separator": "_",
            "lexer.cpp.backquoted.strings": "1",
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langZig = LanguageDefinition(
        id: "zig",
        displayName: "Zig",
        lexerID: "zig",
        fileExtensions: ["zig", "zon"],
        keywords: (
            "addrspace align allowzero and anyerror anyframe anytype asm " +
            "async await break catch comptime const continue defer do else " +
            "enum errdefer error export extern fn for if inline linksection " +
            "noalias noinline nosuspend opaque or orelse packed pub resume " +
            "return struct suspend switch test threadlocal try union " +
            "unreachable usingnamespace var volatile while true false null " +
            "undefined"
        ),
        keywordSets: [
            1: (
                "bool isize usize void noreturn type anyopaque f16 f32 f64 " +
                "f80 f128 i8 i16 i32 i64 i128 u8 u16 u32 u64 u128 c_short " +
                "c_ushort c_int c_uint c_long c_ulong c_longlong c_ulonglong " +
                "c_longdouble c_char comptime_int comptime_float"
            ),
            3: (
                "std Allocator ArrayList StringHashMap Writer Reader Error"
            )
        ],
        isFoldable: true
    )
}
