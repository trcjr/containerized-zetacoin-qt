# Zetacoin-Qt (Dockerized)

Run the Zetacoin Qt wallet/node inside Docker with:
- a virtual desktop (`Xvfb` + `fluxbox`)
- raw VNC access
- browser-based noVNC access
- persisted chain/wallet data via a bind mount

## What This Project Does

This repository builds a container image from an Ubuntu 21.10 base that:
- downloads a prebuilt Zetacoin-Qt binary
- verifies it with SHA-256
- launches the GUI wallet in a headless X display
- exposes desktop access through VNC/noVNC

## Repository Layout

- `Dockerfile`: builds the runtime image and installs dependencies.
- `docker-compose.yml`: starts the `coind` service with ports, env vars, and volume mounts.
- `entrypoint.sh`: boots Xvfb/Fluxbox/VNC and launches Zetacoin-Qt.
- `env.example`: example environment values.
- `dot-zetacoin/`: persisted Zetacoin data directory mounted into the container.

## Requirements

- Docker
- Docker Compose (v2)

## Quick Start

1. Create your env file:

   ```bash
   cp env.example .env
   ```

2. Edit `.env` and set secure values, especially:
   - `VNC_PASSWORD`
   - `COIND_RPC_USER`
   - `COIND_RPC_PASSWORD`

3. Build and start:

   ```bash
   docker compose up -d --build
   ```

4. Connect to the desktop:
   - VNC client: `localhost:${VNC_PORT}` (default from `env.example`: `6900`)
   - Browser noVNC: `http://localhost:${NOVNC_PORT}` (default from `env.example`: `6980`)

5. Stop services:

   ```bash
   docker compose down
   ```

## Data Persistence

The host folder `./dot-zetacoin` is mounted to:

- `/home/zetacoin/.zetacoin` (inside container)

This keeps blockchain and wallet-related data across container restarts.

## Exposed Ports

From compose configuration:
- `${VNC_PORT}:5900` for raw VNC
- `${NOVNC_PORT}:6080` for noVNC web UI
- `22011:22011` for Zetacoin P2P

## Notes

- The base image uses Ubuntu 21.10 and switches apt sources to old-releases because 21.10 is end-of-life.
- This setup downloads a binary release URL defined in the `Dockerfile` build args.
- The entrypoint currently starts Zetacoin-Qt with server/RPC flags and peer addnodes.

## Security Considerations

- Do not keep default credentials from `env.example` in production.
- Restrict exposed ports with firewall rules when running on public hosts.
- Treat wallet/key material in `dot-zetacoin` as sensitive data.

## Donations

If this project helps you, donations are appreciated but never expected.

Running infrastructure (nodes, storage, bandwidth) costs real resources - your support helps keep things online and decentralized.

### Crypto

- BTC: bc1qvhay5salwnyey2cnel9xf8tkejqr79un9ew2g2
- BTC (Lightning): alonemadam426@walletofsatoshi.com
- ETH / EVM (ETH, Base, Arbitrum, etc): 0xf1d140F26f23C82D6Ef58E9F3892e45ad1BC4E4b
- USDC (ERC20 - Ethereum mainnet): 0xf1d140F26f23C82D6Ef58E9F3892e45ad1BC4E4b
- ZET: 99U5yQBcnJ1XS3uKFk3UDY6oXv8yC7Hy5B

Donations do not grant special privileges or influence over the project.


## License

MIT License - Copyright (c) 2026 Theodore Robert Campbell Jr

See [LICENSE](LICENSE) for full terms.
