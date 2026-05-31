#!/bin/bash
# ============================================================
# Satisfactory – pre-setup hook
# Loads defaults, handles Steam beta branch selection,
# and builds GAME_ARGS from environment variables.
#
# Inspired by: https://github.com/wolveix/satisfactory-server
# ============================================================

log "Loading Satisfactory default configuration..."
source /opt/game-hooks/defaults.sh
log "Defaults loaded. User overrides from .env applied."

# ── Steam Beta Branch ───────────────────────────────────────
# The base entrypoint uses STEAM_BETA_BRANCH if set.
if [ -n "${STEAMBETAID}" ]; then
    export STEAM_BETA_BRANCH="${STEAMBETAID}"
    log "Using custom beta branch: ${STEAMBETAID}"
    if [ -n "${STEAMBETAKEY}" ]; then
        export STEAM_BETA_PASSWORD="${STEAMBETAKEY}"
        log "Beta password provided."
    fi
elif [ "${STEAMBETA}" = "true" ]; then
    export STEAM_BETA_BRANCH="experimental"
    log "Using Experimental branch."
else
    log "Using Stable (public) branch."
fi

# ── Build GAME_ARGS from environment ────────────────────────
ARGS="-unattended"

# Port configuration
ARGS="${ARGS} -Port=${GAME_PORT}"
ARGS="${ARGS} -ReliablePort=${RELIABLE_PORT}"
ARGS="${ARGS} -ExternalReliablePort=${RELIABLE_PORT}"

# Multihome (network interface binding)
if [ -n "${MULTIHOME}" ] && [ "${MULTIHOME}" != "::" ]; then
    ARGS="${ARGS} -multihome=${MULTIHOME}"
    log "Multihome set to: ${MULTIHOME}"
elif [ "${MULTIHOME}" = "::" ]; then
    ARGS="${ARGS} -multihome=::"
    log "Multihome accepts IPv4 and IPv6 connections."
fi

# Disable seasonal events
if [ "${DISABLE_SEASONAL_EVENTS}" = "true" ]; then
    ARGS="${ARGS} -DisableSeasonalEvents"
    log "Seasonal events disabled."
fi

# ── Engine.ini overrides (via -ini: syntax) ─────────────────
# Autosave slots
ARGS="${ARGS} -ini:Engine:[/Script/FactoryGame.FGSaveSession]:mNumRotatingAutosaves=${AUTOSAVENUM}"

# Object limit
ARGS="${ARGS} -ini:Engine:[/Script/Engine.GarbageCollectionSettings]:gc.MaxObjectsInEditor=${MAXOBJECTS}"

# Tick rate (all three sections must be set for a complete override)
# Reference: https://satisfactory.wiki.gg/wiki/Dedicated_servers/Configuration_files
ARGS="${ARGS} -ini:Engine:[/Script/OnlineSubsystemUtils.IpNetDriver]:LanServerMaxTickRate=${MAXTICKRATE}"
ARGS="${ARGS} -ini:Engine:[/Script/OnlineSubsystemUtils.IpNetDriver]:NetServerMaxTickRate=${MAXTICKRATE}"
ARGS="${ARGS} -ini:Engine:[/Script/SocketSubsystemEpic.EpicNetDriver]:LanServerMaxTickRate=${MAXTICKRATE}"
ARGS="${ARGS} -ini:Engine:[/Script/SocketSubsystemEpic.EpicNetDriver]:NetServerMaxTickRate=${MAXTICKRATE}"
ARGS="${ARGS} -ini:Engine:[/Script/Engine.Engine]:NetClientTicksPerSecond=${MAXTICKRATE}"

# Connection timeout
ARGS="${ARGS} -ini:Engine:[/Script/OnlineSubsystemUtils.IpNetDriver]:ConnectionTimeout=${TIMEOUT}"
ARGS="${ARGS} -ini:Engine:[/Script/OnlineSubsystemUtils.IpNetDriver]:InitialConnectTimeout=${TIMEOUT}"

# Server streaming
if [ "${SERVERSTREAMING}" = "true" ]; then
    STREAMING_VAL="1"
else
    STREAMING_VAL="0"
fi
ARGS="${ARGS} -ini:Engine:[ConsoleVariables]:wp.Runtime.EnableServerStreaming=${STREAMING_VAL}"

# ── Game.ini overrides ──────────────────────────────────────
ARGS="${ARGS} -ini:Game:[/Script/Engine.GameSession]:ConnectionTimeout=${TIMEOUT}"
ARGS="${ARGS} -ini:Game:[/Script/Engine.GameSession]:InitialConnectTimeout=${TIMEOUT}"
ARGS="${ARGS} -ini:Game:[/Script/Engine.GameSession]:MaxPlayers=${MAXPLAYERS}"

# ── GameUserSettings.ini overrides ──────────────────────────
ARGS="${ARGS} -ini:GameUserSettings:[/Script/Engine.GameSession]:MaxPlayers=${MAXPLAYERS}"

# ── Server subsystem overrides ──────────────────────────────
if [ "${AUTOPAUSE}" = "false" ]; then
    ARGS="${ARGS} -ini:Engine:[/Script/FactoryGame.FGServerSubsystem]:mAutoPause=False"
fi

if [ "${AUTOSAVE_ON_DISCONNECT}" = "false" ]; then
    ARGS="${ARGS} -ini:Engine:[/Script/FactoryGame.FGServerSubsystem]:mAutoSaveOnDisconnect=False"
fi

# ── Crash reporting ─────────────────────────────────────────
if [ "${CRASH_REPORTING}" = "false" ]; then
    ARGS="${ARGS} -ini:Engine:[CrashReportClient]:bImplicitSend=False"
    log "Crash reporting disabled."
fi

export GAME_ARGS="${ARGS}"

log "Satisfactory pre-setup complete."
log "  Game Port:     ${GAME_PORT}"
log "  Reliable Port: ${RELIABLE_PORT}"
log "  Max Players:   ${MAXPLAYERS}"
log "  Max Tick Rate: ${MAXTICKRATE}"
log "  Autosave Slots: ${AUTOSAVENUM}"
log "  Timeout:       ${TIMEOUT}s"
