#!/bin/bash
# ── Satisfactory Default Values ─────────────────────────────
# Sourced by pre-setup.sh before config processing.
# Uses the bash pattern: ${VAR:=default} so unset or empty
# vars get a safe fallback.
#
# Reference: https://satisfactory.wiki.gg/wiki/Dedicated_servers
# Inspired by: https://github.com/wolveix/satisfactory-server
# ─────────────────────────────────────────────────────────────

# ── Docker Infrastructure ───────────────────────────────────
: "${GAME_PORT:=7777}"
: "${RELIABLE_PORT:=8888}"
: "${MEM_LIMIT:=12g}"
: "${GAME_ARGS:=-unattended}"

# ── Steam Branch ────────────────────────────────────────────
# Set to "true" to use the Experimental branch
: "${STEAMBETA:=false}"
# Custom beta branch name (overrides STEAMBETA if set)
: "${STEAMBETAID:=}"
# Beta password (if required by custom branch)
: "${STEAMBETAKEY:=}"

# ── Server Engine Settings ──────────────────────────────────
# These are passed as -ini: arguments to the server binary
# and override the respective .ini file values.

# Number of rotating autosave slots
: "${AUTOSAVENUM:=5}"
# Maximum player count
: "${MAXPLAYERS:=4}"
# Maximum server tick rate
: "${MAXTICKRATE:=30}"
# Maximum objects in game world
: "${MAXOBJECTS:=2162688}"
# Client connection timeout in seconds
: "${TIMEOUT:=30}"
# Enable asset streaming
: "${SERVERSTREAMING:=true}"

# ── Server Behavior ────────────────────────────────────────
# Disable FICSMAS and other seasonal events
: "${DISABLE_SEASONAL_EVENTS:=false}"
# Autopause when no players connected
: "${AUTOPAUSE:=true}"
# Autosave when last player disconnects
: "${AUTOSAVE_ON_DISCONNECT:=true}"
# Network interface binding (:: = all IPv4+IPv6)
: "${MULTIHOME:=::}"

# ── Backup ──────────────────────────────────────────────────
# Automatically backup saves on container start
: "${AUTOBACKUP:=true}"

# ── Crash Reporting ─────────────────────────────────────────
# Upload crash reports to Coffee Stain (default: true)
: "${CRASH_REPORTING:=true}"
