#!/bin/sh
# DomNaPstryk Tuya2MQTT add-on entrypoint.
# Runs as root only long enough to prepare /data, then drops to the node user.
set -eu

DATA=/data
APP=/app
WORK="$DATA/runtime"
mkdir -p "$WORK"

prepare() {
    if [ -f "$DATA/options.json" ]; then
        node /opt/domnapstryk/gen_config.js "$DATA/options.json" "$WORK/config.json"
    else
        cat > "$WORK/config.json" <<'EOF'
{"host":"core-mosquitto","port":1883,"topic":"tuya2mqtt/","mqtt_user":"","mqtt_pass":"","qos":1,"retain":false}
EOF
    fi
    chmod 600 "$WORK/config.json"

    # devices.conf resolution order:
    #   1. devices_json add-on option (wizard / Supervisor path wins when set)
    #   2. $DATA/devices.conf (manual file fallback)
    DEVICES_FILE="$WORK/devices.conf"
    rm -f "$DEVICES_FILE"
    OPTIONS_DEVICES=""
    if [ -f "$DATA/options.json" ]; then
        OPTIONS_DEVICES=$(node -e '
            const fs = require("fs");
            const o = JSON.parse(fs.readFileSync("/data/options.json", "utf8"));
            process.stdout.write(String(o.devices_json || "").trim());
        ' 2>/dev/null || true)
    fi
    if [ -n "$OPTIONS_DEVICES" ]; then
        printf '%s\n' "$OPTIONS_DEVICES" > "$DEVICES_FILE"
    elif [ -f "$DATA/devices.conf" ]; then
        cp "$DATA/devices.conf" "$DEVICES_FILE"
    fi
    chmod 600 "$DEVICES_FILE" 2>/dev/null || true
    chown -R node:node "$WORK"
}

prepare

have_devices=0
if [ -f "$WORK/devices.conf" ]; then
    if DEVICES_FILE="$WORK/devices.conf" node -e '
const fs = require("fs");
const json5 = require("/app/node_modules/json5");
const file = process.env.DEVICES_FILE;
let devices;
try {
    devices = json5.parse(fs.readFileSync(file, "utf8"));
} catch (err) {
    console.error("tuya2mqtt: devices.conf is not valid JSON5: " + err.message);
    process.exit(2);
}
if (!Array.isArray(devices) || devices.length === 0) {
    console.error("tuya2mqtt: devices.conf must contain a non-empty JSON5 array.");
    process.exit(2);
}
const problems = [];
devices.forEach((device, index) => {
    const label = "device " + (index + 1) + (device && device.name ? " (" + device.name + ")" : "");
    if (!device || typeof device !== "object" || Array.isArray(device)) {
        problems.push(label + ": entry is not an object");
        return;
    }
    for (const field of ["name", "id", "key"]) {
        if (typeof device[field] !== "string" || !device[field].trim()) {
            problems.push(label + ": missing " + field);
        }
    }
    if (typeof device.key === "string" && device.key.trim() && (device.key.length !== 16 || /\s/.test(device.key))) {
        problems.push(label + ": local key must be exactly 16 characters without whitespace");
    }
});
if (problems.length) {
    console.error("tuya2mqtt: invalid devices.conf:");
    for (const problem of problems) console.error(" - " + problem);
    process.exit(2);
}
'; then
        have_devices=1
    fi
fi

if [ "$have_devices" -ne 1 ]; then
    echo "tuya2mqtt: no valid devices configured yet."
    echo "tuya2mqtt: add devices via the 'devices_json' option or create"
    echo "tuya2mqtt: /data/devices.conf (JSON5: name/id/key[/ip/version/type])."
    echo "tuya2mqtt: idling until devices are configured."
    idle_pid=""
    trap 'if [ -n "$idle_pid" ]; then kill "$idle_pid" 2>/dev/null || true; fi; exit 0' TERM INT
    while :; do
        sleep 3600 &
        idle_pid=$!
        wait "$idle_pid" || true
        idle_pid=""
    done
fi

if [ "$(node -e 'const o=JSON.parse(require("fs").readFileSync("/data/options.json","utf8"));process.stdout.write(o.debug?"1":"")' 2>/dev/null || true)" = "1" ]; then
    export DEBUG="tuya2mqtt:debug,tuya2mqtt:error"
else
    export DEBUG="tuya2mqtt:info,tuya2mqtt:error"
fi

export CONFIG_DIR="$WORK"
exec su-exec node:node node "$APP/tuya2mqtt.js"
