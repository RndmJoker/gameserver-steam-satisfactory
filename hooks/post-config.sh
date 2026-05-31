#!/bin/bash
# ============================================================
# Satisfactory – post-config hook
# Runs after envsubst has processed config templates.
#
# Creates directory structure and automatic backup of saves.
# Symlinks /saved, /backups, /logs to serverdata for easy
# volume access.
#
# Inspired by: https://github.com/wolveix/satisfactory-server
# ============================================================

SERVER_DIR="${STEAM_INSTALL_DIR:-/home/steam/serverdata}"
GAME_SAVED="${SERVER_DIR}/FactoryGame/Saved"
CONFIG_DIR="${GAME_SAVED}/Config/LinuxServer"
SAVE_DIR="${GAME_SAVED}/SaveGames"
LOG_DIR="${GAME_SAVED}/Logs"
BACKUP_DIR="${SERVER_DIR}/backups"

log "Preparing Satisfactory directories..."

# ── Create base directories ─────────────────────────────────
mkdir -p "${CONFIG_DIR}"
mkdir -p "${SAVE_DIR}"
mkdir -p "${LOG_DIR}"
mkdir -p "${BACKUP_DIR}"

log "Satisfactory directories ready."
log "  Saves:   ${SAVE_DIR}/"
log "  Config:  ${CONFIG_DIR}/"
log "  Logs:    ${LOG_DIR}/"
log "  Backups: ${BACKUP_DIR}/"

# ── Automatic Backup ────────────────────────────────────────
# Copy existing saves to backup directory before server starts.
# This protects against corruption or accidental data loss.
if [ "${AUTOBACKUP}" = "true" ]; then
    if [ -d "${SAVE_DIR}/server" ] && [ "$(ls -A "${SAVE_DIR}/server" 2>/dev/null)" ]; then
        BACKUP_NAME="backup_$(date +%Y%m%d_%H%M%S)"
        BACKUP_TARGET="${BACKUP_DIR}/${BACKUP_NAME}"
        log "Creating automatic backup: ${BACKUP_NAME}"
        mkdir -p "${BACKUP_TARGET}"
        cp -r "${SAVE_DIR}/server/." "${BACKUP_TARGET}/" 2>/dev/null || true

        # Keep only the last 5 backups to save disk space
        BACKUP_COUNT=$(ls -1d "${BACKUP_DIR}"/backup_* 2>/dev/null | wc -l)
        if [ "${BACKUP_COUNT}" -gt 5 ]; then
            REMOVE_COUNT=$((BACKUP_COUNT - 5))
            ls -1d "${BACKUP_DIR}"/backup_* 2>/dev/null | head -n "${REMOVE_COUNT}" | while read -r old_backup; do
                log "Removing old backup: $(basename "${old_backup}")"
                rm -rf "${old_backup}"
            done
        fi

        log "Backup complete. ${BACKUP_COUNT} backup(s) stored."
    else
        log "No existing saves found, skipping backup."
    fi
else
    log "Automatic backup disabled (AUTOBACKUP=false)."
fi
