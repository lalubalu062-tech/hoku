#!/bin/bash

ACCESS_KEY="${ACCESS_KEY:-de768238e0235366cfd16c38c9f50b7d}"
APP_DIR="/app/9hitsv6-linux64"
BIN="$APP_DIR/nhviewer"
CACHE_DIR="/app/nhcache"
RESOLUTION="1920x1080x24"

mkdir -p "$CACHE_DIR"

if [ ! -x "$BIN" ]; then
  echo "Downloading 9Hits Viewer..."
  wget -q -O /tmp/9hits.tar.bz2 https://dl.9hits.com/9hitsv6-linux64.tar.bz2
  tar -xjf /tmp/9hits.tar.bz2 -C /app
  rm -f /tmp/9hits.tar.bz2
  chmod -R 777 "$APP_DIR"
fi

kill_viewer() {
  killall -q nhviewer 2>/dev/null
  killall -q may 2>/dev/null
  killall -q nhstudio 2>/dev/null
}

killall -q Xvfb 2>/dev/null
rm -f /tmp/.X1-lock
Xvfb :1 -screen 0 "$RESOLUTION" -nolisten tcp &
export DISPLAY=:1
sleep 2

echo "9Hits Viewer V6 initializing..."
kill_viewer
"$BIN" --access-key="$ACCESS_KEY" --clear-all-sessions --system-session --cache-path="$CACHE_DIR" --exit-on-init
echo "Init complete. Starting viewer..."

while true; do
  kill_viewer
  sleep 1
  if ! pgrep -x Xvfb >/dev/null; then
    rm -f /tmp/.X1-lock
    Xvfb :1 -screen 0 "$RESOLUTION" -nolisten tcp &
    sleep 2
  fi
  "$BIN" --auto-start --in-loop --render-to-terminal
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] nhviewer exited - restarting in 5s..."
  sleep 5
done
