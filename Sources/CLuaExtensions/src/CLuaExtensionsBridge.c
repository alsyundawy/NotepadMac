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

#include "CLuaExtensionsBridge.h"
#include "lauxlib.h"

int luaopen_lpeg(lua_State * _Nonnull L);
int luaopen_luautf8(lua_State * _Nonnull L);

void clua_preload_extensions(lua_State * _Nonnull L) {
    if (L == NULL) {
        return;
    }
    luaL_getsubtable(L, LUA_REGISTRYINDEX, LUA_PRELOAD_TABLE);
    lua_pushcfunction(L, luaopen_lpeg);
    lua_setfield(L, -2, "lpeg");
    lua_pushcfunction(L, luaopen_luautf8);
    lua_setfield(L, -2, "luautf8");
    lua_pop(L, 1);
}
