#!/usr/bin/env bash
set -euo pipefail

set -x

DISPLAY="${DISPLAY:-:1}"
VNC_PORT="${VNC_PORT:-5900}"
NOVNC_PORT="${NOVNC_PORT:-6080}"
VNC_PASSWORD="${VNC_PASSWORD:-zetacoin}"
RESOLUTION="${RESOLUTION:-1280x800x24}"
BIN_PATH="/opt/zetacoin/bin/Zetacoin-Qt-Ubuntu-21.10"
VNC_DIR="${HOME}/.vnc"
VNC_PASSWD_FILE="${VNC_DIR}/passwd"

if [[ ! -x "$BIN_PATH" ]]; then
  echo "Error: zetacoin binary not found or not executable at $BIN_PATH"
  exit 1
fi

mkdir -p "$VNC_DIR"
x11vnc -storepasswd "$VNC_PASSWORD" "$VNC_PASSWD_FILE" >/dev/null 2>&1

# Remove stale Xvfb lock/socket files left over from a previous container run.
DISPLAY_NUM="${DISPLAY#:}"
DISPLAY_NUM="${DISPLAY_NUM%%.*}"
rm -f "/tmp/.X${DISPLAY_NUM}-lock" "/tmp/.X11-unix/X${DISPLAY_NUM}"

# Start virtual X display and minimal desktop session.
export DISPLAY
Xvfb "$DISPLAY" -screen 0 "$RESOLUTION" &

# Xvfb may take a moment to create the display socket; wait before starting x11vnc.
XSOCK="/tmp/.X11-unix/X${DISPLAY_NUM}"
for _ in $(seq 1 100); do
  if [[ -S "$XSOCK" ]]; then
    break
  fi
  sleep 0.1
done
if [[ ! -S "$XSOCK" ]]; then
  echo "Error: Xvfb did not become ready on $DISPLAY (expected socket $XSOCK)"
  exit 1
fi

fluxbox -display "$DISPLAY" &

# Start raw VNC and noVNC websocket bridge.
x11vnc -display "$DISPLAY" -rfbport "$VNC_PORT" -rfbauth "$VNC_PASSWD_FILE" -forever -shared -bg
websockify --web=/usr/share/novnc/ "$NOVNC_PORT" "localhost:$VNC_PORT" &

sleep 1

    # -server=1 \
echo "Launching Zetacoin-Qt on display $DISPLAY"
exec "$BIN_PATH" \
    -printtoconsole \
    -listen=1 \
    -server \
    -logtimestamps \
    -daemon=1 \
    -discover=1 \
    -rpcthreads=4 \
    -rpcuser=${COIND_RPC_USER} \
    -rpcpassword=${COIND_RPC_PASSWORD} \
    -addnode=172.74.34.83 \
    -addnode=193.108.119.22 \
    -addnode=204.168.248.13 \
    -addnode=207.180.252.200 \
    -addnode=45.32.215.101 \
    -addnode=79.229.128.220 \
    -addnode=91.11.218.169 \
    -addnode=91.99.146.250 \
    -addnode=99.92.129.5