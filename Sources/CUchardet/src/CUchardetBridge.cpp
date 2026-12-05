/*
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * GPL-3.0-or-later
 */

#include "CUchardetBridge.h"
#include "uchardet.h"

#include <algorithm>
#include <cstring>

int np_detect_encoding(const char *data, size_t len, char *out_buf, size_t out_cap) {
    if (out_buf == nullptr || out_cap == 0) {
        return -1;
    }
    out_buf[0] = '\0';
    if (data == nullptr || len == 0) {
        return 0;
    }

    uchardet_t detector = uchardet_new();
    if (detector == nullptr) {
        return -1;
    }

    constexpr size_t max_sample_bytes = 65536U;
    const size_t sample_len = std::min(len, max_sample_bytes);
    if (uchardet_handle_data(detector, data, sample_len) != 0) {
        uchardet_delete(detector);
        return -1;
    }
    uchardet_data_end(detector);

    const char *charset = uchardet_get_charset(detector);
    int result = 0;
    if (charset != nullptr && charset[0] != '\0') {
        const size_t charset_len = std::strlen(charset);
        const size_t copy_len = std::min(charset_len, out_cap - 1U);
        std::memcpy(out_buf, charset, copy_len);
        out_buf[copy_len] = '\0';
        result = 1;
    }

    uchardet_delete(detector);
    return result;
}
