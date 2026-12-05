/*
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * GPL-3.0-or-later
 */

#ifndef CPCRE2_BRIDGE_H
#define CPCRE2_BRIDGE_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct NpPcre2Span {
    size_t start;
    size_t end;
    int matched;
} NpPcre2Span;

typedef struct NpPcre2Match {
    size_t start;
    size_t end;
    uint32_t group_count;
    NpPcre2Span *groups;
} NpPcre2Match;

typedef struct NpPcre2Error {
    int code;
    size_t offset;
    char message[256];
} NpPcre2Error;

int np_pcre2_find_first(
    const char *pattern,
    size_t pattern_len,
    const char *subject,
    size_t subject_len,
    size_t start_offset,
    int match_case,
    int multiline,
    uint32_t match_limit,
    uint32_t depth_limit,
    NpPcre2Match *out_match,
    NpPcre2Error *out_error
);

int np_pcre2_find_all(
    const char *pattern,
    size_t pattern_len,
    const char *subject,
    size_t subject_len,
    int match_case,
    int multiline,
    uint32_t match_limit,
    uint32_t depth_limit,
    size_t max_matches,
    NpPcre2Match **out_matches,
    size_t *out_count,
    NpPcre2Error *out_error
);

void np_pcre2_match_free(NpPcre2Match *match);
void np_pcre2_matches_free(NpPcre2Match *matches, size_t count);

#ifdef __cplusplus
}
#endif

#endif /* CPCRE2_BRIDGE_H */
