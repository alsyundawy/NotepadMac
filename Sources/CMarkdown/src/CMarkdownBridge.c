/*
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * GPL-3.0-or-later
 */

#ifndef CMARK_GFM_STATIC_DEFINE
#define CMARK_GFM_STATIC_DEFINE 1
#endif
#ifndef CMARK_GFM_EXTENSIONS_STATIC_DEFINE
#define CMARK_GFM_EXTENSIONS_STATIC_DEFINE 1
#endif

#include "CMarkdownBridge.h"
#include "cmark-gfm.h"
#include "cmark-gfm-core-extensions.h"

#include <stdlib.h>

static void np_attach_ext(cmark_parser *parser, const char *name) {
    cmark_syntax_extension *ext = cmark_find_syntax_extension(name);
    if (ext != NULL) {
        cmark_parser_attach_syntax_extension(parser, ext);
    }
}

char *np_cmark_render_gfm_html(const char *markdown, size_t len) {
    if (markdown == NULL) {
        return NULL;
    }

    cmark_gfm_core_extensions_ensure_registered();

    const int options = CMARK_OPT_DEFAULT | CMARK_OPT_VALIDATE_UTF8;
    cmark_parser *parser = cmark_parser_new(options);
    if (parser == NULL) {
        return NULL;
    }

    np_attach_ext(parser, "table");
    np_attach_ext(parser, "strikethrough");
    np_attach_ext(parser, "autolink");
    np_attach_ext(parser, "tagfilter");
    np_attach_ext(parser, "tasklist");

    cmark_parser_feed(parser, markdown, len);
    cmark_node *const doc = cmark_parser_finish(parser);
    if (doc == NULL) {
        cmark_parser_free(parser);
        return NULL;
    }

    char *html = cmark_render_html(doc, options, cmark_parser_get_syntax_extensions(parser));
    cmark_node_free(doc);
    cmark_parser_free(parser);
    return html;
}

void np_cmark_free(char *ptr) {
    free(ptr);
}
