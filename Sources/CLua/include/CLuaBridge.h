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

#include <stdlib.h>
#include <string.h>

typedef struct {
    size_t used;
    size_t limit;
} NpLuaAllocState;

static void * _Nullable np_lua_alloc(
    void * _Nullable ud,
    void * _Nullable ptr,
    size_t osize,
    size_t nsize
) {
    NpLuaAllocState *state = (NpLuaAllocState *)ud;
    const size_t old_size = (ptr == NULL) ? 0U : osize;

    if (nsize == 0U) {
        free(ptr);
        if (state != NULL) {
            state->used = (state->used >= old_size) ? (state->used - old_size) : 0U;
        }
        return NULL;
    }

    if (state != NULL && nsize > old_size) {
        const size_t delta = nsize - old_size;
        if (delta > state->limit || state->used > state->limit - delta) {
            return NULL;
        }
    }

    void *next = realloc(ptr, nsize);
    if (next == NULL) {
        return NULL;
    }

    if (state != NULL) {
        if (nsize >= old_size) {
            state->used += (nsize - old_size);
        } else {
            const size_t freed = old_size - nsize;
            state->used = (state->used >= freed) ? (state->used - freed) : 0U;
        }
    }
    return next;
}

static inline lua_State * _Nullable lua_new_sandbox_state(size_t max_bytes) {
    NpLuaAllocState *state = (NpLuaAllocState *)malloc(sizeof(NpLuaAllocState));
    if (state == NULL) {
        return NULL;
    }
    state->used = 0U;
    state->limit = max_bytes;
    lua_State *L = lua_newstate(np_lua_alloc, state, luaL_makeseed(NULL));
    if (L == NULL) {
        free(state);
        return NULL;
    }
    return L;
}

static inline void lua_close_sandbox_state(lua_State * _Nullable L) {
    if (L == NULL) {
        return;
    }
    void *ud = NULL;
    (void)lua_getallocf(L, &ud);
    lua_close(L);
    free(ud);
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

static inline int32_t lua_upvalue_index(int i) {
    return lua_upvalueindex(i);
}

static inline const char * _Nullable lua_to_string(lua_State * _Nonnull L, int idx) {
    return lua_tolstring(L, idx, NULL);
}

static inline lua_Integer lua_to_integer(lua_State * _Nonnull L, int idx) {
    return lua_tointegerx(L, idx, NULL);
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

#ifdef __cplusplus
}
#endif

#endif /* CLuaBridge_h */
