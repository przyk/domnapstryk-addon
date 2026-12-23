// Generates tuya2mqtt config.json from Home Assistant add-on options.json.
// Usage: node gen_config.js <options.json> <config.json>
const fs = require("fs");

const [optionsPath, outPath] = process.argv.slice(2);
const options = JSON.parse(fs.readFileSync(optionsPath, "utf8"));

const topic = String(options.mqtt_topic || "tuya2mqtt/");
const config = {
  host: String(options.mqtt_host || "core-mosquitto"),
  port: Number(options.mqtt_port || 1883),
  topic: topic.endsWith("/") ? topic : topic + "/",
  mqtt_user: String(options.mqtt_username || ""),
  mqtt_pass: String(options.mqtt_password || ""),
  qos: 1,
  retain: false,
};

fs.writeFileSync(outPath, JSON.stringify(config, null, 2) + "\n", { mode: 0o600 });
