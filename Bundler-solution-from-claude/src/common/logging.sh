#!/bin/bash

# Logging utilities
log_info() {
    echo "[INFO] $(date): $*" >&2
}

log_error() {
    echo "[ERROR] $(date): $*" >&2
}

log_debug() {
    if [[ "${DEBUG:-}" == "true" ]]; then
        echo "[DEBUG] $(date): $*" >&2
    fi
}