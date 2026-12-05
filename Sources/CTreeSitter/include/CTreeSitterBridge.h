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

#ifndef CTREESITTER_BRIDGE_H
#define CTREESITTER_BRIDGE_H

#include "tree_sitter/api.h"

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Returns the static tree-sitter `TSLanguage` descriptor matching the given
 * NotepadMac language identifier, or NULL if unsupported.
 */
const TSLanguage * _Nullable cts_language_for_id(const char * _Nullable language_id);

/** Returns 1 if the given NotepadMac language identifier has a bundled grammar, else 0. */
int cts_supports_language(const char * _Nullable language_id);

#ifdef __cplusplus
}
#endif

#endif /* CTREESITTER_BRIDGE_H */
