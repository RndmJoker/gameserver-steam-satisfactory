#!/bin/bash
# ============================================================
# Satisfactory – extra healthcheck hook
# Runs after the base healthcheck passes (process + port OK).
#
# Use this for game-specific health validation, e.g.:
#   - Query server status via RCON
#   - Check a specific log file for errors
#   - Validate player count or world state
#
# Exit 0 = healthy, Exit 1 = unhealthy
# ============================================================

# Satisfactory does not expose RCON or a query port.
# The base healthcheck (process + GAME_PORT) is sufficient.

exit 0
