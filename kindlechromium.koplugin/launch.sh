#!/bin/sh
# Launch the Kindle firmware's own Chromium binary; do not stop/restart Kindle UI.
set -eu

BROWSER=${KINDLE_CHROMIUM_BIN:-/usr/bin/chromium/bin/kindle_browser}
URL=${1-}

if [ "$#" -ne 1 ] || [ -z "$URL" ]; then
    echo "Usage: launch.sh URL" >&2
    exit 2
fi

case "$URL" in
    http://*|https://*) ;;
    *) echo "Only HTTP and HTTPS URLs are supported." >&2; exit 2 ;;
esac
case "$URL" in
    *[[:cntrl:]]*) echo "The URL contains control characters." >&2; exit 2 ;;
esac

authority=${URL#*://}
authority=${authority%%/*}
authority=${authority%%\?*}
authority=${authority%%\#*}
if [ -z "$authority" ]; then
    echo "The URL does not contain a host." >&2
    exit 2
fi

if [ ! -x "$BROWSER" ]; then
    echo "Local Chromium not found or not executable: $BROWSER" >&2
    exit 127
fi

# Kindle's bundled Chromium uses the firmware's libraries and browser profile.
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-/mnt/us/system/browser/}
export LD_LIBRARY_PATH="/usr/bin/chromium/lib:/usr/bin/chromium/usr/lib:/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

# These compatibility flags are used by the public Kindle launcher reference.
# --no-sandbox reduces Chromium's security isolation; browse only trusted sites.
exec "$BROWSER" "$URL" \
    --no-zygote \
    --no-sandbox \
    --single-process \
    --disable-gpu \
    --js-flags=jitless \
    --enable-low-end-device-mode \
    --enable-low-res-tiling \
    --force-device-scale-factor=1
