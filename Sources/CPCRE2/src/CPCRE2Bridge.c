/*
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * GPL-3.0-or-later
 */

#ifndef PCRE2_CODE_UNIT_WIDTH
#define PCRE2_CODE_UNIT_WIDTH 8
#endif
#ifndef PCRE2_STATIC
#define PCRE2_STATIC 1
#endif

#include "CPCRE2Bridge.h"
#include "pcre2.h"

#include <stdlib.h>
#include <string.h>

static void np_write_error(NpPcre2Error *out_error, int code, size_t offset) {
    if (out_error == NULL) {
        return;
    }
    out_error->code = code;
    out_error->offset = offset;
    PCRE2_UCHAR buf[sizeof(out_error->message)];
    buf[0] = 0;
    (void)pcre2_get_error_message(code, buf, sizeof(buf));
    memcpy(out_error->message, buf, sizeof(buf));
    out_error->message[sizeof(out_error->message) - 1U] = '\0';
}

static pcre2_code *np_compile_pattern(
    const char *pattern,
    size_t pattern_len,
    int match_case,
    int multiline,
    NpPcre2Error *out_error
) {
    uint32_t options = PCRE2_UTF | PCRE2_UCP;
    if (!match_case) {
        options |= PCRE2_CASELESS;
    }
    if (multiline) {
        options |= PCRE2_MULTILINE;
    }

    int errcode = 0;
    PCRE2_SIZE erroffset = 0;
    const unsigned char *pat_bytes = NULL;
    memcpy(&pat_bytes, &pattern, sizeof(pat_bytes));
    pcre2_code *re = pcre2_compile(
        pat_bytes,
        (PCRE2_SIZE)pattern_len,
        options,
        &errcode,
        &erroffset,
        NULL
    );
    if (re == NULL) {
        np_write_error(out_error, errcode, (size_t)erroffset);
    }
    return re;
}

static pcre2_match_context *np_create_match_context(uint32_t match_limit, uint32_t depth_limit) {
    pcre2_match_context *ctx = pcre2_match_context_create(NULL);
    if (ctx == NULL) {
        return NULL;
    }
    if (match_limit > 0) {
        pcre2_set_match_limit(ctx, match_limit);
    }
    if (depth_limit > 0) {
        pcre2_set_depth_limit(ctx, depth_limit);
    }
    pcre2_set_heap_limit(ctx, 4096U);
    return ctx;
}

static int np_copy_match_result(pcre2_match_data *match_data, NpPcre2Match *dst) {
    const PCRE2_SIZE *ovector = pcre2_get_ovector_pointer(match_data);
    const uint32_t ovec_count = pcre2_get_ovector_count(match_data);
    if (ovector == NULL || ovec_count == 0) {
        return -1;
    }

    NpPcre2Span *groups = calloc((size_t)ovec_count, sizeof(NpPcre2Span));
    if (groups == NULL) {
        return -1;
    }

    for (uint32_t i = 0; i < ovec_count; i++) {
        const size_t base_idx = (size_t)i * (size_t)2U;
        const PCRE2_SIZE s = ovector[base_idx];
        const PCRE2_SIZE e = ovector[base_idx + 1U];
        if (s == PCRE2_UNSET || e == PCRE2_UNSET || e < s) {
            groups[i].start = 0;
            groups[i].end = 0;
            groups[i].matched = 0;
        } else {
            groups[i].start = (size_t)s;
            groups[i].end = (size_t)e;
            groups[i].matched = 1;
        }
    }

    dst->start = groups[0].start;
    dst->end = groups[0].end;
    dst->group_count = ovec_count;
    dst->groups = groups;
    return 0;
}

static size_t np_advance_utf8_char(const char *subject, size_t subject_len, size_t offset) {
    if (offset >= subject_len) {
        return subject_len + 1U;
    }
    size_t next = offset + 1U;
    while (next < subject_len && (((unsigned char)subject[next] & 0xC0U) == 0x80U)) {
        next++;
    }
    return next;
}

void np_pcre2_match_free(NpPcre2Match *match) {
    if (match == NULL) {
        return;
    }
    free(match->groups);
    match->groups = NULL;
    match->group_count = 0;
    match->start = 0;
    match->end = 0;
}

