# Changelog

## 0.3.10
- Nowe RPC `local_host_config`: agent bezpiecznie udostępnia aplikacji mobilnej przez tunel panelu adres LAN i token lokalnego API (`:8124`), dzięki czemu aplikacja konfiguruje połączenie LAN automatycznie.
- Obsługa komendy `zigbee2mqtt_permit_join` z poziomu panelu (fallback parowania Zigbee spoza sieci LAN).

## 0.3.9
- Naprawiono start add-onu w HAOS (`sqlite3.OperationalError: unable to open database file`): skrypt startowy tworzy teraz zapisywalny dla użytkownika `agent` katalog `/data/state` i ustawia `AGENT_DATA_DIR=/data/state`.

## 0.3.8
- Wbudowany lokalny silnik DomNaPstryk Host (`local_engine.py`): lokalny rejestr kanoniczny SQLite (deduplikacja HA/Zigbee2MQTT/OpenBeken), lokalny router sterowania (natywny MQTT z fallbackiem HA) i lokalne API HTTP po LAN (domyślnie port `8124`).
- Obsługa tunelowania RPC z panelu chmurowego (`local_devices_list`, `local_device_control`, `local_zigbee_permit_join`).

## 0.3.7
- Tunel FRP weryfikuje certyfikat serwera przez przypięty CA panelu (`transport.tls.trustedCaFile` + `serverName`); przy wymaganym TLS agent odmawia pracy bez poprawnego materiału zamiast wracać do szyfrowania bez uwierzytelnienia.
- Kod parowania ma 8 znaków, a panel odrzuca kolizje aktywnych kodów.
- Token agenta jest przekazywany frps wyłącznie przez środowisko procesu i metadane proxy, bez zapisu plaintextu w `frpc.toml`.

## 0.3.6
- Kanoniczne inventory urządzeń HA/Zigbee2MQTT/OpenBeken odświeża się automatycznie w tle po sparowaniu (`inventory_interval_s`, domyślnie co godzinę); komenda `devices_inventory` pozostaje ręcznym wymuszeniem.

## 0.3.5
- Heartbeat control plane przenosi status MQTT Zigbee2MQTT/OpenBeken niezależnie od HA Core, aby panel mógł poprawnie wybierać sterowanie native/HA.

## 0.3.2
- Nowa komenda zdalna `reload_entry` (przeładowanie integracji z błędem z poziomu panelu).

## 0.3.1
- Nowa komenda zdalna `update_entity` (aktualizacje HA z panelu, `update.install`).
- Agent raportuje swoją wersję (`agent_version`) do panelu.

## 0.3.0
- Automatyczne parowanie bez kopiowania tokena (filtr IP + 4-znakowy kod fallback w logach).
- Automatyczna konfiguracja `trusted_proxies` (`172.30.32.0/23`) z obsługą HA 2026.8+ (`.storage/http`) oraz starszych wersji (`configuration.yaml`), z backupem i rollbackiem.
- `agent_token` jest teraz opcjonalny (`password?`).

## 0.2.0
- Obsługa tunelu zwrotnego `frpc` i profilu AppArmor.
