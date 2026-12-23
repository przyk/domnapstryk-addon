# DomNaPstryk Tuya2MQTT

Addon-opakowanie bridge'a [wilkware/tuya2mqtt](https://github.com/Wilkware/tuya2mqtt) dla instalacji HAOS z ekosystemem DomNaPstryk. Tłumaczy lokalny protokół Tuya (LAN, bez chmury) na tematy MQTT, które konsumuje agent DomNaPstryk — inwentarz i sterowanie urządzeń Tuya działają wtedy bez Home Assistant Core.

## Wymagania

- Działający dodatek **Mosquitto broker** (najczęściej `core_mosquitto`).
- Konto MQTT: w praktyce ten sam dedykowany użytkownik, którego używa agent DomNaPstryk (`mqtt_username` / `mqtt_password` — wg DOCS.md agenta: dedykowany użytkownik HA, np. `mqtta`).
- Dla każdego urządzenia Tuya: **device id** i **local key** (klucz lokalny). Klucze uzyskuje się z Tuya IoT Developer, przez LocalTuya lub narzędzia typu tinytuya/tuya-local-key (logowanie QR w aplikacji Smart Life).

## Konfiguracja

| Opcja | Domyślnie | Opis |
|---|---|---|
| `mqtt_host` | `core-mosquitto` | Host brokera MQTT |
| `mqtt_port` | `1883` | Port brokera |
| `mqtt_username` / `mqtt_password` | puste | Poświadczenia MQTT (to samo konto co agent) |
| `mqtt_topic` | `tuya2mqtt/` | Prefiks tematów MQTT |
| `devices_json` | puste | Opcjonalnie: cała lista urządzeń jako tekst JSON5 |
| `debug` | `false` | Debug logi tuya2mqtt |

## Urządzenia — dwa sposoby

Addon działa z `host_network: true`, więc widzi broadcasty UDP Tuya w LAN — urządzenia bez `ip` tuya2mqtt odkryje automatycznie, gdy tylko się odezwą (urządzenia bateryjne wybudzają się dopiero przy zdarzeniu). Podanie `ip` i `version` przyspiesza start i jest wymagane dla urządzeń spoza sieci hosta.

1. **Opcja `devices_json`** — wklej tablicę JSON5, np.:

   ```js
   [
     { name: 'Salon lampa', id: '0123456789abcdef', key: '0123456789abcdef', ip: '192.168.1.50', version: '3.4' },
   ]
   ```

   Po zapisaniu opcji dodatek restartuje się sam.

2. **Plik `/data/devices.conf`** — używany tylko gdy opcja `devices_json` jest pusta (`/mnt/data/supervisor/addons/domnapstryk_tuya2mqtt/` z perspektywy hosta; edytowalny przez File editor / Studio Code Server / Samba). Gdy kreator albo ręczna edycja zapisze `devices_json`, add-on czyta tę opcję, a plik jest ignorowany.

   Wymagane pola: `name`, `id`, `key` (local key ma dokładnie 16 znaków). Dla urządzeń spoza sieci hosta potrzebne są też `ip` i `version` (`3.4`/`3.5`); `type` pozostaje opcjonalny (szablon urządzenia tuya2mqtt, np. `SimpleSwitch`, `SimpleDimmer`, `RGBTWLight`).

## Zachowanie bez urządzeń

Gdy nie skonfigurowano żadnego urządzenia albo konfiguracja jest niepoprawna (np. zły local key), addon nie crashuje — loguje powód i czeka w trybie idle. Po poprawieniu opcji lub pliku zrestartuj addon.

## Integracja z DomNaPstryk

W opcjach **DomNaPstryk Agent** ustaw:

- `tuya2mqtt_enabled: true`
- `tuya2mqtt_base_topic: tuya2mqtt` (musi zgadzać się z `mqtt_topic` powyżej)

Agent subskrybuje `<base>/#`, publikuje inwentarz do panelu i udostępnia sterowanie whitelistowanych komend. Panel pokazuje urządzenia Tuya jak natywne edge MQTT obok Zigbee2MQTT/OpenBeken.
