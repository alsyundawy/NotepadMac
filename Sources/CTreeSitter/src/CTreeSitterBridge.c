/*
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * https://github.com/alsyundawy/NotepadMac
 *
 * NotepadMac is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 */

#include "CTreeSitterBridge.h"
#include <stddef.h>
#include <string.h>

const TSLanguage *tree_sitter_swift(void);
const TSLanguage *tree_sitter_c(void);
const TSLanguage *tree_sitter_python(void);
const TSLanguage *tree_sitter_javascript(void);
const TSLanguage *tree_sitter_lua(void);
const TSLanguage *tree_sitter_json(void);
const TSLanguage *tree_sitter_rust(void);

typedef const TSLanguage *(*CTSLanguageFactory)(void);

typedef struct {
    const char *id;
    CTSLanguageFactory factory;
} CTSLanguageEntry;

static const CTSLanguageEntry cts_language_table[] = {
    { "swift", tree_sitter_swift },
    { "c", tree_sitter_c },
    { "cpp", tree_sitter_c },
    { "objc", tree_sitter_c },
    { "python", tree_sitter_python },
    { "javascript", tree_sitter_javascript },
    { "typescript", tree_sitter_javascript },
    { "jsx", tree_sitter_javascript },
    { "lua", tree_sitter_lua },
    { "json", tree_sitter_json },
    { "rust", tree_sitter_rust }
};

const TSLanguage * _Nullable cts_language_for_id(const char * _Nullable language_id) {
    if (language_id == NULL) {
        return NULL;
    }
    const size_t count = sizeof(cts_language_table) / sizeof(cts_language_table[0]);
    for (size_t i = 0; i < count; i++) {
        if (strcmp(language_id, cts_language_table[i].id) == 0) {
            return cts_language_table[i].factory();
        }
    }
    return NULL;
}

int cts_supports_language(const char * _Nullable language_id) {
    return cts_language_for_id(language_id) != NULL ? 1 : 0;
}
