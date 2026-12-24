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
    static let specializedLanguages: [LanguageDefinition] = [
        langA68k, langAbaqus, langAnsysAPDL, langGNUAssembler, langAvenue,
        langBaan, langBullant, langClarionNoCase, langCppNoCase, langDMAP,
        langDMIS, langEdifact, langEiffelKeywords, langEScript, langEscSeq,
        langFlagShip, langGapAlgebra, langGui4Cli, langHollywood, langIndentFold,
        langKVIrc, langLot, langLout, langMagikSF, langMaxima,
        langMetaPost, langMmixal, langNimrod, langOpal, langOScript,
        langPhpScript, langPLM, langPowerBASIC, langPowerPro, langScriptol,
        langSinex, langSorcins, langSpecman, langMotorolaSRec, langTacl,
        langTads3, langTandemTal, langTakeCommand, langTekHex, langAnsiX12
    ]

    static let langA68k = LanguageDefinition(
        id: "a68k",
        displayName: "Motorola 68k Assembly",
        lexerID: "a68k",
        fileExtensions: ["68k", "a68", "s68"],
        keywords: "move movea movem add sub cmp bra bsr beq bne jmp jsr rts rte lea dbra",
        isFoldable: false
    )

    static let langAbaqus = LanguageDefinition(
        id: "abaqus",
        displayName: "ABAQUS FEA Input",
        lexerID: "abaqus",
        fileExtensions: ["inp"],
        keywords: "node element nset elset material elastic step static boundary cload output",
        isFoldable: true
    )

    static let langAnsysAPDL = LanguageDefinition(
        id: "apdl",
        displayName: "Ansys APDL",
        lexerID: "apdl",
        fileExtensions: ["apdl", "cdb"],
        keywords: "/prep7 /solu /post1 /eof et mp n e d f solve finish *do *enddo *if *endif",
        isFoldable: true
    )

    static let langGNUAssembler = LanguageDefinition(
        id: "gas",
        displayName: "GNU Assembler (GAS)",
        lexerID: "as",
        fileExtensions: ["gas", "sx"],
        keywords: ".text .data .bss .global .globl .section .align .byte .word .long .quad mov ret call jmp",
        isFoldable: true
    )

    static let langAvenue = LanguageDefinition(
        id: "ave",
        displayName: "ArcView Avenue",
        lexerID: "ave",
        fileExtensions: ["ave"],
        keywords: "for each in if then elseif else end return while by break continue true false nil",
        isFoldable: false
    )

    static let langBaan = LanguageDefinition(
        id: "baan",
        displayName: "Baan / Infor LN",
        lexerID: "baan",
        fileExtensions: ["bc", "baan"],
        keywords: "function extern domain table select from where if then else endif for endfor while",
        isFoldable: true
    )

    static let langBullant = LanguageDefinition(
        id: "bullant",
        displayName: "Bullant",
        lexerID: "bullant",
        fileExtensions: ["ant"],
        keywords: "method class if else end while for return self super true false nil",
        isFoldable: true
    )

    static let langClarionNoCase = LanguageDefinition(
        id: "clarionnocase",
        displayName: "Clarion (Case-Insensitive)",
        lexerID: "clarionnocase",
        fileExtensions: ["clwnc"],
        keywords: "program map procedure routine code data if elsif else end loop while accept",
        isFoldable: true
    )

    static let langCppNoCase = LanguageDefinition(
        id: "cppnocase",
        displayName: "C / C++ (Case-Insensitive)",
        lexerID: "cppnocase",
        fileExtensions: ["cppx"],
        keywords: "if else for while switch case break continue return struct class public private void",
        isFoldable: true
    )

    static let langDMAP = LanguageDefinition(
        id: "dmap",
        displayName: "MSC Nastran DMAP",
        lexerID: "DMAP",
        fileExtensions: ["dmap"],
        keywords: "subdmap enddmap type call file if then else endif do while enddo return",
        isFoldable: true
    )

    static let langDMIS = LanguageDefinition(
        id: "dmis",
        displayName: "DMIS (Metrology)",
        lexerID: "DMIS",
        fileExtensions: ["dmi", "dmis"],
        keywords: "dmisman units mode feat meas goto endmes output call macro endmac endfil",
        isFoldable: false
    )

    static let langEdifact = LanguageDefinition(
        id: "edifact",
        displayName: "UN/EDIFACT EDI",
        lexerID: "edifact",
        fileExtensions: ["edi", "edifact"],
        keywords: "",
        isFoldable: true
    )

    static let langEiffelKeywords = LanguageDefinition(
        id: "eiffelkw",
        displayName: "Eiffel (Keyword Folding)",
        lexerID: "eiffelkw",
        fileExtensions: ["eif"],
        keywords: "class feature create inherit is do ensure require if then else end loop until",
        isFoldable: true
    )

    static let langEScript = LanguageDefinition(
        id: "escript",
        displayName: "EScript (POL)",
        lexerID: "escript",
        fileExtensions: ["em", "src"],
        keywords: "program function endfunction var const if elseif else endif while for foreach return",
        isFoldable: true
    )

    static let langEscSeq = LanguageDefinition(
        id: "escseq",
        displayName: "ANSI Escape Sequences Log",
        lexerID: "escseq",
        fileExtensions: ["ansi", "vt"],
        keywords: "",
        lexerProperties: [
            "lexer.escseq.colour.text": "1"
        ],
        isFoldable: false
    )

    static let langFlagShip = LanguageDefinition(
        id: "flagship",
        displayName: "FlagShip / Clipper / xBase",
        lexerID: "flagship",
        fileExtensions: ["prg", "ch"],
        keywords: "function procedure local static public private if else elseif endif do while for next return",
        isFoldable: true
    )

    static let langGapAlgebra = LanguageDefinition(
        id: "gap",
        displayName: "GAP Computational Algebra",
        lexerID: "gap",
        fileExtensions: ["g", "gi", "gdgap"],
        keywords: "local function end if then elif else fi for while do od repeat until return true false",
        isFoldable: true
    )

    static let langGui4Cli = LanguageDefinition(
        id: "gui4cli",
        displayName: "Gui4Cli",
        lexerID: "gui4cli",
        fileExtensions: ["gc", "gui"],
        keywords: "g4c window xonoff xbutton xlistview textfile if else endif while gosub return",
        isFoldable: true
    )

    static let langHollywood = LanguageDefinition(
        id: "hollywood",
        displayName: "Hollywood Multimedia",
        lexerID: "hollywood",
        fileExtensions: ["hws"],
        keywords: "function endfunction local global const if elseif else endif for next while wend return",
        isFoldable: true
    )

    static let langIndentFold = LanguageDefinition(
        id: "indent",
        displayName: "Indent-Fold Text",
        lexerID: "indent",
        fileExtensions: ["ind"],
        keywords: "",
        isFoldable: true
    )

    static let langKVIrc = LanguageDefinition(
        id: "kvirc",
        displayName: "KVIrc Script",
        lexerID: "kvirc",
        fileExtensions: ["kvs"],
        keywords: "alias event class function if else switch case foreach for while return halt",
        isFoldable: true
    )

    static let langLot = LanguageDefinition(
        id: "lot",
        displayName: "LOT Test Log",
        lexerID: "lot",
        fileExtensions: ["lot"],
        keywords: "",
        isFoldable: false
    )

    static let langLout = LanguageDefinition(
        id: "lout",
        displayName: "Lout Document Formatter",
        lexerID: "lout",
        fileExtensions: ["lt", "lout"],
        keywords: "@SysInclude @Include @Document @Text @Section @EndSections @Begin @End @Display",
        isFoldable: false
    )

    static let langMagikSF = LanguageDefinition(
        id: "magiksf",
        displayName: "Smallworld Magik",
        lexerID: "magiksf",
        fileExtensions: ["magik"],
        keywords: "_method _endmethod _proc _endproc _if _then _elif _else _endif _loop _endloop _return",
        isFoldable: true
    )

    static let langMaxima = LanguageDefinition(
        id: "maxima",
        displayName: "Maxima CAS",
        lexerID: "maxima",
        fileExtensions: ["mac", "wxm"],
        keywords: "if then elseif else for thru step do while block return local diff integrate solve",
        isFoldable: false
    )

    static let langMetaPost = LanguageDefinition(
        id: "metapost",
        displayName: "MetaPost",
        lexerID: "metapost",
        fileExtensions: ["mp", "mpost"],
        keywords: "beginfig endfig draw fill pickup pen pair numeric path string if else fi for endfor end",
        isFoldable: false
    )

    static let langMmixal = LanguageDefinition(
        id: "mmixal",
        displayName: "MMIXAL Assembly",
        lexerID: "mmixal",
        fileExtensions: ["mms"],
        keywords: "loc prefix greg is byte wyde tetra octa lda ldo sto add sub mul div jmp go trap",
        isFoldable: false
    )

    static let langNimrod = LanguageDefinition(
        id: "nimrod",
        displayName: "Nimrod (Legacy Nim)",
        lexerID: "nimrod",
        fileExtensions: ["nimrod"],
        keywords: "proc func method template macro var let const type if elif else when while for return",
        isFoldable: true
    )

    static let langOpal = LanguageDefinition(
        id: "opal",
        displayName: "OPAL Functional",
        lexerID: "opal",
        fileExtensions: ["impl", "sign"],
        keywords: "SIGNATURE IMPLEMENTATION IMPORT ONLY DEF FUN TYPE DATA IF THEN ELSE FI LET IN",
        isFoldable: false
    )

    static let langOScript = LanguageDefinition(
        id: "oscript",
        displayName: "OpenText OScript",
        lexerID: "oscript",
        fileExtensions: ["os", "oscript"],
        keywords: "function script if elseif else end for while repeat switch case default return super",
        isFoldable: true
    )

    static let langPhpScript = LanguageDefinition(
        id: "phpscript",
        displayName: "PHP Standalone Script",
        lexerID: "phpscript",
        fileExtensions: ["phps"],
        keywords: "function class interface trait public private protected return if else foreach echo",
        isFoldable: true
    )

    static let langPLM = LanguageDefinition(
        id: "plm",
        displayName: "Intel PL/M",
        lexerID: "PL/M",
        fileExtensions: ["plm"],
        keywords: "declare literally procedure do end if then else while call return byte address based",
        isFoldable: true
    )

    static let langPowerBASIC = LanguageDefinition(
        id: "powerbasic",
        displayName: "PowerBASIC",
        lexerID: "powerbasic",
        fileExtensions: ["pbas", "bi8"],
        keywords: "function sub end if then elseif else for next while wend dim local global static return",
        isFoldable: true
    )

    static let langPowerPro = LanguageDefinition(
        id: "powerpro",
        displayName: "PowerPro Script",
        lexerID: "powerpro",
        fileExtensions: ["powerpro"],
        keywords: "if else endif for endfor while do local static global function quit wait exec",
        isFoldable: true
    )

    static let langScriptol = LanguageDefinition(
        id: "scriptol",
        displayName: "Scriptol",
        lexerID: "scriptol",
        fileExtensions: ["solp"],
        keywords: "class struct void int text real boolean if else for in while return print",
        isFoldable: true
    )

    static let langSinex = LanguageDefinition(
        id: "sinex",
        displayName: "SINEX Geodetic Format",
        lexerID: "sinex",
        fileExtensions: ["snx", "sinex"],
        keywords: "",
        isFoldable: false
    )

    static let langSorcins = LanguageDefinition(
        id: "sorcins",
        displayName: "Sorcus CNC (Sorcins)",
        lexerID: "sorcins",
        fileExtensions: ["lis", "sor"],
        keywords: "",
        isFoldable: false
    )

    static let langSpecman = LanguageDefinition(
        id: "specman",
        displayName: "Specman e Verification",
        lexerID: "specman",
        fileExtensions: ["evec", "spmn"],
        keywords: "struct unit extend is only if else for each while keep assert expect event return",
        isFoldable: true
    )

    static let langMotorolaSRec = LanguageDefinition(
        id: "srec",
        displayName: "Motorola S-Record",
        lexerID: "srec",
        fileExtensions: ["srec", "s19", "s28", "s37", "mot"],
        keywords: "",
        isFoldable: false
    )

    static let langTacl = LanguageDefinition(
        id: "tacl",
        displayName: "Tandem TACL",
        lexerID: "TACL",
        fileExtensions: ["tacl"],
        keywords: "?section ?tacl #if #then #else #endif #loop #def #frame #unframe #output #result",
        isFoldable: true
    )

    static let langTads3 = LanguageDefinition(
        id: "tads3",
        displayName: "TADS 3",
        lexerID: "tads3",
        fileExtensions: ["t3", "tad"],
        keywords: "class object function if else for while switch case break return local true nil self",
        isFoldable: true
    )

    static let langTandemTal = LanguageDefinition(
        id: "tal",
        displayName: "Tandem TAL",
        lexerID: "TAL",
        fileExtensions: ["tal"],
        keywords: "proc subproc begin end if then else while do for call return int string real",
        isFoldable: true
    )

    static let langTakeCommand = LanguageDefinition(
        id: "tcmd",
        displayName: "Take Command / TCC Batch",
        lexerID: "tcmd",
        fileExtensions: ["btm"],
        keywords: "iff then elseiff else endiff do enddo switch case default endswitch set local gosub return",
        isFoldable: true
    )

    static let langTekHex = LanguageDefinition(
        id: "tehex",
        displayName: "Tektronix Extended HEX",
        lexerID: "tehex",
        fileExtensions: ["tek", "tehex"],
        keywords: "",
        isFoldable: false
    )

    static let langAnsiX12 = LanguageDefinition(
        id: "x12",
        displayName: "ANSI X12 EDI",
        lexerID: "x12",
        fileExtensions: ["x12", "x12edi"],
        keywords: "",
        isFoldable: true
    )
}
