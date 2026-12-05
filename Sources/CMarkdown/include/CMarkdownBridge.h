/*
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * GPL-3.0-or-later
 */

#ifndef CMARKDOWN_BRIDGE_H
#define CMARKDOWN_BRIDGE_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Parses GitHub-Flavored Markdown with table, strikethrough, autolink, tagfilter,
 * and tasklist extensions and renders HTML with unsafe HTML & scripts blocked.
 * Caller owns the returned buffer and must release it via np_cmark_free().
 */
char *np_cmark_render_gfm_html(const char *markdown, size_t len);
void np_cmark_free(char *ptr);

#ifdef __cplusplus
}
#endif

#endif /* CMARKDOWN_BRIDGE_H */