void np_pcre2_matches_free(NpPcre2Match *matches, size_t count) {
    if (matches == NULL) {
        return;
    }
    for (size_t i = 0; i < count; i++) {
        free(matches[i].groups);
        matches[i].groups = NULL;
    }
    free(matches);
}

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
) {
    if (out_match == NULL || pattern == NULL || (subject == NULL && subject_len > 0)) {
        np_write_error(out_error, PCRE2_ERROR_NULL, 0);
        return -1;
    }
    memset(out_match, 0, sizeof(*out_match));
    if (start_offset > subject_len) {
        return 0;
    }

    pcre2_code *re = np_compile_pattern(pattern, pattern_len, match_case, multiline, out_error);
    if (re == NULL) {
        return -1;
    }

    pcre2_match_data *match_data = pcre2_match_data_create_from_pattern(re, NULL);
    pcre2_match_context *mcontext = np_create_match_context(match_limit, depth_limit);
    if (match_data == NULL || mcontext == NULL) {
        pcre2_match_data_free(match_data);
        pcre2_match_context_free(mcontext);
        pcre2_code_free(re);
        np_write_error(out_error, PCRE2_ERROR_NOMEMORY, 0);
        return -1;
    }

    const char *safe_subject = subject != NULL ? subject : "";
    const unsigned char *sub_bytes = NULL;
    memcpy(&sub_bytes, &safe_subject, sizeof(sub_bytes));
    const int rc = pcre2_match(
        re,
        sub_bytes,
        (PCRE2_SIZE)subject_len,
        (PCRE2_SIZE)start_offset,
        0,
        match_data,
        mcontext
    );

    int status = 0;
    if (rc >= 0) {
        if (np_copy_match_result(match_data, out_match) != 0) {
            np_write_error(out_error, PCRE2_ERROR_NOMEMORY, 0);
            status = -1;
        } else {
            status = 1;
        }
    } else if (rc == PCRE2_ERROR_NOMATCH) {
        status = 0;
    } else {
        np_write_error(out_error, rc, start_offset);
        status = -1;
    }

    pcre2_match_data_free(match_data);
    pcre2_match_context_free(mcontext);
    pcre2_code_free(re);
    return status;
}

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
) {
    if (out_matches == NULL || out_count == NULL || pattern == NULL || (subject == NULL && subject_len > 0)) {
        np_write_error(out_error, PCRE2_ERROR_NULL, 0);
        return -1;
    }
    *out_matches = NULL;
    *out_count = 0;

    pcre2_code *re = np_compile_pattern(pattern, pattern_len, match_case, multiline, out_error);
    if (re == NULL) {
        return -1;
    }

    pcre2_match_data *match_data = pcre2_match_data_create_from_pattern(re, NULL);
    pcre2_match_context *mcontext = np_create_match_context(match_limit, depth_limit);
    if (match_data == NULL || mcontext == NULL) {
        pcre2_match_data_free(match_data);
        pcre2_match_context_free(mcontext);
        pcre2_code_free(re);
        np_write_error(out_error, PCRE2_ERROR_NOMEMORY, 0);
        return -1;
    }

    const size_t effective_limit = max_matches > 0 ? max_matches : 100000U;
    size_t capacity = 16U;
    size_t count = 0;
    NpPcre2Match *items = calloc(capacity, sizeof(NpPcre2Match));
    if (items == NULL) {
        pcre2_match_data_free(match_data);
        pcre2_match_context_free(mcontext);
        pcre2_code_free(re);
        np_write_error(out_error, PCRE2_ERROR_NOMEMORY, 0);
        return -1;
    }

    const char *safe_subject = subject != NULL ? subject : "";
    const unsigned char *sub_bytes = NULL;
    memcpy(&sub_bytes, &safe_subject, sizeof(sub_bytes));
    size_t offset = 0;
    uint32_t extra_options = 0;
    size_t iterations = 0;
    const size_t max_iterations = 250000U;

    while (offset <= subject_len && count < effective_limit && iterations < max_iterations) {
        iterations++;
        const int rc = pcre2_match(
            re,
            sub_bytes,
            (PCRE2_SIZE)subject_len,
            (PCRE2_SIZE)offset,
            extra_options,
            match_data,
            mcontext
        );

        if (rc == PCRE2_ERROR_NOMATCH) {
            if (extra_options == 0) {
                break;
            }
            offset = np_advance_utf8_char(safe_subject, subject_len, offset);
            extra_options = 0;
            continue;
        }

        if (rc < 0) {
            np_write_error(out_error, rc, offset);
            np_pcre2_matches_free(items, count);
            pcre2_match_data_free(match_data);
            pcre2_match_context_free(mcontext);
            pcre2_code_free(re);
            return -1;
        }

        if (count == capacity) {
            if (capacity > SIZE_MAX / 2U) {
                np_write_error(out_error, PCRE2_ERROR_NOMEMORY, offset);
                np_pcre2_matches_free(items, count);
                pcre2_match_data_free(match_data);
                pcre2_match_context_free(mcontext);
                pcre2_code_free(re);
                return -1;
            }
            const size_t new_capacity = capacity * 2U;
            if (new_capacity > SIZE_MAX / sizeof(NpPcre2Match)) {
                np_write_error(out_error, PCRE2_ERROR_NOMEMORY, offset);
                np_pcre2_matches_free(items, count);
                pcre2_match_data_free(match_data);
                pcre2_match_context_free(mcontext);
                pcre2_code_free(re);
                return -1;
            }
            NpPcre2Match *grown = realloc(items, new_capacity * sizeof(NpPcre2Match));
            if (grown == NULL) {
                np_write_error(out_error, PCRE2_ERROR_NOMEMORY, offset);
                np_pcre2_matches_free(items, count);
                pcre2_match_data_free(match_data);
                pcre2_match_context_free(mcontext);
                pcre2_code_free(re);
                return -1;
            }
            items = grown;
            capacity = new_capacity;
        }

        if (np_copy_match_result(match_data, &items[count]) != 0) {
            np_write_error(out_error, PCRE2_ERROR_NOMEMORY, offset);
            np_pcre2_matches_free(items, count);
            pcre2_match_data_free(match_data);
            pcre2_match_context_free(mcontext);
            pcre2_code_free(re);
            return -1;
        }

        const size_t match_start = items[count].start;
        const size_t match_end = items[count].end;
        count++;

        if (match_end == match_start) {
            if (match_end >= subject_len) {
                break;
            }
            offset = match_end;
            extra_options = PCRE2_NOTEMPTY_ATSTART | PCRE2_ANCHORED;
        } else {
            offset = match_end;
            extra_options = 0;
        }
    }

    pcre2_match_data_free(match_data);
    pcre2_match_context_free(mcontext);
    pcre2_code_free(re);

    *out_matches = items;
    *out_count = count;
    return 0;
}
