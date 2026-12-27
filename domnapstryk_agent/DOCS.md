# DomNaPstryk Agent - Dokumentacja

Dodatek zapewnia zdalną diagnostykę stanu instalacji Home Assistant oraz szyfrowany tunel zdalnego dostępu dla systemów podłączonych do **DomNaPstryk**.

## Szybkie uruchomienie (bez kopiowania tokena)

1. Wejdź na `https://domnapstryk.pl/start`, wybierz swoją subdomenę i przejdź do kreatora.
2. Zainstaluj i uruchom dodatek **DomNaPstryk Agent** bez wpisywania tokena.
3. Kreator automatycznie wykryje Twój dom w tej samej sieci Wi-Fi (dla telefonu na LTE użyj 8-znakowego kodu z zakładki **Log** dodatku).
4. Po sparowaniu dodatek sam skonfiguruje zaufane proxy (`172.30.32.0/23`) i zrestartuje Home Assistant.

## Konfiguracja opcji

* **Adres panelu (`panel_url`)** - adres HTTPS serwera serwisowego (domyślnie `https://domnapstryk.pl`).
* **Token agenta (`agent_token`)** - opcjonalny; potrzebny tylko przy ręcznej konfiguracji serwisowej (ma pierwszeństwo przed automatycznym parowaniem).
* **Interwał raportowania (`interval_s`)** - częstotliwość raportu diagnostycznego w sekundach (domyślnie `60`).
* **Interwał kanonicznego inventory (`inventory_interval_s`)** - automatyczne odświeżanie rejestru urządzeń HA/Zigbee2MQTT/OpenBeken w tle, bez ręcznej komendy w panelu (domyślnie `3600` s, minimum `300` s). Pierwszy odczyt startuje automatycznie po sparowaniu i krótkim opóźnieniu na zebranie retained MQTT.
* **MQTT/Zigbee2MQTT (`mqtt_*`)** - opcjonalne bezpośrednie połączenie edge z lokalnym brokerem MQTT. Pozwala odczytywać inventory Zigbee2MQTT i sterować urządzeniami także wtedy, gdy Home Assistant Core jest niedostępny. W typowej instalacji HAOS host brokera to często `core-mosquitto`, a base topic to `zigbee2mqtt`. Zigbee2MQTT pozostaje osobnym dodatkiem HAOS z koordynatorem USB; w jego konfiguracji najlepiej używać trwałej ścieżki `/dev/serial/by-id/...`, nie `/dev/ttyUSB0`.
* **OpenBeken (`openbeken_*`)** - po włączeniu MQTT edge pasywnie wykrywa urządzenia OpenBeken w dokumentowanym schemacie topiców `<client>/<kanał>/get`, `<client>/<kanał>/set` oraz komend `cmnd/<client>/<komenda>`. Sterowanie jest whitelistowane (`power`, `toggle`, `brightness`/`dimmer`, `color`). `openbeken_client_prefixes` domyślnie ogranicza discovery do client-id zaczynających się od `obk`; wpisz własne prefiksy po przecinku, jeśli urządzenia mają customowe nazwy MQTT. HTTP OpenBeken nie jest główną ścieżką sterowania.
* **tuya2mqtt (`tuya2mqtt_*`)** - opcjonalne trzecie natywne źródło MQTT obok Zigbee2MQTT/OpenBeken. Agent subskrybuje `<tuya2mqtt_base_topic>/#`, buduje inwentarz z topiców stanu/DPS i steruje przez whitelistowane komendy `<urządzenie>/(command|*_command|DPS/N/command)`. Użyj tego, gdy na tym samym brokerze MQTT działa bridge `tuya2mqtt` (np. Wilkware) — agent nie wymaga wtedy Home Assistant Core. Domyślnie wyłączone (`tuya2mqtt_enabled: false`).
* **Lokalne API hosta (`local_api_*`)** - agent udostępnia na porcie `8124` (mapowanym na hosta HAOS) lokalne API kanonicznych urządzeń: lista, stan i sterowanie bezpośrednio po LAN lub przez tunel `<subdomena>-api`, bez przekaźnika panelu. Token bearer jest generowany automatycznie i wydawany aplikacji mobilnej przez panel. `local_api_enabled: false` wyłącza API; `local_api_advertise_url` pozwala podać jawny adres LAN (np. `http://192.168.1.10:8124`), gdy auto-detekcja IP nie pasuje. API obejmuje też rejestrację urządzeń Tuya (`/api/v1/tuya2mqtt/*`) używaną przez kreator integracji w aplikacji mobilnej — na HAOS agent aktualizuje opcję `devices_json` dodatku DomNaPstryk Tuya2MQTT przez Supervisor API i restartuje go automatycznie. Ta sama grupa endpointów (`/api/v1/tuya-cloud/*`) obsługuje logowanie kontem Tuya przez kod QR z aplikacji Tuya Smart / Smart Life: agent pobiera listę sparowanych urządzeń z local key i rejestruje je hurtowo (jedna aktualizacja konfiguracji i jeden restart mostka). Wymaga to `hassio_api` i roli `manager`, żeby Supervisor pozwolił zarządzać innym add-onem; agent i tak woła wyłącznie slug `*domnapstryk_tuya2mqtt`. Żeby tuya2mqtt w ogóle łączył się z brokerem, ustaw `tuya2mqtt_enabled: true`, `tuya2mqtt_base_topic: tuya2mqtt` oraz dane MQTT brokera (`mqtt_host` — na HAOS domyślnie `core-mosquitto`, `mqtt_username`, `mqtt_password` zgodne z add-onem Tuya2MQTT). `mqtt_enabled` może zostać `false`, jeśli nie używasz Zigbee2MQTT/OpenBeken — tuya2mqtt ma własną flagę.
* **Bosch Home Connect (`homeconnect_*`)** - opcjonalna integracja chmurowa AGD (pralki, zmywarki, piece, lodówki, ekspresy). Wymaga aplikacji zarejestrowanej na developer.home-connect.com: ustaw `homeconnect_client_id`, `homeconnect_client_secret` (hasło) i `homeconnect_redirect_uri` — dokładny adres callbacku, domyślnie `<local_api_advertise_url>/api/v1/homeconnect-cloud/callback`. Adres musi być osiągalny z przeglądarki telefonu (LAN lub tunel frp) i zgodny z polem Redirect URI aplikacji deweloperskiej. Domyślne scope to `IdentifyAppliance Monitor Control Settings` (kolumny macierzy Home Connect dla wszystkich typów AGD); można je zawęzić opcją `homeconnect_scopes`, ale `IdentifyAppliance` jest obowiązkowe. Logowanie użytkownika odbywa się w aplikacji mobilnej przez przeglądarkę systemową (OAuth2); agent zapisuje tylko tokeny w `homeconnect_sessions.json` (0600). Dane aplikacji deweloperskiej można też wpisać bezpośrednio w kreatorze aplikacji mobilnej — agent zapisuje je przez `GET/POST /api/v1/homeconnect-cloud/config` do `homeconnect_config.json` (0600) i używa ich do następnego restartu; wartości zapisane w ten sposób mają pierwszeństwo przed opcjami add-onu. Te same wartości można ustawić przez env `HOME_CONNECT_CLIENT_ID`, `HOME_CONNECT_CLIENT_SECRET`, `HOME_CONNECT_REDIRECT_URI`, `HOME_CONNECT_SCOPES`.


