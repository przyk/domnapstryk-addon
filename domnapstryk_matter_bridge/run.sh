#!/bin/sh
# DomNaPstryk Matter Bridge add-on entrypoint.
# Runs as root only long enough to render options and fix /data ownership,
# then drops to the node user.
set -eu

DATA=/data
ENV_FILE="$DATA/.bridge-env"

mkdir -p "$DATA"
if [ -f "$DATA/options.json" ]; then
    node /opt/domnapstryk/render-env.mjs "$DATA/options.json" > "$ENV_FILE"
else
    : > "$ENV_FILE"
fi
chmod 600 "$ENV_FILE"
. "$ENV_FILE"
rm -f "$ENV_FILE"

chown -R node:node "$DATA" 2>/dev/null || true

exec su-exec node:node node /app/src/index.js
