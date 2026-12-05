/*
 * This file is part of NotepadMac.
 *
 * Copyright 2025-2026 Harry Dertin Sutisna Alsyundawy <alsyundawy@gmail.com>
 * GPL-3.0-or-later
 */

#ifndef CUCHARDET_BRIDGE_H
#define CUCHARDET_BRIDGE_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Detects character encoding of a byte buffer using bundled uchardet.
 * Returns 1 when a charset name was written to out_buf, 0 when undetected,
 * or -1 on invalid arguments or internal failure.
 */
int np_detect_encoding(const char *data, size_t len, char *out_buf, size_t out_cap);

#ifdef __cplusplus
}
#endif

#endif /* CUCHARDET_BRIDGE_H */
