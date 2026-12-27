# DomNaPstryk Matter Bridge

Addon-opakowanie mostka Matter ([matter.js](https://github.com/matter-js/matter.js) przez `@matter/main`) dla instalacji HAOS z ekosystemem DomNaPstryk. Mostek udostępnia urządzenia edge agenta DomNaPstryk (światło, gniazda, czujniki itp.) kontrolerom Matter — Google Home, Apple Home, Home Assistant — jako osobny węzeł Matter w LAN.

> **Status: eksperymentalny.** Mostek jest oznaczony jako testowa integracja — paruj tylko przez kontrolery/konta, którym ufasz.

## Wymagania

- Działa dodatek **DomNaPstryk Agent** z włączonym host-local API (domyślnie `local_api_enabled: true`).
- W opcjach **DomNaPstryk Agent** włącz `local_api_token_share` — agent zapisze wtedy token API do `/share/domnapstryk/local_api_token`, który ten dodatek czyta automatycznie (tryb tylko-do-odczytu). Bez tego ustawienia mostek nie będzie mógł się autoryzować, chyba że podasz `api_token` ręcznie.
- Sieć LAN z multicast/mDNS — dodatek działa z `host_network: true`, więc porty Matter są publikowane bezpośrednio na hoście.

## Konfiguracja

| Opcja | Domyślnie | Opis |
|---|---|---|
| `agent_api_url` | `http://127.0.0.1:8124` | URL host-local API agenta DomNaPstryk |
| `api_token` | puste | Ręczny token Bearera API (awaryjnie, gdy `api_token_file` jest niedostępny) |
| `api_token_file` | `/share/domnapstryk/local_api_token` | Ścieżka do pliku z tokenem (współdzielona z agentem) |
| `allow_remote_api` | `false` | Zezwól na nie-lokalny `agent_api_url` (np. przez tunel) |
| `api_timeout_ms` | `8000` | Timeout żądań do API agenta |
| `poll_interval_ms` | `3000` | Interwał odpytywania inwentarza urządzeń |
| `max_endpoints` | `128` | Maks. liczba endpointów Matter |
| `command_min_interval_ms` | `300` | Minimalny odstęp między komendami na urządzenie |
| `matter_port` | `5540` | Port Matter (TCP+UDP na hoście, host_network) |
| `passcode` | generowany | Kod parowania Matter (1–99999998); pusty = zapisany w `/data` |
| `discriminator` | generowany | Dyskryminator Matter (0–4095) |
| `vendor_id` / `product_id` | domyślne testowe | Vendor/Product ID węzła Matter |
| `vendor_name` / `product_name` / `device_name` | domyślne | Nazwy węzła Matter |

## Pierwsze uruchomienie i parowanie

1. Zainstaluj i uruchom **DomNaPstryk Agent** oraz włącz w nim `local_api_token_share`.
2. Zainstaluj ten dodatek — mostek wystartuje i sam wygeneruje `passcode`, `discriminator` i `uniqueId` (trzymane w `/data/bridge-config.json`, przetrwają restart).
3. W kontrolerze Matter (Google Home / Apple Home / HA) dodaj nowe urządzenie — mostek będzie widoczny jako węzeł Matter. Podaj `passcode` z konfiguracji add-onu (lub logu) i ewentualnie dyskryminator.
4. Po sparowaniu mostek synchronizuje inwentarz urządzeń z agenta i udostępnia je jako endpointy Matter.

Plik statusu mostka: `/data/bridge-status.json`.

## Uwagi

- `host_network: true` jest wymagany — Matter używa multicast/mDNS do discovery i operacji.
- Port `matter_port` (domyślnie 5540 TCP+UDP) jest otwarty na wszystkich interfejsach hosta — nie ma mapowania portów w `ports`, bo dodatek dzieli sieć hosta.
- Dane węzła Matter (storage credentials) są w `/data/matter` — nie kasuj katalogu danych add-onu po sparowaniu, inaczej trzeba będzie sparować ponownie.
