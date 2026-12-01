#!/usr/bin/env bash
# Builds Starlight (first run only), starts the server + a client, streams the client to your browser.
set -euo pipefail
REPO="${SS14_REPO:-https://github.com/ss14Starlight/space-station-14.git}"
DIR="${SS14_DIR:-/ss14}"
NAME="${SS14_USERNAME:-Player}"
export DISPLAY=:1 DOTNET_ROOT=/opt/dotnet PATH="/opt/dotnet:$PATH"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1
export LIBGL_ALWAYS_SOFTWARE=1 ALSOFT_DRIVERS=null

[ -d "$DIR/.git" ] || git clone "$REPO" "$DIR"
cd "$DIR"

if [ ! -x /opt/dotnet/dotnet ]; then
  echo ">> Installing .NET SDK (version from global.json)"
  curl -sSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh
  if [ -f global.json ]; then
    bash /tmp/dotnet-install.sh --jsonfile global.json --install-dir /opt/dotnet \
      || bash /tmp/dotnet-install.sh --channel 9.0 --install-dir /opt/dotnet
  else
    bash /tmp/dotnet-install.sh --channel 9.0 --install-dir /opt/dotnet
  fi
fi

if [ ! -f .built ]; then
  echo ">> First-time setup (10-20 min on a small machine)"
  python3 RUN_THIS.py
  dotnet build -c DebugOpt
  touch .built
fi

echo ">> Starting virtual screen + browser streaming"
Xvfb :1 -screen 0 1280x720x24 >/tmp/xvfb.log 2>&1 &
sleep 1
openbox >/tmp/openbox.log 2>&1 &
x11vnc -display :1 -forever -shared -nopw -localhost -rfbport 5900 >/tmp/x11vnc.log 2>&1 &
websockify --web /usr/share/novnc 6080 localhost:5900 >/tmp/websockify.log 2>&1 &

echo ">> Starting SS14 server"
dotnet run --project Content.Server -c DebugOpt --no-build -- --cvar auth.mode=2 >/tmp/server.log 2>&1 &
for i in $(seq 1 180); do
  (echo > /dev/tcp/127.0.0.1/1212) 2>/dev/null && break
  sleep 1
done

echo "=============================================================="
echo " READY. Open port 6080 in your browser:"
echo "   /vnc.html?autoconnect=1&resize=scale"
echo " Server log: /tmp/server.log"
echo "=============================================================="

# Keep a client running; relaunch if you close it.
while true; do
  dotnet run --project Content.Client -c DebugOpt --no-build -- \
    --username "$NAME" --connect-address 127.0.0.1:1212 || true
  echo ">> Client exited, restarting in 3s"; sleep 3
done
