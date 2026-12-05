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

#ifndef CLUA_EXTENSIONS_BRIDGE_H
#define CLUA_EXTENSIONS_BRIDGE_H

#include "lua.h"

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Registers static Lua C extensions (`lpeg`, `luautf8`) into `package.preload`
 * for the given Lua state while keeping filesystem C modules (`lfs`) disabled.
 */
void clua_preload_extensions(lua_State * _Nonnull L);

#ifdef __cplusplus
}
#endif

#endif /* CLUA_EXTENSIONS_BRIDGE_H */
