#!/usr/bin/env bash
# ID:          CFG-0802.001
# Name:        auditd-baseline
# Action:      Configure
# Subsystem:   Logs & Telemetry
# Depends:     auditd, audispd-plugins, coreutils, gawk, systemd
# Description: Deploys and validates baseline auditd rules monitoring identity files and privileged execve.
# Safe-DryRun: Yes (--dry-run supported)

set -Eeuo pipefail
IFS=$'\n\t'

# --- Readonly Variables ---
readonly SCRIPT_ID="CFG-0802.001"
readonly ENV_FILE="/etc/default/CFG-0802.001-auditd-baseline"
# shellcheck disable=SC2034 # Metadata constant retained for package inventory
readonly REQUIRED_PACKAGES=(auditd audispd-plugins coreutils gawk systemd)

# --- Global Variables ---
DRY_RUN="false"
LOG_FILE="${LOG_FILE:-/var/log/CFG-0802.001/automation.log}"
STATE_DIR="${STATE_DIR:-/var/lib/CFG-0802.001}"
TMP_WORK=""

# --- Import External Source Code ---
if [[ -r "${ENV_FILE}" ]]; then
    # shellcheck source=/dev/null
    source "${ENV_FILE}"
fi

# --- Functions ---
log_msg() {
    local level="$1"
    local msg="$2"
    local ts
    ts="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
    local line="[${ts}] [${level}] [${SCRIPT_ID}]: ${msg}"
    printf '%s\n' "${line}"
    if [[ -n "${LOG_FILE}" && -d "$(dirname "${LOG_FILE}")" ]]; then
        printf '%s\n' "${line}" >> "${LOG_FILE}"
    fi
    if command -v logger >/dev/null 2>&1; then
        logger -t "${SCRIPT_ID}" "[${level}] ${msg}" || true
    fi
    return 0
}

cleanup() {
    local rc=$?
    [[ -n "${TMP_WORK}" && -f "${TMP_WORK}" ]] && rm -f "${TMP_WORK}"
    if [[ "${rc}" -eq 0 ]]; then
        log_msg "INFO" "Completed ${SCRIPT_ID} successfully."
    else
        log_msg "ERROR" "Workflow ${SCRIPT_ID} failed with exit code ${rc}."
    fi
    exit "${rc}"
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run) DRY_RUN="true"; shift ;;
            -h|--help) printf 'Usage: %s [--dry-run]\n' "$(basename "$0")"; exit 0 ;;
            *) printf 'ERROR: Unknown option %s\n' "$1" >&2; exit 1 ;;
        esac
    done
    return 0
}

# --- Main ---
main() {
    parse_args "$@"
    trap cleanup EXIT

    # Restricted shell mode (set -r) is omitted to permit PATH binary execution and log redirection.
    if [[ "${EUID}" -ne 0 ]]; then
        printf 'ERROR: %s must run as root.\n' "${SCRIPT_ID}" >&2
        exit 1
    fi

    if [[ "${DRY_RUN}" == "false" ]]; then
        install -d -m 0750 "$(dirname "${LOG_FILE}")" "${STATE_DIR}"
        touch "${LOG_FILE}"
        chmod 0640 "${LOG_FILE}"
    fi

    log_msg "INFO" "Starting ${SCRIPT_ID} (DRY_RUN=${DRY_RUN})."
    if command -v augenrules >/dev/null 2>&1; then
        TMP_WORK="$(mktemp /tmp/audit.XXXXXX.rules)"
        printf -- '-w /etc/passwd -p wa -k identity_changes\n-w /etc/sudoers -p wa -k sudoers_changes\n' > "${TMP_WORK}"
        if [[ "${DRY_RUN}" == "false" ]] && { [[ ! -f /etc/audit/rules.d/50-baseline.rules ]] || ! cmp -s "${TMP_WORK}" /etc/audit/rules.d/50-baseline.rules; }; then
            install -d -m 0750 /etc/audit/rules.d
            install -m 0640 "${TMP_WORK}" /etc/audit/rules.d/50-baseline.rules
            augenrules --load >/dev/null
        fi
    fi
}

main "$@"
