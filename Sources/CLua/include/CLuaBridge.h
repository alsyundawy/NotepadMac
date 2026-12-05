//
//  CLuaBridge.h
//  NotepadMac
//
//  Swift-friendly C bridge helpers for Lua function-like macros
//

#ifndef CLuaBridge_h
#define CLuaBridge_h

#include "lua.h"
#include "lauxlib.h"
#include "lualib.h"

#ifdef __cplusplus
extern "C" {
#endif

#include <string.h>

static inline void lua_open_all_libs(lua_State * _Nonnull L) {
    luaL_openselectedlibs(L, ~0, 0);
}

static inline void lua_open_sandbox_libs(lua_State * _Nonnull L) {
    /* Allowlist safe standard libraries: omit debug and io completely. */
    const int allowed = LUA_GLIBK | LUA_LOADLIBK | LUA_COLIBK |
                        LUA_MATHLIBK | LUA_OSLIBK | LUA_STRLIBK |
                        LUA_TABLIBK | LUA_UTF8LIBK;
    luaL_openselectedlibs(L, allowed, 0);
}

static void np_lua_instruction_hook(lua_State * _Nonnull L, lua_Debug * _Nullable ar) {
    (void)ar;
    luaL_error(L, "Script execution aborted: instruction limit exceeded");
}

static inline void lua_enable_instruction_limit(lua_State * _Nonnull L, int max_instructions) {
    lua_sethook(L, np_lua_instruction_hook, LUA_MASKCOUNT, max_instructions);
}

static inline void lua_disable_instruction_limit(lua_State * _Nonnull L) {
    lua_sethook(L, NULL, 0, 0);
}

static inline int lua_is_lightuserdata_value(lua_State * _Nonnull L, int idx) {
    return lua_type(L, idx) == LUA_TLIGHTUSERDATA;
}

static inline int32_t lua_registry_index(void) {
    return LUA_REGISTRYINDEX;
}

static inline int32_t lua_upvalue_index(int i) {
    return lua_upvalueindex(i);
}

static inline const char * _Nullable lua_to_string(lua_State * _Nonnull L, int idx) {
    return lua_tolstring(L, idx, NULL);
}

static inline lua_Integer lua_to_integer(lua_State * _Nonnull L, int idx) {
    return lua_tointegerx(L, idx, NULL);
}

static inline void lua_pop_stack(lua_State * _Nonnull L, int n) {
    lua_settop(L, -(n) - 1);
}

static inline int lua_do_string(lua_State * _Nonnull L, const char * _Nonnull s) {
    /* Enforce text-only chunks ("t") to block malicious binary bytecode loading. */
    return (luaL_loadbufferx(L, s, strlen(s), "=script", "t") || lua_pcall(L, 0, LUA_MULTRET, 0));
}

static inline int lua_is_boolean(lua_State * _Nonnull L, int idx) {
    return (lua_type(L, idx) == LUA_TBOOLEAN);
}

static inline int lua_is_nil(lua_State * _Nonnull L, int idx) {
    return (lua_type(L, idx) == LUA_TNIL);
}

static inline int lua_is_noneornil(lua_State * _Nonnull L, int idx) {
    return (lua_type(L, idx) <= 0);
}

#ifdef __cplusplus
}
#endif

#endif /* CLuaBridge_h */
