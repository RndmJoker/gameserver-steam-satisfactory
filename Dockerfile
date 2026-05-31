# ============================================================
# Satisfactory Dedicated Server
# Built on steam-server-base (Native Linux)
# ============================================================

FROM steam-server-base:wine-11.0

# ── Game Configuration ──────────────────────────────────────
ENV STEAM_APP_ID=1690800 \
    STEAM_PLATFORM=linux \
    GAME_BINARY="FactoryServer.sh" \
    GAME_PORT=7777

# ── Game Arguments (override via docker-compose or .env) ────
ENV GAME_ARGS=""

# ── Install game-specific hooks ─────────────────────────────
COPY hooks/ /opt/game-hooks/
RUN chmod +x /opt/game-hooks/*.sh 2>/dev/null || true

# ── Config templates (none – Satisfactory self-configures) ──
COPY config/ /home/steam/serverconfig/

# ── Expose ports ────────────────────────────────────────────
# Game port (UDP + TCP)
EXPOSE 7777/udp
EXPOSE 7777/tcp
# Reliable messaging port (TCP only, since Patch 1.1.0.0)
EXPOSE 8888/tcp