## Edge hub na tej samej maszynie HAOS

DomNaPstryk Agent może pełnić rolę lokalnego **edge huba** bez przepinania koordynatora Zigbee i bez osobnej maszyny. W tym układzie agent oraz dodatki Mosquitto/Zigbee2MQTT działają na tym samym hoście HAOS, ale sterowanie urządzeniami nie przechodzi przez Home Assistant Core.

### Konfiguracja krok po kroku

1. W Home Assistant włącz **Advanced Mode** w profilu użytkownika.
2. Utwórz dedykowane konto MQTT: **Ustawienia → Osoby → Użytkownicy → Dodaj użytkownika**, np. `domnapstryk-mqtt`, z silnym hasłem. Nie używaj nazw zarezerwowanych `homeassistant` ani `addons`; konto nie musi być administratorem.
3. Upewnij się, że dodatek **Mosquitto broker** działa. Dodatkowy wpis w `logins` nie jest wymagany, ponieważ broker akceptuje użytkowników Home Assistant.
4. W konfiguracji **DomNaPstryk Agent** ustaw:
   - `mqtt_enabled: true`
   - `mqtt_host: core-mosquitto`
   - `mqtt_port: 1883`
   - `mqtt_username` / `mqtt_password`: dane dedykowanego użytkownika MQTT
   - `mqtt_base_topic: zigbee2mqtt` (albo faktyczny base topic z konfiguracji Zigbee2MQTT)
   - `openbeken_enabled: true`, jeśli używasz OpenBeken
   - `tuya2mqtt_enabled: true` + `tuya2mqtt_base_topic: tuya2mqtt`, jeśli na brokerze działa bridge tuya2mqtt
5. W Zigbee2MQTT pozostaw obecny koordynator USB. Najlepiej używać trwałej ścieżki `/dev/serial/by-id/...`, nie numeracji `/dev/ttyUSB0`, która może się zmienić po restarcie.
6. Zapisz konfigurację i zrestartuj dodatek DomNaPstryk Agent.
7. W panelu administratora użyj przy instalacji przycisków **Zigbee status**, **Zigbee inventory**, **Canonical inventory** i **OpenBeken status**. Poprawny edge hub raportuje `connected`, `bridge_online` oraz niezerową liczbę urządzeń.
8. Test niezależności: zrestartuj sam **Home Assistant Core** (nie cały host) i sprawdź sterowanie urządzeniem Zigbee/OpenBeken z panelu. Dodatki HAOS zwykle działają podczas restartu Core, więc natywna ścieżka MQTT powinna nadal działać.

### Granice niezależności

Ten etap daje niezależność od **HA Core**, ale nie od całego hosta HAOS/Supervisora, zasilania, sieci ani samego koordynatora USB. Awaria całej maszyny nadal wyłącza sterowanie. Nie wymaga jednak drugiego adaptera Zigbee, przestoju sieci ani ponownego parowania urządzeń.

### Hardening MQTT opcjonalny

Jeżeli na brokerze działa więcej integracji, można ograniczyć konto edge ACL-em Mosquitto do potrzebnych topiców, np. `zigbee2mqtt/#`, `tuya2mqtt/#`, `obk/#` i `cmnd/obk/#`. ACL wymaga włączenia `customize` w dodatku Mosquitto i utrzymania reguł także dla `homeassistant`/`addons`, dlatego najpierw przygotuj i przetestuj konfigurację na kopii. Nie wyłączaj dostępu produkcyjnych integracji bez testu.

## Ręczna konfiguracja proxy / przywracanie backupu

Przed każdą automatyczną zmianą dodatek tworzy kopię zapasową:
* **Home Assistant 2026.8+**: `/homeassistant/.storage/http.bak-domnapstryk` (ustawienia proxy możesz też zmienić ręcznie w **Ustawienia -> System -> Sieć -> Serwer HTTP / Reverse Proxy**).
* **Starsze wersje HA (< 2026.8)**: `/homeassistant/configuration.yaml.bak-domnapstryk`.
