# Satisfactory Dedicated Server (Docker)

A fully dockerized Satisfactory dedicated server that automatically downloads,
installs, updates, and configures itself on every start. Just run it.

- Platform: **Native Linux** -- no Wine needed
- Steam App ID: `1690800`
- Game Version: automatically updated via SteamCMD
- Engine: Unreal Engine (headless)
- Auto-backup on every start (keeps last 5)

---

## Setup Methods

There are two ways to deploy this server:

1. **[Pre-built Image (recommended)](#method-1-pre-built-image-recommended)** -- Pull the ready-to-use image and start. No build needed.
2. **[Build from Source](#method-2-build-from-source)** -- Clone the repository and build the image yourself.

---

## Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| CPU | 4 cores (high single-thread) | 6+ cores |
| RAM | 8 GB | 12-16 GB |
| Disk | 10 GB free | 20 GB free |
| OS | Any Linux with Docker | Debian / Ubuntu |
| Docker | Docker Engine 24+ | latest stable |

### Install Docker (if not already installed)

```bash
curl -fsSL https://get.docker.com | sh
```

---

## Method 1: Pre-built Image (recommended)

No cloning, no building. Just create a compose file and start.

### 1. Create a directory

```bash
mkdir satisfactory-server && cd satisfactory-server
```

### 2. Create docker-compose.yml

Create a file called `docker-compose.yml` with the following content:

```yaml
services:
  satisfactory:
    image: rndmjoker/gameserver-steam-satisfactory:latest
    container_name: satisfactory-server
    restart: unless-stopped
    security_opt:
      - seccomp=unconfined
    network_mode: host
    mem_limit: 12g
    volumes:
      - serverdata:/home/steam/serverdata
      - serverconfig:/home/steam/serverconfig
    environment:
      - GAME_PORT=7777
      - RELIABLE_PORT=8888
      - MAXPLAYERS=4
      - AUTOPAUSE=true
      - AUTOBACKUP=true

volumes:
  serverdata:
  serverconfig:
```

This is a minimal example. For the **complete list of all settings**
(tick rate, autosave slots, beta branch, etc.), see the full
[docker-compose.yml](docker-compose.yml) in this repository.

### 3. Start the server

```bash
docker compose up -d
docker compose logs -f
```

This will:
1. Pull the image from the registry
2. Download the game server via SteamCMD (~3 GB, first time only)
3. Start the dedicated server

Wait until you see `Server started (PID: ...)`. The server needs
1-2 more minutes to fully initialize.

Press `Ctrl+C` to stop watching (the server keeps running).

### Alternative: docker run (without Compose)

```bash
docker run -d \
  --name satisfactory-server \
  --restart unless-stopped \
  --network host \
  --memory 12g \
  --security-opt seccomp=unconfined \
  -e GAME_PORT=7777 \
  -e RELIABLE_PORT=8888 \
  -e MAXPLAYERS=4 \
  -e AUTOPAUSE=true \
  -e AUTOBACKUP=true \
  -v serverdata:/home/steam/serverdata \
  -v serverconfig:/home/steam/serverconfig \
  rndmjoker/gameserver-steam-satisfactory:latest
```

---

## Method 2: Build from Source

Clone the full repository and build the Docker image yourself.

### 1. Clone the repository

```bash
git clone https://github.com/RndmJoker/gameserver-steam-satisfactory.git steam-satisfactory
cd steam-satisfactory
```

### 2. Create your configuration

```bash
cp .env.example .env
nano .env
```

See [.env.example](.env.example) for the full list of available settings.

### 3. Build and start

```bash
docker compose up -d --build
```

---

## First-Time Setup: Claiming the Server

Satisfactory requires an **in-game claiming process** on first connect:

1. Wait until the server is fully initialized (check logs)
2. Open Satisfactory on your PC
3. Go to **Server Manager** in the main menu
4. Click **Add Server** and enter your server IP and port (default: 7777)
5. Click **Claim Server** and set an **Admin Password**
6. Create a new game or upload a save file
7. Done -- the server is now yours

Server name, join password, and admin password are all set through the
**Server Manager** in-game.

---

## Network

The server runs in **host network mode** for best compatibility.

**Ports (since Patch 1.1.0.0):**

| Port | Protocol | Description |
|------|----------|-------------|
| `7777` | UDP + TCP | Game port |
| `8888` | TCP | Reliable messaging port |

Ports 15000 and 15777 are **no longer used** since Patch 1.0.

Make sure ports `7777` (UDP+TCP) and `8888` (TCP) are open in your
external firewall. Port redirection is NOT supported for the game port --
external and internal port numbers must match.

---

## Experimental Branch

To run the Experimental version of the game, set `STEAMBETA=true`:

```yaml
    environment:
      - STEAMBETA=true
```

For custom beta branches:

```yaml
    environment:
      - STEAMBETAID=mybranch
      - STEAMBETAKEY=mypassword
```

---

## Platform: Why Native Linux?

Satisfactory provides a native Linux dedicated server binary (`FactoryServer.sh`).
No Wine, no compatibility layers, no extra overhead. This means better
performance, lower memory usage, and simpler setup compared to Windows-via-Wine
solutions.

---

## Configuration

### Startup-Level Settings (Environment Variables)

These settings control server behavior and are passed as engine-level
overrides on startup. Change them in your `docker-compose.yml`:

#### Server Engine

| Variable | Default | Description |
|----------|---------|-------------|
| `GAME_PORT` | `7777` | Game port (UDP + TCP) |
| `RELIABLE_PORT` | `8888` | Reliable messaging port (TCP) |
| `MAXPLAYERS` | `4` | Maximum concurrent players |
| `AUTOSAVENUM` | `5` | Number of rotating autosave slots |
| `MAXTICKRATE` | `30` | Maximum server tick rate |
| `MAXOBJECTS` | `2162688` | Maximum objects in game world |
| `TIMEOUT` | `30` | Client connection timeout (seconds) |
| `SERVERSTREAMING` | `true` | Enable asset streaming |

#### Server Behavior

| Variable | Default | Description |
|----------|---------|-------------|
| `AUTOPAUSE` | `true` | Pause server when no players connected |
| `AUTOSAVE_ON_DISCONNECT` | `true` | Save when last player disconnects |
| `DISABLE_SEASONAL_EVENTS` | `false` | Disable FICSMAS and other events |
| `MULTIHOME` | `::` | Network binding (:: = all IPv4+IPv6) |

#### Steam Branch

| Variable | Default | Description |
|----------|---------|-------------|
| `STEAMBETA` | `false` | Use Experimental branch |
| `STEAMBETAID` | *(empty)* | Custom beta branch name |
| `STEAMBETAKEY` | *(empty)* | Beta branch password |

#### Backup and Diagnostics

| Variable | Default | Description |
|----------|---------|-------------|
| `AUTOBACKUP` | `true` | Auto-backup saves on container start |
| `CRASH_REPORTING` | `true` | Upload crash reports to Coffee Stain |

Backups are stored in `/home/steam/serverdata/backups/` and rotated
automatically (last 5 kept).

### In-Game Settings (Server Manager)

These settings are configured **in-game** and cannot be set via env vars:

- Server Name
- Player Join Password
- Admin Password
- Session Name

---

## Volumes

| Volume | Container Path | Contents |
|--------|---------------|----------|
| `serverdata` | `/home/steam/serverdata` | Game files, saves, backups, logs |
| `serverconfig` | `/home/steam/serverconfig` | Config templates |

### Important Directories inside serverdata

| Path | Contents |
|------|----------|
| `FactoryGame/Saved/SaveGames/` | World saves |
| `FactoryGame/Saved/Config/LinuxServer/` | Server config files (.ini) |
| `FactoryGame/Saved/Logs/` | Game logs |
| `backups/` | Automatic save backups (timestamped) |

### Optional: Bind-Mount Specific Directories

If you want direct host access to saves, logs, or backups, you can
bind-mount them individually:

```yaml
    volumes:
      - serverdata:/home/steam/serverdata
      - serverconfig:/home/steam/serverconfig
      - ./saves:/home/steam/serverdata/FactoryGame/Saved/SaveGames
      - ./logs:/home/steam/serverdata/FactoryGame/Saved/Logs
      - ./backups:/home/steam/serverdata/backups
```

### Backup Saves Manually

```bash
docker cp satisfactory-server:/home/steam/serverdata/FactoryGame/Saved ./satisfactory-backup-$(date +%Y%m%d)
```

---

## Server Management

```bash
# View live logs
docker compose logs -f

# Restart (updates game + applies config changes)
docker compose restart

# Stop
docker compose down

# Skip update for faster restart
# Set SKIP_STEAM_UPDATE=true in environment, then:
docker compose restart
```

---

## Troubleshooting

### First start takes a long time

Normal. SteamCMD downloads ~3 GB on first start. Check progress with
`docker compose logs -f`.

### Players cannot connect

1. Server running? `docker ps | grep satisfactory`
2. Ports listening? `ss -tulnp | grep -E '7777|8888'`
3. Ports `7777` (UDP+TCP) and `8888` (TCP) open in firewall?
4. Port numbers match? (no port redirection supported!)
5. Server fully initialized? Wait 1-2 minutes after "Server started"

### "SDL Priority Manager" warnings

Informational messages about power management. Safe to ignore.

### "steamclient.so" error

Known SteamCMD warning, does not affect server operation.

### View game logs

```bash
docker exec satisfactory-server cat /home/steam/serverdata/FactoryGame/Saved/Logs/FactoryGame.log | tail -50
```

---

## Architecture

Built on the [steam-server-base](https://github.com/RndmJoker/gameserver-steam-basic)
framework:

- Automatic SteamCMD game updates on every container start
- Hook-based entrypoint for game-specific logic
- Intelligent healthcheck (detects update vs. running phase)
- SteamCMD retry logic (3 attempts)

### How the config system works

1. [hooks/defaults.sh](hooks/defaults.sh) -- default values for ALL parameters
2. Your environment variables override what you change
3. [hooks/pre-setup.sh](hooks/pre-setup.sh) -- builds `GAME_ARGS` with `-ini:` overrides
4. [hooks/post-config.sh](hooks/post-config.sh) -- creates directories + auto-backup
5. In-game Server Manager handles server name, password, gameplay settings

---

## Links

- GitHub: [github.com/RndmJoker/gameserver-steam-satisfactory](https://github.com/RndmJoker/gameserver-steam-satisfactory)
- Docker Hub: [hub.docker.com/r/rndmjoker/gameserver-steam-satisfactory](https://hub.docker.com/r/rndmjoker/gameserver-steam-satisfactory)
- Official Wiki: [satisfactory.wiki.gg/wiki/Dedicated_servers](https://satisfactory.wiki.gg/wiki/Dedicated_servers)
- Framework: [Steam Game Server Framework](https://github.com/RndmJoker/gameserver-steam-basic)

---

## License

MIT
