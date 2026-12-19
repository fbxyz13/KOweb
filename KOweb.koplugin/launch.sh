#!/bin/sh
# Start the independent ARMHF Chromium bundled under this plugin.
# This script never stops or restarts Kindle UI services.
set -eu

PLUGIN_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
RUNTIME_DIR=${KOWEB_RUNTIME_DIR:-"$PLUGIN_DIR/runtime"}
LOG_FILE=${KOWEB_LOG_FILE:-"$PLUGIN_DIR/koweb-launch.log"}
URL=${1-}

log() { mkdir -p "$(dirname -- "$LOG_FILE")" 2>/dev/null || true; printf '%s\n' "$*" >>"$LOG_FILE" 2>/dev/null || true; }

if [ "$#" -ne 1 ] || [ -z "$URL" ]; then echo "Usage: launch.sh URL" >&2; exit 2; fi
case "$URL" in http://*|https://*) ;; *) echo "Only HTTP and HTTPS URLs are supported." >&2; exit 2 ;; esac
case "$URL" in *[[:cntrl:]]*) echo "The URL contains control characters." >&2; exit 2 ;; esac
authority=${URL#*://}; authority=${authority%%/*}; authority=${authority%%\?*}; authority=${authority%%\#*}
[ -n "$authority" ] || { echo "The URL does not contain a host." >&2; exit 2; }
[ "${#URL}" -le 4096 ] || { echo "The URL is too long." >&2; exit 2; }

BROWSER=${KOWEB_BROWSER:-}
if [ -z "$BROWSER" ]; then
    for candidate in "$RUNTIME_DIR/chromium" "$RUNTIME_DIR/chromium-browser" "$RUNTIME_DIR/chrome" "$RUNTIME_DIR/bin/chromium" "$RUNTIME_DIR/bin/chromium-browser"; do
        if [ -x "$candidate" ]; then BROWSER=$candidate; break; fi
    done
fi
if [ -z "$BROWSER" ] || [ ! -x "$BROWSER" ]; then
    echo "KOweb Chromium not found or not executable under: $RUNTIME_DIR" >&2
    log "ERROR browser-not-found runtime=$RUNTIME_DIR"
    exit 127
fi

# The runtime wrapper supplies its own loader and library path only to Chromium.
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-"$PLUGIN_DIR/profile"}
mkdir -p "$XDG_CONFIG_HOME" 2>/dev/null || true

# --no-sandbox is deliberate for runtimes that cannot initialize Chromium's sandbox.
# It weakens isolation; the KOweb menu and README warn users to browse trusted sites.
NO_SANDBOX=${KOWEB_NO_SANDBOX:-1}
set -- "$URL"
if [ "$NO_SANDBOX" = "1" ]; then set -- "$@" --no-sandbox; fi
log "START browser=$BROWSER no_sandbox=$NO_SANDBOX"
# Do not add kiosk/fullscreen/window-manager flags: retain normal Chromium UI.
exec "$BROWSER" "$@" >>"$LOG_FILE" 2>&1
