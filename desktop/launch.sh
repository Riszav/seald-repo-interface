#!/usr/bin/env bash
# Launches seald-interface (backend + frontend) if needed, then opens it
# as an app-window (no browser chrome) via Brave.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

STATE_DIR="$HOME/.seald-interface"
LOG_FILE="$STATE_DIR/desktop-app.log"
PID_FILE="$STATE_DIR/dev-server.pid"
PROFILE_DIR="$STATE_DIR/browser-profile"

BACKEND_PORT=3001
FRONTEND_PORT=5173
FRONTEND_URL="http://localhost:${FRONTEND_PORT}"

# размер окна приложения (ширина,высота в пикселях)
WINDOW_WIDTH=1280
WINDOW_HEIGHT=850

mkdir -p "$STATE_DIR" "$PROFILE_DIR"

port_is_open() {
  curl -s -o /dev/null --max-time 1 "http://localhost:$1"
}

STARTED_SERVERS=0

if ! port_is_open "$BACKEND_PORT" && ! port_is_open "$FRONTEND_PORT"; then
  echo "$(date '+%F %T') starting dev servers" >> "$LOG_FILE"
  cd "$APP_DIR" || exit 1
  setsid npm run dev >> "$LOG_FILE" 2>&1 &
  echo $! > "$PID_FILE"
  STARTED_SERVERS=1
fi

# wait up to 30s for the frontend to come up
for _ in $(seq 1 30); do
  port_is_open "$FRONTEND_PORT" && break
  sleep 1
done

BROWSER_BIN="$(command -v brave || command -v brave-browser || command -v chromium || command -v chromium-browser || command -v google-chrome || true)"

if [ -n "$BROWSER_BIN" ]; then
  "$BROWSER_BIN" \
    --app="$FRONTEND_URL" \
    --class=SealdInterface \
    --user-data-dir="$PROFILE_DIR" \
    --window-size="${WINDOW_WIDTH},${WINDOW_HEIGHT}" \
    --no-first-run \
    --no-default-browser-check \
    > /dev/null 2>&1
else
  xdg-open "$FRONTEND_URL" > /dev/null 2>&1
fi

# window closed: stop the dev servers only if we started them
if [ "$STARTED_SERVERS" = "1" ] && [ -f "$PID_FILE" ]; then
  PID="$(cat "$PID_FILE")"
  if kill -0 "$PID" 2>/dev/null; then
    kill -- -"$PID" 2>/dev/null
  fi
  rm -f "$PID_FILE"
fi
