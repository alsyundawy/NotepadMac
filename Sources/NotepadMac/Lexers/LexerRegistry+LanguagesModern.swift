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
    static let modernLanguages: [LanguageDefinition] = [
        langAsciiDoc, langBibTeX, langClojure, langConf, langCrontab,
        langCsound, langEiffel, langElixir, langErrorList, langForth,
        langFreeBasic, langGettextPO, langGlsl, langGraphQL, langGroovy,
        langHaxe, langInno, langMojo, langMSSQL, langMySQL,
        langNsis, langOctave, langPostScript, langPovRay, langProtobuf,
        langPureBasic, langRaku, langRegistry, langSmalltalk, langSML,
        langSolidity, langSystemVerilog, langTerraform, langTeX, langTxt2tags,
        langVisualProlog,
        langAbl, langAsn1, langAsymptote, langAutoIt, langAviSynth,
        langBlitzBasic, langCil, langClarion, langDataFlex, langEcl,
        langFortran77, langIecSt, langIntelHex, langKixtart, langLiterateHaskell,
        langModula, langRebol, langSas, langSpice, langStata,
        langTroff, langVBScript
    ]

    static let langAsciiDoc = LanguageDefinition(
        id: "asciidoc",
        displayName: "AsciiDoc",
        lexerID: "asciidoc",
        fileExtensions: ["adoc", "asciidoc"],
        keywords: "",
        isFoldable: true
    )

    static let langBibTeX = LanguageDefinition(
        id: "bibtex",
        displayName: "BibTeX",
        lexerID: "bib",
        fileExtensions: ["bib"],
        keywords: (
            "article book booklet conference inbook incollection " +
            "inproceedings manual mastersthesis misc phdthesis " +
            "proceedings techreport unpublished string preamble comment"
        ),
        isFoldable: true
    )

    static let langClojure = LanguageDefinition(
        id: "clojure",
        displayName: "Clojure",
        lexerID: "lisp",
        fileExtensions: ["clj", "cljs", "cljc", "edn"],
        keywords: (
            "def defn defn- defmacro defmulti defmethod defprotocol defrecord " +
            "deftype ns require use import refer let fn loop recur if when " +
            "cond case do try catch finally throw true false nil and or not"
        ),
        isFoldable: true
    )

    static let langConf = LanguageDefinition(
        id: "conf",
        displayName: "Apache / Nginx Config",
        lexerID: "conf",
        fileExtensions: ["conf", "htaccess", "nginx"],
        keywords: (
            "server location http events stream upstream listen server_name " +
            "root index proxy_pass rewrite try_files return ssl_certificate " +
            "VirtualHost Directory DocumentRoot RewriteEngine RewriteRule"
        ),
        isFoldable: true
    )

    static let langCrontab = LanguageDefinition(
        id: "crontab",
        displayName: "Crontab",
        lexerID: "nncrontab",
        fileExtensions: ["tab", "cron"],
        keywords: "MAILTO PATH SHELL HOME USER LOGNAME",
        isFoldable: false
    )

    static let langCsound = LanguageDefinition(
        id: "csound",
        displayName: "Csound",
        lexerID: "csound",
        fileExtensions: ["csd", "orc", "sco"],
        keywords: (
            "instr endin opcode endop sr kr ksmps nchnls 0dbfs if then " +
            "else elseif endif while od return"
        ),
        isFoldable: true
    )

    static let langEiffel = LanguageDefinition(
        id: "eiffel",
        displayName: "Eiffel",
        lexerID: "eiffel",
        fileExtensions: ["e"],
        keywords: (
            "agent alias all and as assign attribute check class convert " +
            "create current debug deferred do else elseif end ensure " +
            "expanded export external false feature from frozen if implies " +
            "inherit inspect invariant is like local loop not note obsolete " +
            "old once only or precursor redefine rename require rescue result " +
            "retry select separate then true tuple undefine until variant " +
            "void when xor"
        ),
        isFoldable: true
    )

    static let langElixir = LanguageDefinition(
        id: "elixir",
        displayName: "Elixir",
        lexerID: "ruby",
        fileExtensions: ["ex", "exs"],
        keywords: (
            "def defp defmodule defstruct defprotocol defimpl defmacro " +
            "defmacrop defguard do end fn if unless case cond with for in " +
            "receive after rescue catch try raise throw alias import require " +
            "use quote unquote true false nil and or not when"
        ),
        isFoldable: true
    )

    static let langErrorList = LanguageDefinition(
        id: "errorlist",
        displayName: "Build Output / Error Log",
        lexerID: "errorlist",
        fileExtensions: ["err", "buildlog"],
        keywords: "",
        isFoldable: false
    )

    static let langForth = LanguageDefinition(
        id: "forth",
        displayName: "Forth",
        lexerID: "forth",
        fileExtensions: ["fth", "4th", "forth", "frt"],
        keywords: (
            "if else then begin until again while repeat do +loop loop " +
            "leave exit case of endof endcase dup drop swap over rot emit cr"
        ),
        keywordSets: [
            1: "constant variable value create does> allot cells cell+",
            2: ": ;"
        ],
        isFoldable: true
    )

    static let langFreeBasic = LanguageDefinition(
        id: "freebasic",
        displayName: "FreeBASIC",
        lexerID: "freebasic",
        fileExtensions: ["bi", "fb"],
        keywords: (
            "as byref byval case class const continue declare dim do else " +
            "elseif end endif enum exit export extern for function if import " +
            "in next property public private return select shared static step " +
            "sub then to type until wend while with"
        ),
        isFoldable: true
    )

    static let langGettextPO = LanguageDefinition(
        id: "po",
        displayName: "Gettext PO",
        lexerID: "po",
        fileExtensions: ["po", "pot"],
        keywords: "",
        isFoldable: false
    )

    static let langGlsl = LanguageDefinition(
        id: "glsl",
        displayName: "GLSL / HLSL / WGSL Shader",
        lexerID: "cpp",
        fileExtensions: [
            "glsl", "vert", "frag", "comp", "geom", "tesc", "tese", "wgsl",
            "hlsl", "fx"
        ],
        keywords: (
            "attribute const uniform varying layout centroid flat smooth " +
            "noperspective break continue do for while switch case default " +
            "if else in out inout true false invariant discard return struct " +
            "void fn var let group binding location vertex fragment compute"
        ),
        keywordSets: [
            1: (
                "float vec2 vec3 vec4 dvec2 dvec3 dvec4 int ivec2 ivec3 ivec4 " +
                "uint uvec2 uvec3 uvec4 bool bvec2 bvec3 bvec4 mat2 mat3 mat4 " +
                "sampler2D sampler3D samplerCube texture2D"
            )
        ],
        isFoldable: true
    )

    static let langGraphQL = LanguageDefinition(
        id: "graphql",
        displayName: "GraphQL",
        lexerID: "python",
        fileExtensions: ["graphql", "gql"],
        keywords: (
            "schema query mutation subscription fragment on type interface " +
            "union enum input extend directive scalar implements repeatable " +
            "true false null"
        ),
        keywordSets: [
            1: "Int Float String Boolean ID"
        ],
        isFoldable: true
    )

    static let langGroovy = LanguageDefinition(
        id: "groovy",
        displayName: "Groovy / Gradle",
        lexerID: "cpp",
        fileExtensions: ["groovy", "gvy", "gy", "gsh", "gradle"],
        keywords: (
            "abstract as assert boolean break byte case catch char class " +
            "const continue def default do double else enum extends false " +
            "final finally float for goto if implements import in instanceof " +
            "int interface long native new null package private protected " +
            "public return short static strictfp super switch synchronized " +
            "this throw throws trait transient true try void volatile while"
        ),
        lexerProperties: [
            "lexer.cpp.digit.separator": "_",
            "lexer.cpp.triplequoted.strings": "1",
            "lexer.cpp.escape.sequence": "1"
        ],
        isFoldable: true
    )

    static let langHaxe = LanguageDefinition(
        id: "haxe",
        displayName: "Haxe",
        lexerID: "cpp",
        fileExtensions: ["hx", "hxml"],
        keywords: (
            "abstract break case cast catch class continue default do " +
            "dynamic else enum extends extern false final for function if " +
            "implements import in inline interface macro new null operator " +
            "overload override package private public return static super " +
            "switch this throw true try typedef untyped using var while"
        ),
        keywordSets: [
            1: "Void Bool Int Float String Array Map Dynamic Null"
        ],
        isFoldable: true
    )

    static let langInno = LanguageDefinition(
        id: "inno",
        displayName: "Inno Setup",
        lexerID: "inno",
        fileExtensions: ["iss"],
        keywords: "Setup Languages Types Components Tasks Files Icons Run Code",
        isFoldable: true
    )

    static let langMojo = LanguageDefinition(
        id: "mojo",
        displayName: "Mojo",
        lexerID: "python",
        fileExtensions: ["mojo"],
        keywords: (
            "fn def struct trait var alias let owned borrowed inout " +
            "raising if elif else for while match case break continue pass " +
            "return with from import as try except finally raise True False " +
            "None and or not in is"
        ),
        keywordSets: [
            1: "Int Bool Float32 Float64 String Slice SIMD DType Tensor Pointer"
        ],
        isFoldable: true
    )

    static let langMSSQL = LanguageDefinition(
        id: "mssql",
        displayName: "T-SQL (SQL Server)",
        lexerID: "mssql",
        fileExtensions: ["tsql"],
        keywords: (
            "SELECT FROM WHERE INSERT INTO UPDATE DELETE CREATE ALTER DROP " +
            "EXEC EXECUTE DECLARE SET BEGIN END IF ELSE WHILE TRY CATCH " +
            "COMMIT ROLLBACK TRANSACTION JOIN INNER LEFT RIGHT GROUP BY ORDER " +
            "HAVING AS AND OR NOT NULL IS TOP DISTINCT"
        ),
        keywordSets: [
            1: "INT BIGINT VARCHAR NVARCHAR DATETIME BIT DECIMAL FLOAT UNIQUEIDENTIFIER"
        ],
        isFoldable: true
    )

    static let langMySQL = LanguageDefinition(
        id: "mysql",
        displayName: "MySQL",
        lexerID: "mysql",
        fileExtensions: ["mysql"],
        keywords: (
            "SELECT FROM WHERE INSERT INTO UPDATE DELETE CREATE ALTER DROP " +
            "SHOW DESCRIBE EXPLAIN USE JOIN INNER LEFT RIGHT GROUP BY ORDER " +
            "HAVING LIMIT OFFSET AS AND OR NOT NULL IS DISTINCT BEGIN END " +
            "COMMIT ROLLBACK PROCEDURE FUNCTION TRIGGER"
        ),
        keywordSets: [
            1: "INT BIGINT VARCHAR TEXT DATETIME BOOLEAN DECIMAL JSON ENGINE CHARSET"
        ],
        isFoldable: true
    )

    static let langNsis = LanguageDefinition(
        id: "nsis",
        displayName: "NSIS Installer",
        lexerID: "nsis",
        fileExtensions: ["nsi", "nsh"],
        keywords: (
            "Name OutFile InstallDir Section SectionEnd Function FunctionEnd " +
            "Page SetOutPath File Delete CreateDirectory CreateShortCut " +
            "ExecWait DetailPrint MessageBox"
        ),
        isFoldable: true
    )

    static let langOctave = LanguageDefinition(
        id: "octave",
        displayName: "GNU Octave",
        lexerID: "octave",
        fileExtensions: ["oct"],
        keywords: (
            "break case catch continue do else elseif end endfor endfunction " +
            "endif endswitch endwhile for function global if otherwise " +
            "persistent return switch try until unwind_protect while"
        ),
        isFoldable: true
    )

    static let langPostScript = LanguageDefinition(
        id: "ps",
        displayName: "PostScript",
        lexerID: "ps",
        fileExtensions: ["ps", "eps"],
        keywords: (
            "def bind exch dup pop roll index clear moveto lineto curveto " +
            "closepath stroke fill showpage gsave grestore setlinewidth " +
            "setrgbcolor findfont scalefont setfont show if ifelse for repeat"
        ),
        isFoldable: false
    )

    static let langPovRay = LanguageDefinition(
        id: "pov",
        displayName: "POV-Ray",
        lexerID: "pov",
        fileExtensions: ["pov"],
        keywords: (
            "camera light_source background global_settings sphere box cone " +
            "cylinder plane torus mesh2 union difference intersection " +
            "pigment texture finish normal color rgb translate rotate scale"
        ),
        isFoldable: true
    )

    static let langProtobuf = LanguageDefinition(
        id: "protobuf",
        displayName: "Protocol Buffers",
        lexerID: "cpp",
        fileExtensions: ["proto"],
        keywords: (
            "syntax edition package import public weak option message enum " +
            "service rpc returns stream oneof map repeated optional required " +
            "reserved extensions extend to max true false"
        ),
        keywordSets: [
            1: (
                "double float int32 int64 uint32 uint64 sint32 sint64 fixed32 " +
                "fixed64 sfixed32 sfixed64 bool string bytes Any Duration Timestamp"
            )
        ],
        isFoldable: true
    )

    static let langPureBasic = LanguageDefinition(
        id: "purebasic",
        displayName: "PureBASIC",
        lexerID: "purebasic",
        fileExtensions: ["pb", "pbi"],
        keywords: (
            "And Break Case Continue Data DataSection Debug Declare Define " +
            "Dim Else ElseIf End EndDataSection EndIf EndProcedure EndSelect " +
            "EndStructure Enumeration For ForEach Global Goto If Import Next " +
            "Not Or Procedure ProcedureReturn Protected Repeat Return Select " +
            "Structure To Until Wend While"
        ),
        isFoldable: true
    )

    static let langRaku = LanguageDefinition(
        id: "raku",
        displayName: "Raku",
        lexerID: "raku",
        fileExtensions: ["raku", "rakumod", "rakutest", "p6", "pm6", "pl6"],
        keywords: (
            "class role grammar subset module enum package sub method multi " +
            "proto my our state has let temp constant if elsif else unless " +
            "given when default for loop while until repeat try catch return " +
            "last next redo take gather True False Nil"
        ),
        keywordSets: [
            2: "Int Str Num Rat Bool Any Mu Array Hash List Seq Junction"
        ],
        lexerProperties: [
            "fold.raku.comment.multiline": "1",
            "fold.raku.comment.pod": "1"
        ],
        isFoldable: true
    )

    static let langRegistry = LanguageDefinition(
        id: "registry",
        displayName: "Windows Registry",
        lexerID: "registry",
        fileExtensions: ["reg"],
        keywords: "",
        isFoldable: true
    )

    static let langSmalltalk = LanguageDefinition(
        id: "smalltalk",
        displayName: "Smalltalk",
        lexerID: "smalltalk",
        fileExtensions: ["st"],
        keywords: (
            "self super nil true false thisContext ifTrue: ifFalse: whileTrue: " +
            "timesRepeat: to:do:"
        ),
        isFoldable: false
    )

    static let langSML = LanguageDefinition(
        id: "sml",
        displayName: "Standard ML",
        lexerID: "SML",
        fileExtensions: ["sml", "sig", "fun"],
        keywords: (
            "abstype and andalso as case datatype do else end eqtype " +
            "exception fn fun functor handle if in include infix infixr " +
            "let local nonfix of op open orelse raise rec sharing sig " +
            "signature struct structure then type val where while with " +
            "withtype true false"
        ),
        isFoldable: true
    )

    static let langSolidity = LanguageDefinition(
        id: "solidity",
        displayName: "Solidity",
        lexerID: "cpp",
        fileExtensions: ["sol"],
        keywords: (
            "pragma solidity import from contract interface library abstract " +
            "struct enum event error modifier function constructor fallback " +
            "receive public private internal external pure view payable " +
            "virtual override returns return memory storage calldata immutable " +
            "constant mapping if else for while do break continue try catch " +
            "revert require assert emit new delete indexed using is as true false"
        ),
        keywordSets: [
            1: "address bool string bytes bytes32 int uint int256 uint256 wei gwei ether"
        ],
        lexerProperties: [
            "lexer.cpp.digit.separator": "_"
        ],
        isFoldable: true
    )

    static let langSystemVerilog = LanguageDefinition(
        id: "systemverilog",
        displayName: "SystemVerilog",
        lexerID: "verilog",
        fileExtensions: ["sv", "svh"],
        keywords: (
            "always always_comb always_ff always_latch and assert assume " +
            "automatic begin bind bit break case casex casez class clocking " +
            "const constraint continue cover covergroup default disable do " +
            "edge else end endcase endclass endfunction endgenerate " +
            "endinterface endmodule endpackage endprogram endproperty " +
            "endsequence endtask enum export extends extern final for foreach " +
            "forever fork function generate genvar if iff import input " +
            "inside int integer interface join join_any join_none local " +
            "localparam logic module modport negedge new null output package " +
            "parameter posedge priority program property protected pure rand " +
            "randc ref reg repeat return sequence static struct super task " +
            "this typedef union unique unsigned var virtual void wait while wire"
        ),
        isFoldable: true
    )

    static let langTerraform = LanguageDefinition(
        id: "terraform",
        displayName: "Terraform / HCL",
        lexerID: "nix",
        fileExtensions: ["tf", "tfvars", "hcl"],
        keywords: (
            "terraform required_version required_providers provider resource " +
            "data variable output locals module moved import check for_each " +
            "count depends_on lifecycle true false null"
        ),
        isFoldable: true
    )

    static let langTeX = LanguageDefinition(
        id: "tex",
        displayName: "TeX (Plain / DocTeX)",
        lexerID: "tex",
        fileExtensions: ["dtx", "ins"],
        keywords: "",
        isFoldable: false
    )

    static let langTxt2tags = LanguageDefinition(
        id: "txt2tags",
        displayName: "txt2tags",
        lexerID: "txt2tags",
        fileExtensions: ["t2t"],
        keywords: "",
        isFoldable: false
    )

    static let langVisualProlog = LanguageDefinition(
        id: "visualprolog",
        displayName: "Visual Prolog",
        lexerID: "visualprolog",
        fileExtensions: ["pro", "vip"],
        keywords: (
            "class implement interface open domains facts clauses predicates " +
            "properties goal constants if then elseif else foreach try catch " +
            "finally fail succeed cut and or"
        ),
        isFoldable: true
    )

    static let langAbl = LanguageDefinition(
        id: "abl",
        displayName: "Progress / OpenEdge ABL",
        lexerID: "abl",
        fileExtensions: ["abl"],
        keywords: (
            "assign begin block-level define display do each else end error " +
            "find first for format function if input message no-undo output " +
            "procedure repeat return run table then throw undo variable while"
        ),
        isFoldable: true
    )

    static let langAsn1 = LanguageDefinition(
        id: "asn1",
        displayName: "ASN.1",
        lexerID: "asn1",
        fileExtensions: ["asn", "asn1"],
        keywords: (
            "absent all any application automatic begin bit bmpstring boolean " +
            "by choice class components default defined definitions embedded " +
            "end enumerated explicit exports extensible external false from " +
            "ia5string identifier implicit imports integer max min null object " +
            "octet optional present private real sequence set size string tags " +
            "true universal utf8string with"
        ),
        isFoldable: true
    )

    static let langAsymptote = LanguageDefinition(
        id: "asy",
        displayName: "Asymptote",
        lexerID: "asy",
        fileExtensions: ["asy"],
        keywords: (
            "and break case continue default do else false for if import " +
            "include new null operator private public return struct true var " +
            "while void int real bool string pair triple path pen transform"
        ),
        isFoldable: true
    )

    static let langAutoIt = LanguageDefinition(
        id: "au3",
        displayName: "AutoIt v3",
        lexerID: "au3",
        fileExtensions: ["au3"],
        keywords: (
            "and byref case const continuecase continueloop default dim do " +
            "else elseif endfunc endif endselect endswitch endwith enum exit " +
            "exitloop false for func global if in local next not null or redim " +
            "return select static step switch then to true until volatile wend while with"
        ),
        isFoldable: true
    )

    static let langAviSynth = LanguageDefinition(
        id: "avs",
        displayName: "AviSynth",
        lexerID: "avs",
        fileExtensions: ["avs", "avsi"],
        keywords: "function global return try catch true false",
        isFoldable: true
    )

    static let langBlitzBasic = LanguageDefinition(
        id: "blitzbasic",
        displayName: "BlitzBasic",
        lexerID: "blitzbasic",
        fileExtensions: ["bb"],
        keywords: (
            "and case const data default dim each else elseif end end function " +
            "endif exit false for forever function global gosub goto if local " +
            "new next not null or repeat return select step then to true type until wend while"
        ),
        isFoldable: true
    )

    static let langCil = LanguageDefinition(
        id: "cil",
        displayName: ".NET CIL / MSIL",
        lexerID: "cil",
        fileExtensions: ["il", "cil"],
        keywords: (
            ".assembly .class .method .field .property .entrypoint .locals " +
            ".maxstack public private static instance cil managed void int32 " +
            "string ldstr call callvirt ret nop ldarg stloc ldloc br brtrue brfalse"
        ),
        isFoldable: true
    )

    static let langClarion = LanguageDefinition(
        id: "clarion",
        displayName: "Clarion",
        lexerID: "clarion",
        fileExtensions: ["clw"],
        keywords: (
            "program map member module procedure function routine code data " +
            "begin end if elsif else loop while until case of accept display " +
            "open close get put add delete return"
        ),
        isFoldable: true
    )

    static let langDataFlex = LanguageDefinition(
        id: "dataflex",
        displayName: "DataFlex",
        lexerID: "dataflex",
        fileExtensions: ["vw", "dg", "pkg"],
        keywords: (
            "class object end_class end_object procedure function end_procedure " +
            "end_function property begin end if else while loop repeat until for " +
            "to from send get set move to integer string number boolean"
        ),
        isFoldable: true
    )

    static let langEcl = LanguageDefinition(
        id: "ecl",
        displayName: "ECL (HPCC Systems)",
        lexerID: "ecl",
        fileExtensions: ["ecl"],
        keywords: (
            "record dataset module interface export shared import function " +
            "macro service project join iterate rollup sort dedup table " +
            "output count sum ave min max if case choose in not and or true false"
        ),
        isFoldable: true
    )

    static let langFortran77 = LanguageDefinition(
        id: "fortran77",
        displayName: "Fortran 77 (Fixed Form)",
        lexerID: "f77",
        fileExtensions: ["f77", "ftn"],
        keywords: (
            "program subroutine function common data dimension equivalence " +
            "implicit integer real double precision complex logical character " +
            "parameter if then else elseif endif do continue goto call return stop end"
        ),
        isFoldable: true
    )

    static let langIecSt = LanguageDefinition(
        id: "sttxt",
        displayName: "IEC 61131 Structured Text",
        lexerID: "fcST",
        fileExtensions: ["sttxt", "scl", "pou"],
        keywords: (
            "program end_program function end_function function_block " +
            "end_function_block var var_input var_output var_in_out end_var " +
            "type end_type struct end_struct if then elsif else end_if case of " +
            "end_case for to by do end_for while repeat until return exit and or xor not true false"
        ),
        isFoldable: true
    )

    static let langIntelHex = LanguageDefinition(
        id: "ihex",
        displayName: "Intel HEX",
        lexerID: "ihex",
        fileExtensions: ["hex", "ihex"],
        keywords: "",
        isFoldable: false
    )

    static let langKixtart = LanguageDefinition(
        id: "kix",
        displayName: "KiXtart",
        lexerID: "kix",
        fileExtensions: ["kix"],
        keywords: (
            "and beep break call cd cls color copy debug del dim do display " +
            "each else endif exit flushtime for function global go gosub goto " +
            "if in loop md next not or password play quit rd redim return run " +
            "select set setl setm settime shell sleep small step to until use while"
        ),
        isFoldable: true
    )

    static let langLiterateHaskell = LanguageDefinition(
        id: "literatehaskell",
        displayName: "Literate Haskell",
        lexerID: "literatehaskell",
        fileExtensions: ["lhs"],
        keywords: (
            "case class data default deriving do else if import in infix " +
            "infixl infixr instance let module newtype of then type where"
        ),
        isFoldable: true
    )

    static let langModula = LanguageDefinition(
        id: "modula",
        displayName: "Modula-2 / Modula-3",
        lexerID: "modula",
        fileExtensions: ["mod", "def"],
        keywords: (
            "and array begin by case const definition div do else elsif end " +
            "exit export for from if implementation import in loop mod module " +
            "not of or pointer procedure qualified record repeat return set then " +
            "to type until var while with"
        ),
        isFoldable: true
    )

    static let langRebol = LanguageDefinition(
        id: "rebol",
        displayName: "REBOL",
        lexerID: "rebol",
        fileExtensions: ["reb", "rebol"],
        keywords: (
            "rebol func function has does if either unless case switch while " +
            "until loop repeat foreach forall parse compose reduce rejoin " +
            "print probe mold form make context object true false none"
        ),
        isFoldable: true
    )

    static let langSas = LanguageDefinition(
        id: "sas",
        displayName: "SAS",
        lexerID: "sas",
        fileExtensions: ["sas"],
        keywords: (
            "data proc run quit set merge by where keep drop rename retain " +
            "if then else do end output libname filename title footnote " +
            "%macro %mend %let %put %if %then %else %do %end"
        ),
        isFoldable: true
    )

    static let langSpice = LanguageDefinition(
        id: "spice",
        displayName: "SPICE Netlist",
        lexerID: "spice",
        fileExtensions: ["cir", "spice", "spc"],
        keywords: (
            ".ac .dc .end .ends .ic .include .lib .model .nodeset .op .options " +
            ".param .plot .print .probe .step .subckt .temp .tran"
        ),
        isFoldable: false
    )

    static let langStata = LanguageDefinition(
        id: "stata",
        displayName: "Stata",
        lexerID: "stata",
        fileExtensions: ["ado", "do"],
        keywords: (
            "program end capture quietly noisily if else foreach forvalues " +
            "while local global tempvar tempfile gen generate replace drop " +
            "keep sort merge append regress summarize tabulate use save clear exit"
        ),
        isFoldable: true
    )

    static let langTroff = LanguageDefinition(
        id: "troff",
        displayName: "troff / Unix Man Page",
        lexerID: "troff",
        fileExtensions: ["man", "roff", "troff"],
        keywords: "",
        isFoldable: false
    )

    static let langVBScript = LanguageDefinition(
        id: "vbscript",
        displayName: "VBScript",
        lexerID: "vbscript",
        fileExtensions: ["vbs", "vbe", "wsf"],
        keywords: (
            "and as boolean byref byval call case class const dim do each " +
            "else elseif empty end eqv erase error exit false for function " +
            "get goto if imp in is let loop mod new next not nothing null " +
            "on option or private property public randomize redim rem resume " +
            "select set step sub then to true until wend while with xor"
        ),
        isFoldable: true
    )
}
