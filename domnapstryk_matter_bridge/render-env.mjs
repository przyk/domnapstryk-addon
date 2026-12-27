#!/usr/bin/env node
// Renders the add-on options.json into POSIX shell `export` lines consumed by
// run.sh. Only whitelisted option keys are emitted; anything else is dropped.
import fs from "node:fs";

const MAP = {
    agent_api_url: "HAPANEL_API_URL",
    api_token: "HAPANEL_API_TOKEN",
    api_token_file: "HAPANEL_API_TOKEN_FILE",
    allow_remote_api: "HAPANEL_ALLOW_REMOTE_API",
    api_timeout_ms: "HAPANEL_API_TIMEOUT_MS",
    poll_interval_ms: "HAPANEL_POLL_INTERVAL_MS",
    max_endpoints: "MATTER_MAX_ENDPOINTS",
    command_min_interval_ms: "MATTER_COMMAND_MIN_INTERVAL_MS",
    matter_port: "MATTER_PORT",
    passcode: "MATTER_PASSCODE",
    discriminator: "MATTER_DISCRIMINATOR",
    vendor_id: "MATTER_VENDOR_ID",
    product_id: "MATTER_PRODUCT_ID",
    vendor_name: "MATTER_VENDOR_NAME",
    product_name: "MATTER_PRODUCT_NAME",
    device_name: "MATTER_DEVICE_NAME",
};

function fail(message) {
    console.error(`domnapstryk_matter_bridge: ${message}`);
    process.exit(2);
}

function shellQuote(value) {
    return `'${String(value).replace(/'/g, `'\\''`)}'`;
}

const file = process.argv[2];
if (!file) fail("options.json path is required");

let options;
try {
    options = JSON.parse(fs.readFileSync(file, "utf8"));
} catch (error) {
    if (error && error.code === "ENOENT") {
        options = {};
    } else {
        fail(`cannot read options: ${error.message || error}`);
    }
}
if (!options || typeof options !== "object" || Array.isArray(options)) {
    fail("options.json is not a JSON object");
}

for (const [key, envName] of Object.entries(MAP)) {
    const raw = options[key];
    if (raw === undefined || raw === null || raw === "") continue;
    let value;
    if (typeof raw === "boolean") {
        value = raw ? "true" : "false";
    } else if (typeof raw === "number") {
        if (!Number.isFinite(raw)) fail(`option ${key} is not a finite number`);
        value = String(raw);
    } else if (typeof raw === "string") {
        if (/[\x00-\x1f\x7f]/.test(raw)) fail(`option ${key} contains control characters`);
        value = raw;
    } else {
        fail(`option ${key} has unsupported type ${typeof raw}`);
    }
    process.stdout.write(`export ${envName}=${shellQuote(value)}\n`);
}
