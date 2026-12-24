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
    static let langJavaScript = LanguageDefinition(
        id: "javascript",
        displayName: "JavaScript",
        lexerID: "cpp",
        fileExtensions: ["js", "jsx", "mjs", "cjs"],
        keywords: (
            "async await break case catch class const continue debugger " +
            "default delete do else export extends false finally for from " +
            "function if import in instanceof let new null of return static " +
            "super switch this throw true try typeof undefined var void while " +
            "with yield"
        ),
        keywordSets: [
            1: (
                "Array Object String Number Boolean BigInt Symbol Math JSON " +
                "Date RegExp Promise Map Set WeakMap WeakSet Error TypeError " +
                "console window document globalThis process fetch Response Request"
            )
        ],
        lexerProperties: [
            "lexer.cpp.backquoted.strings": "1",
            "lexer.cpp.digit.separator": "_",
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langTypeScript = LanguageDefinition(
        id: "typescript",
        displayName: "TypeScript",
        lexerID: "cpp",
        fileExtensions: ["ts", "tsx", "mts", "cts"],
        keywords: (
            "abstract as async await break case catch class const continue " +
            "debugger declare default delete do else enum export extends " +
            "false finally for from function get if implements import in " +
            "infer instanceof interface is keyof let module namespace new " +
            "null of override package private protected public readonly " +
            "return satisfies set static super switch this throw true try " +
            "type typeof undefined unique var void while with yield"
        ),
        keywordSets: [
            1: (
                "any bigint boolean never number object string symbol unknown " +
                "void Array Record Partial Required Readonly Pick Omit Exclude " +
                "Extract NonNullable ReturnType Parameters Awaited Promise Map Set"
            )
        ],
        lexerProperties: [
            "lexer.cpp.backquoted.strings": "1",
            "lexer.cpp.digit.separator": "_",
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langHtml = LanguageDefinition(
        id: "html",
        displayName: "HTML",
        lexerID: "hypertext",
        fileExtensions: ["html", "htm", "xhtml", "shtml"],
        keywords: (
            "!doctype a abbr address area article aside audio b base bdi bdo " +
            "blockquote body br button canvas caption cite code col colgroup " +
            "data datalist dd del details dfn dialog div dl dt em embed " +
            "fieldset figcaption figure footer form h1 h2 h3 h4 h5 h6 head " +
            "header hr html i iframe img input ins kbd label legend li link " +
            "main map mark meta meter nav noscript object ol optgroup option " +
            "output p param picture pre progress q rb rp rt rtc ruby s samp " +
            "script section select small source span strong style sub summary " +
            "sup table tbody td template textarea tfoot th thead time title " +
            "tr track u ul var video wbr class id style href src rel type"
        ),
        keywordSets: [
            1: "function const let var return if else for while import export async await"
        ],
        lexerProperties: [
            "fold.html": "1",
            "fold.html.preprocessor": "1",
            "lexer.html.django": "1"
        ],
        isFoldable: true
    )

    static let langCss = LanguageDefinition(
        id: "css",
        displayName: "CSS / SCSS / Less",
        lexerID: "css",
        fileExtensions: ["css", "scss", "sass", "less"],
        keywords: (
            "align-content align-items align-self all animation aspect-ratio " +
            "backdrop-filter background background-color border border-radius " +
            "bottom box-shadow box-sizing color column-gap container content " +
            "cursor display flex flex-direction flex-wrap float font-family " +
            "font-size font-weight gap grid grid-template-columns grid-template-rows " +
            "height inset justify-content left line-height margin max-width " +
            "min-height opacity order outline overflow padding place-items " +
            "pointer-events position right rotate scale top transform " +
            "transition translate user-select visibility width z-index"
        ),
        keywordSets: [
            1: "hover active focus focus-visible visited checked disabled first-child last-child nth-child not where is has",
            4: "before after first-line first-letter selection placeholder marker"
        ],
        isFoldable: true
    )

    static let langPhp = LanguageDefinition(
        id: "php",
        displayName: "PHP",
        lexerID: "hypertext",
        fileExtensions: [
            "php", "phtml", "php3", "php4", "php5", "php7", "php8"
        ],
        keywords: (
            "html head body div span p a form input button script style " +
            "abstract and array as break callable case catch class clone " +
            "const continue declare default do echo else elseif empty " +
            "enddeclare endfor endforeach endif endswitch endwhile enum eval " +
            "exit extends final finally fn for foreach function global goto " +
            "if implements include include_once instanceof insteadof " +
            "interface isset list match namespace new or print private " +
            "protected public readonly require require_once return static " +
            "switch throw trait try unset use var while xor yield null true false"
        ),
        keywordSets: [
            4: (
                "__construct __destruct abstract and array as break callable " +
                "case catch class clone const continue declare default do echo " +
                "else elseif empty enddeclare endfor endforeach endif endswitch " +
                "endwhile enum eval exit extends final finally fn for foreach " +
                "function global goto if implements include include_once " +
                "instanceof insteadof interface isset list match namespace new " +
                "or print private protected public readonly require require_once " +
                "return static switch throw trait try unset use var while xor " +
                "yield null true false mixed never void int float string bool"
            )
        ],
        lexerProperties: [
            "lexer.html.allow.php": "1",
            "fold.html": "1"
        ],
        isFoldable: true
    )

    static let langRuby = LanguageDefinition(
        id: "ruby",
        displayName: "Ruby",
        lexerID: "ruby",
        fileExtensions: ["rb", "rake", "gemspec", "ru"],
        keywords: (
            "BEGIN END __ENCODING__ __END__ __FILE__ __LINE__ alias and " +
            "begin break case class def defined? do else elsif end ensure " +
            "false for if in module next nil not or redo rescue retry return " +
            "self super then true undef unless until when while yield " +
            "require require_relative attr_reader attr_writer attr_accessor " +
            "private protected public include extend"
        ),
        isFoldable: true
    )

    static let langPerl = LanguageDefinition(
        id: "perl",
        displayName: "Perl",
        lexerID: "perl",
        fileExtensions: ["pl", "pm", "t"],
        keywords: (
            "continue do else elsif for foreach goto if last local my next " +
            "no our package redo require return state sub unless until use " +
            "while __DATA__ __END__ __FILE__ __LINE__ __PACKAGE__ cmp eq ge " +
            "gt le lt ne not or and xor print say chomp defined undef"
        ),
        lexerProperties: [
            "fold": "1",
            "fold.perl.pod": "1",
            "fold.perl.package": "1",
            "fold.perl.at.else": "1"
        ],
        isFoldable: true
    )

    static let langBash = LanguageDefinition(
        id: "bash",
        displayName: "Shell / Bash / Zsh",
        lexerID: "bash",
        fileExtensions: [
            "sh", "bash", "zsh", "fish", "ksh", "command", "profile",
            "bashrc", "zshrc"
        ],
        keywords: (
            "if then else elif fi case esac for select while until do done " +
            "in function time coproc declare typeset local readonly export " +
            "unset return exit trap shift test eval exec source autoload " +
            "alias unalias true false echo printf read mapfile set shopt"
        ),
        lexerProperties: [
            "lexer.bash.styling.inside.string": "1",
            "lexer.bash.styling.inside.parameter": "1",
            "lexer.bash.styling.inside.heredoc": "1",
            "lexer.bash.command.substitution": "1",
            "lexer.bash.nested.backticks": "1",
            "lexer.bash.special.parameter": "1"
        ],
        isFoldable: true
    )

    static let langPowerShell = LanguageDefinition(
        id: "powershell",
        displayName: "PowerShell",
        lexerID: "powershell",
        fileExtensions: ["ps1", "psm1", "psd1"],
        keywords: (
            "begin break catch class continue data do dynamicparam else " +
            "elseif end enum exit filter finally for foreach from function " +
            "hidden if in inlinescript param process return switch throw " +
            "trap try until using virtual while workflow"
        ),
        keywordSets: [
            1: (
                "Write-Host Write-Output Write-Error Get-ChildItem Set-Location " +
                "Get-Content Set-Content Copy-Item Move-Item Remove-Item " +
                "Test-Path Invoke-WebRequest Invoke-RestMethod Select-Object " +
                "Where-Object ForEach-Object Sort-Object Group-Object"
            )
        ],
        isFoldable: true
    )

    static let langBatch = LanguageDefinition(
        id: "batch",
        displayName: "Batch / Windows CMD",
        lexerID: "batch",
        fileExtensions: ["bat", "cmd"],
        keywords: (
            "echo rem set if else goto call exit pause for in do choice " +
            "cls cd md rd del copy move type"
        ),
        isFoldable: false
    )

    static let langJava = LanguageDefinition(
        id: "java",
        displayName: "Java",
        lexerID: "cpp",
        fileExtensions: ["java", "jav"],
        keywords: (
            "abstract assert boolean break byte case catch char class const " +
            "continue default do double else enum extends final finally " +
            "float for goto if implements import instanceof int interface " +
            "long native new package private protected public return short " +
            "static strictfp super switch synchronized this throw throws " +
            "transient try void volatile while true false null non-sealed " +
            "permits record sealed var when yield"
        ),
        keywordSets: [
            1: "String Integer Long Double Float Boolean List Map Set Optional Stream Objects"
        ],
        lexerProperties: [
            "lexer.cpp.digit.separator": "_",
            "lexer.cpp.triplequoted.strings": "1",
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langCsharp = LanguageDefinition(
        id: "csharp",
        displayName: "C#",
        lexerID: "cpp",
        fileExtensions: ["cs", "csx"],
        keywords: (
            "abstract as base bool break byte case catch char checked class " +
            "const continue decimal default delegate do double else enum event " +
            "explicit extern false finally fixed float for foreach goto if " +
            "implicit in int interface internal is lock long namespace new " +
            "null object operator out override params private protected " +
            "public readonly ref return sbyte sealed short sizeof " +
            "stackalloc static string struct switch this throw true try " +
            "typeof uint ulong unchecked unsafe ushort using virtual void " +
            "volatile while async await file init record required scoped var " +
            "when with"
        ),
        keywordSets: [
            1: "List Dictionary HashSet Task ValueTask IEnumerable Console String Guid DateTime Span ReadOnlySpan"
        ],
        lexerProperties: [
            "lexer.cpp.digit.separator": "_",
            "lexer.cpp.triplequoted.strings": "1",
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langSql = LanguageDefinition(
        id: "sql",
        displayName: "SQL",
        lexerID: "sql",
        fileExtensions: ["sql", "ddl", "dml", "pgsql"],
        keywords: (
            "select from where insert into update delete join left right " +
            "inner outer cross full group by order having limit offset " +
            "fetch next only create alter drop truncate table view index " +
            "trigger procedure function add constraint primary key foreign " +
            "references default check unique begin commit rollback union " +
            "intersect except all as and or not in is null between like " +
            "ilike case when then else end distinct exists returning with " +
            "recursive over partition window"
        ),
        keywordSets: [
            1: (
                "int integer bigint smallint serial bigserial text varchar " +
                "char boolean date timestamp timestamptz json jsonb uuid " +
                "numeric decimal float double precision count sum avg min max " +
                "coalesce nullif now"
            )
        ],
        lexerProperties: [
            "fold.sql.at.else": "1",
            "lexer.sql.backticks.identifier": "1",
            "lexer.sql.numbersign.comment": "1",
            "lexer.sql.allow.dotted.word": "1"
        ],
        isFoldable: true
    )

    static let langXml = LanguageDefinition(
        id: "xml",
        displayName: "XML",
        lexerID: "xml",
        fileExtensions: [
            "xml", "plist", "svg", "xsd", "xsl", "xslt", "pom", "rss",
            "atom", "csproj", "fsproj", "pbxproj"
        ],
        keywords: "",
        lexerProperties: [
            "fold.html": "1"
        ],
        isFoldable: true
    )

    static let langJson = LanguageDefinition(
        id: "json",
        displayName: "JSON / JSON5 / JSONC",
        lexerID: "json",
        fileExtensions: ["json", "json5", "jsonc", "jsonl", "ndjson", "geojson"],
        keywords: "true false null Infinity NaN",
        lexerProperties: [
            "lexer.json.allow.comments": "1",
            "lexer.json.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langYaml = LanguageDefinition(
        id: "yaml",
        displayName: "YAML",
        lexerID: "yaml",
        fileExtensions: ["yml", "yaml"],
        keywords: "true false yes no null on off",
        lexerProperties: [
            "fold.comment.yaml": "1"
        ],
        isFoldable: true
    )

    static let langToml = LanguageDefinition(
        id: "toml",
        displayName: "TOML",
        lexerID: "toml",
        fileExtensions: ["toml", "tml"],
        keywords: "true false inf nan",
        isFoldable: true
    )

    static let langMarkdown = LanguageDefinition(
        id: "markdown",
        displayName: "Markdown",
        lexerID: "markdown",
        fileExtensions: ["md", "markdown", "mdown", "mkd", "mdx"],
        keywords: "",
        lexerProperties: [
            "lexer.markdown.header.eolfill": "1"
        ],
        isFoldable: true
    )

    static let langDiff = LanguageDefinition(
        id: "diff",
        displayName: "Diff / Patch",
        lexerID: "diff",
        fileExtensions: ["diff", "patch"],
        keywords: "",
        isFoldable: true
    )

    static let langMakefile = LanguageDefinition(
        id: "makefile",
        displayName: "Makefile",
        lexerID: "makefile",
        fileExtensions: ["mk", "make", "makefile", "GNUmakefile"],
        keywords: (
            "include -include sinclude define endef ifeq ifneq ifdef ifndef " +
            "else endif override export unexport vpath"
        ),
        isFoldable: true
    )

    static let langCmake = LanguageDefinition(
        id: "cmake",
        displayName: "CMake",
        lexerID: "cmake",
        fileExtensions: ["cmake", "CMakeLists.txt"],
        keywords: (
            "cmake_minimum_required project add_executable add_library " +
            "add_subdirectory target_link_libraries target_include_directories " +
            "target_compile_definitions target_compile_options set unset list " +
            "option find_package include install message if else elseif endif " +
            "foreach endforeach while endwhile function endfunction macro " +
            "endmacro return"
        ),
        keywordSets: [
            1: (
                "PUBLIC PRIVATE INTERFACE REQUIRED CONFIG COMPONENTS PROPERTIES " +
                "CMAKE_CXX_STANDARD CMAKE_BUILD_TYPE ON OFF TRUE FALSE"
            )
        ],
        isFoldable: true
    )

    static let langProps = LanguageDefinition(
        id: "props",
        displayName: "Properties / INI / Env",
        lexerID: "props",
        fileExtensions: [
            "ini", "cfg", "properties", "prefs", "env", "gitignore",
            "gitattributes", "editorconfig"
        ],
        keywords: "",
        lexerProperties: [
            "lexer.props.allow.initial.spaces": "1"
        ],
        isFoldable: true
    )
}
