# Changelog

## 0.3.52
- **hOn: opóźnione zdarzenie otwartych drzwi** — zdarzenie `door_open` jest emitowane dopiero po 180 sekundach ciągłego otwarcia drzwi; zamknięcie wcześniej anuluje oczekujący alert, więc krótkie otwarcie lodówki nie powoduje powiadomienia.

## 0.3.51
- **Sterowanie: akceptacja numerycznych wartości `mode` w `set`** — walidatory danych kontrolnych traktowały `mode` jak stringowy enum Zigbee, więc numeryczne tryby MIoT Xiaomi/Viomi (0/1/2) odrzucano z błędem 400 zanim dotarły do urządzenia. Klucz `mode` akceptuje teraz skończone liczby; semantykę per-źródło nadal wymuszają plany.

## 0.3.50
- **Xiaomi Home: usługi preset wyłączone z dopasowania właściwości kanonicznych** — endpointy `prop/get`/`prop/set`/`action` w odpowiedziach plain JSON (bez koperty RC4) są obsługiwane jak w referencyjnym kliencie mijia-api, a usługi typu preset nie podmieniajają już dopasowania właściwości kanonicznych (np. włącznik/wyłącznik oczyszczacza powietrza).

## 0.3.49
- **Xiaomi Home: akceptacja plain-JSON odpowiedzi miotspec** — część endpointów Xiaomi odpowiada na `prop/get`, `prop/set` i akcje zwykłym JSON-em zamiast koperty RC4; agent odrzucał to jako „invalid encrypted Xiaomi response", przez co oczyszczacze powietrza widniały, ale nie reagowały na sterowanie. Agent parsuje teraz odpowiedź jako JSON z fallbackiem na RC4, wysyła `datasource=1` na `prop/get` i akceptuje payloady słownikowe oraz `code=1` (zaakceptowane asynchronicznie).

## 0.3.48
- **Mostek Matter jako dodatek HAOS** — nowa opcja `local_api_token_share` (domyślnie wyłączona) zapisuje token host-local API do `/share/domnapstryk/local_api_token` (0600), a add-on montuje katalog `share` z uprawnieniami zapisu. Dzięki temu dodatek DomNaPstryk Matter Bridge może autoryzować się w lokalnym API agenta bez ręcznego kopiowania tokenu. Plik jest publikowany przy starcie agenta; dodatek Matter czyta go przy każdym żądaniu, więc rotacja tokenu nie wymaga restartu mostka.

## 0.3.47
- **Home Connect: naprawione otwieranie strony logowania OAuth** — domyślne scope używają prawidłowych kolumn macierzy API (`IdentifyAppliance Monitor Control Settings`) zamiast nieobsługiwanych nazw wierszy urządzeń, które powodowały odrzucenie authorize przed loginem. Opcjonalne `homeconnect_scopes`/`HOME_CONNECT_SCOPES` pozwala zawęzić zakres. Status integracji eksponuje `credentials_configured` i `redirect_configured`, a aplikacja pokazuje instrukcję konfiguracji add-onu oraz przyciski ponownego otwarcia i skopiowania linku logowania. Android akceptuje też powrót przez deep-link `domnapstryk://homeconnect`.
- **eWeLink: nazwy kanałów przełączników wielogangowych** — agent odczytuje `tags.ck_channel_name` z chmury CoolKit i przekazuje je jako `state.channel_names`; nazwy przetrwują aktualizacje websocket, a karta urządzenia pokazuje je zamiast generycznego „Gniazdo N".

## 0.3.46
- **Nowa integracja: Bosch Home Connect (AGD)** — logowanie OAuth2 kontem Bosch Home Connect przez przeglądarkę systemową (aplikacja deweloperska na developer.home-connect.com, `homeconnect_client_id`/`homeconnect_client_secret`/`homeconnect_redirect_uri` w opcjach add-onu lub env `HOME_CONNECT_*`). Agent obsługuje redirect `/api/v1/homeconnect-cloud/callback` bez tokenu i zwraca stronę HTML z deep-linkiem do aplikacji. Sesje w `homeconnect_sessions.json` (0600, same tokeny OAuth). Urządzenia `hc:<haId>` w kanonicznym rejestrze; sterowanie: zasilanie (PowerState), start/pauza/wznowienie/zatrzymanie programów (`programs/active` + `BSH.Common.Command.*`), ustawienia przez `set`. Stan urządzeń (operacja, program, opcje, pozostały czas, drzwi, zdalny start) spływa przez `/api/v1/devices/state`. W aplikacji: kreator logowania OAuth, dedykowana karta z wyborem programu i przyciskami cyklu życia.

## 0.3.45
- **hOn: wyłączanie klimatyzatora przez `stopProgram`** — akcja zasilania `off` nie ustawia już tylko flagi `settings.onOffStatus` (która tylko „piknęła" bez wyłączenia), lecz wysyła właściwą komendę programową zgodnie z oficjalną integracją hOn.
- **Xiaomi Home: naprawiony parser specyfikacji MIoT** — prawdziwe URN-y (`urn:miot-spec-v2:...`) są poprawnie parsowane, więc właściwości i akcje urządzeń są odnajdywane; oczyszczacze powietrza mają pełny stan i sterowanie (zasilanie, wentylator, tryby, jasność, wilgotność docelowa, jonizator/UV/blokada dzieci, temperatura, wilgotność, PM2.5, jakość powietrza, żywotność filtra), a odkurzacze status, baterię, błąd i akcje start/pause/stop/dock/locate. Agent eksportuje zakresy, kroki i listy opcji trybów (`controls`) oraz `available_actions`.
- **eWeLink: poprawiona tabela UIID i clamp kanałów** — mapowanie przełączników/gniazdek dopasowane do referencji SonoffLAN, liczba kanałów jest walidowana.
- **Aplikacja: dedykowana karta XiaomiDeviceCard** — podsumowanie stanu, suwaki wg zakresów ze specyfikacji MIoT, chipy trybów i przyciski akcji odkurzacza.
- **Aplikacja: odświeżanie stanu natywnych urządzeń w widoku pokoi** — ręczna zmiana stanu (np. wyłączenie klimatyzacji) aktualizuje teraz status w UI, a nie tylko dla aktywnych odkurzaczy.

## 0.3.44
- **Nowa integracja: Roborock Cloud (RRIoT / Hawk)** — logowanie kontem Roborock (e-mail + hasło z kodem weryfikacyjnym), bezpieczne sesje w `roborock_sessions.json` (0600, bez zapisywania hasła), lista urządzeń i pokoi, dekoder map RRMap z renderem PNG, protokół MQTT V1 (AES + ramkowanie + CRC + RPC + pushe DPS). Sterowanie: start/pause/stop/dock/locate, sprzątanie pokoi i stref, siła ssania, poziom wody, trasa mopowania, blokada dzieci, DND, suszenie mopa, liczniki części eksploatacyjnych. Urządzenia `roborock:<did>` w kanonicznym rejestrze, endpointy `/api/v1/roborock-cloud/*`, powiadomienia o zdarzeniach (clean_finished, wash_finished, error, maintenance). Urządzenia A01/B01 widoczne w inwentarzu, ale sterowanie nimi zwraca „unsupported device".
- **Xiaomi Home: scalanie z encjami HA** — device HA `xiaomi_home` ma teraz silny klucz `id:{region}_{did}` zgodny z agentem, więc urządzenia z integracji HA nie dublują się z natywną integracją DomNaPstryk.
- **eWeLink: podwójne włączniki (multi-outlet)** — karta urządzenia pokazuje osobne przełączniki dla każdego gniazdka zamiast traktować urządzenie jako pojedyncze.

## 0.3.43
- **hOn: naprawiony błąd `Missing mandatory parameter in object device` (scmdmo)** — żądania `/commands/v1/send` wysyłały obiekt `device` z polem `os`, podczas gdy API komend wymaga `mobileOs` (logowanie może pozostać z `os`, zgodnie z pyhOn). Agent używa teraz `_device_payload(mobile=True)` dla payloadu komend.

## 0.3.42
- **hOn: payload `send` zgodny z pyhOn** — agent wysyła teraz wszystkie zadeklarowane parametry jako stringi (wartości nieustawione domyślnie `"0"`, wcześniej pomijane), dołącza pełny blok `ancillaryParameters` (bez `programRules`) i przy `resultCode != "0"` lub HTTP ≥400 zwraca szczegóły błędu z odpowiedzi API zamiast samego statusu.
- **Aplikacja: logowanie Xiaomi Home bez skanera** — kreator dodawania urządzenia Xiaomi pokazuje przyciski „Otwórz stronę logowania" i „Kopiuj link" dla `loginUrl`, więc sesję da się potwierdzić w zwykłej przeglądarce, gdy brak dedykowanego skanera.

## 0.3.41
- **Hardening integracji chmurowych** — moduły Xiaomi Home, eWeLink, hOn i Dreame mają rozdzielone nazwy globalne (wcześniej w skompilowanym single-file agencie kolidowały między sobą). URL-e logowania i API są walidowane (tylko HTTPS, dozwolone domeny, bez userinfo i przekierowań na obce hosty), a sesje na dysku zapisywane są atomowo z trybem 0600.
- **Xiaomi Home** — poprawione rozpoznawanie stanu online (string `"false"` nie oznacza już online), sanityzacja sesji wczytywanych z dysku, walidacja akcji odkurzaczy i wartości parametrów, propagacja błędów auth do `needs_relink`.
- **eWeLink** — ścisła walidacja hostów API i kanału websocket CoolKit, czyszczenie hasła przed requestem, bezpieczniejszy zapis i sanityzacja sesji, timeout/deadline w `list_devices`.
- **hOn** — naprawiony payload `send` i sterowanie zasilaniem przez program (`27aa8a9`).
- **Panel** — rozdzielone skale `color_temp`/`brightness` per źródło: eWeLink 0–100, Xiaomi/Zigbee/HA 150–500 mired; wcześniej eWeLink odrzucał poprawne wartości i akceptował błędne.
- **Aplikacja** — karty Roborock/Bosch: obsługa płaskich list pokoi, stringowych ID i duplikatów, walidacja baterii/progresu (NaN), blokada sterowania niedostępnych urządzeń.

## 0.3.40
- **hOn: uniwersalny schemat sterowania dla dowolnego urządzenia** — `state.parameter_specs` nie jest już ograniczony do klimatyzatora i lodówki; agent buduje go dynamicznie z odpowiedzi `/commands/v1/retrieve` dla każdego typu urządzenia i każdego parametru (`range`/`enum`/`fixed`). Stan udostępnia też `parameter_commands` (komenda i kategoria właściciela parametru), `parameter_defaults` oraz `program_parameters` (parametry dostępne dla każdego programu `startProgram`).
- **hOn: generyczne sterowanie parametrami i programami w aplikacji** — karta urządzenia renderuje kontrolki z dowolnego schematu hOn: suwaki dla `range`, przełączniki dla wartości 0/1, chipy/dropdowny dla `enum`, a parametry `startProgram` są zbierane jako opcje programu i wysyłane razem z akcją Start. Klimatyzator i lodówka zachowują dotychczasowe dedykowane widoki, a ich dodatkowe parametry trafiają do sekcji „Pozostałe ustawienia”.
- **hOn: sterowanie bez zaszytych nazw komend** — akcja `set` bez `command` wybiera komendę, która deklaruje podane parametry (`settings`, `setParameters` lub modelowa komenda urządzenia); flagi zasilania inne niż `onOffStatus` (`onOff`, `powerStatus`, `power`) też są rozpoznawane.
- **Panel: dłuższe listy i słowniki w stanie urządzeń** — kanoniczny rejestr nie ucina już list do 40 pozycji ani słowników do 80 kluczy, więc pełne listy programów hOn i schematy sterowania docierają do aplikacji (cały payload inwentarza nadal ma limit 768 kB).

## 0.3.39
- **hOn: naprawiony błąd metadanych `appliance model: hOn API error 400`** — model urządzenia i `applianceOptions` są teraz brane z odpowiedzi `/commands/v1/retrieve` (tak jak w upstream pyhOn) zamiast z wycofanego/awaryjnego endpointu `appliance-model`; gdy endpoint nadal zwróci 400, brak metadanych opcjonalnych nie zatruwa już statusu urządzenia, a `last_error` jest czyszczony po udanym odświeżeniu.
- **hOn: statystyki klimatyzatora i schemat sterowania w stanie urządzenia** — `state.statistics` uzupełnia dane z parametrów urządzenia (`totalElectricityUsed`, `totalWorkTime`, `power`), bo endpoint statystyk zwraca dla AC pusty obiekt; `state.parameter_specs` udostępnia aplikacji zakresy/kroki i listy wartości dla temperatury, trybów, wentylacji, nawiewu i stref lodówki.
- **hOn: lodówka nie jest już błędnie offline przy świeżym shadow** — status połączenia porównuje czas `lastConnEvent` z czasem ostatniej aktualizacji parametrów shadow; świeższe dane shadow oznaczają urządzenie online, a przy faktycznym offline dane z shadow zostają widoczne wraz z czasem ostatniej aktualizacji.
- **Aplikacja: pełne UI karty hOn** — klimatyzator ma sterowanie temperaturą, trybem, wentylacją, nawiewem, funkcjami dodatkowymi i statystykami; lodówka pokazuje trzy strefy temperatur, tryby (Super Cool/Super Freeze/Auto-Set/Wakacje), drzwi, filtr wody i pozostałe programy. Sterowanie parametrami przechodzi przez agenta i panel jako walidowany blok `parameters` (`settings` / `startProgram` / `stopProgram`).

## 0.3.38
- **hOn: agent sam rozwiązuje nazwę programu na pełną kropkowaną kategorię** — `startProgram` przyjmuje teraz zarówno pełną ścieżkę (`PROGRAMS.WM_WD.COTTONS`), jak i gołą nazwę programu (`COTTONS`) lub inną postać rozpoznawalną po ostatnim segmencie; agent mapuje ją na kanoniczną kategorię przed wysłaniem `programName`/`prStr`, więc starsze klienty i ulubione programy nie dostają już HTTP 400.
- **hOn: lista programów bez sztucznego limitu 40** — picker udostępnia wszystkie kategorie `startProgram` (do limitu parsera 200), więc pralki z rozbudowaną ofertą `iot_wash_*` nie tracą pozycji.

## 0.3.37
- **hOn: programy sterowania wysyłane pełną kropkowaną ścieżką kategorii** — chmura hOn odrzucała `programName` w postaci samej nazwy programu (np. `COTTONS`) błędem HTTP 400; agent zachowuje teraz pełną ścieżkę z payloadu `retrieve` (np. `PROGRAMS.WM_WD.COTTONS`) i udostępnia programy jako `{name, code}` — `name` to czytelna ostatnia sekcja, `code` pełna nazwa do sterowania. Walidacja `program`/`program_name`/`category` w agent local API i panelu przyjmuje nazwy z kropkami.

## 0.3.36
- **hOn: urządzenia nie są już pomijane na ścieżce host-local**: `HonCloudSessionManager` implementuje `cached_inventory()` (jak menedżery dreame/tuya/z2m), więc urządzenia hOn pojawiają się w `/api/v1/devices` agenta i są sterowalne z aplikacji — wcześniej były po cichu odrzucane przez `try/except` w `_devices()`.
- **hOn: adresy MAC wysyłane do API dokładnie tak, jak zwróciło je chmurowe listowanie urządzeń** — chmura dopasowuje urządzenia po dosłownym `macAddress`, a agent wysyłał znormalizowaną postać.
- **hOn: diagnostyka pustych odpowiedzi API**: odrzucone `resultCode` z `/commands/v1/retrieve` oraz błędy HTTP per-etap (commands/attributes/statistics) są logowane i udostępniane przez `status_snapshot().last_error` → heartbeat → panel, zamiast objawiać się pustymi `parameters`/`commands` bez przyczyny.

## 0.3.35
- **hOn: poprawione logowanie** — agenty chmurowe hOn używają przeglądarkowego user agenta, bo Salesforce odrzucał inne agenty zdegradowaną stroną błędu Aura bez bootstrap JSON `fwuid` (logowanie kończyło się „Can't open login page").

## 0.3.34
- **hOn: poprawione kodowanie parametrów logowania OAuth** — podwójne enkodowanie `redirect_uri` i `response_type` psuło flow Salesforce.

## 0.3.33
- **Dreame: mapa z położeniem odkurzacza, ścieżką i stacją**: `render_png` rysuje teraz na renderowanym PNG nakładki — polilinię sprzątanej ścieżki (z typem kreski `L` = line-to, przerwy `M`/`W`/`S`), marker robota z kierunkiem jazdy oraz marker stacji dokującej — tym samym układem współrzędnych co siatka i z uwzględnieniem rotacji mapy. `MapPoint` zachowuje typ kreski, a cache klucza PNG obejmuje robot/ścieżkę/stację, więc położenie i ścieżka odświeżają się na żywo podczas sprzątania.

## 0.3.32
- **Haier hOn: wybór programu i zasilanie klimatyzacji**: snapshot stanu urządzenia udostępnia listę programów `startProgram` (kategorie komendy), a `start` przyjmuje `program`/`category` w danych — aplikacja pokazuje picker programów na karcie pralki/suszarni. Akcje `turn_on`/`turn_off` mapują się na flagę `onOffStatus` w komendzie `settings` (klimatyzatory), a `send()` składa pełny blok parametrów z aktualnych wartości zgłaszanych przez urządzenie zamiast domyślnych ze schematu — przełączanie zasilania nie resetuje temperatury i trybu.

## 0.3.31
- **Dreame: polskie nazwy pokoi z mapy**: typy segmentów mapy odkurzacza (`SEGMENT_TYPE_NAMES`) oraz domyślne nazwy `Pokój {id}` są lokalizowane po polsku po stronie agenta — nazwy docierają gotowe do aplikacji, strony mapy i `map_segments` w stanie urządzenia. Nazwy własne nadane w aplikacji Dreame (`custom_name`) pozostają bez zmian.

## 0.3.30
- **Dreame: pełna zgodność protokołu map z referencją Tasshack/dreame-vacuum**: `iotstatus/props` wysyła teraz `keys` jako string `"6.3,6.8"` i normalizuje odpowiedź listową chmury; `REQUEST_MAP` poprawnie parsuje koperty `OLD_MAP_DATA` (`piid=13`: `"0,<raw>"` / `"1,<object>,<klucz>"`), ponawia żądanie z parametrem `time` po odpowiedzi `ROBOT_TIME` (`piid=5`) i ma deterministyczny fallback nazwy obiektu `model/uid/did/0`. `MAP_LIST` obsługuje pole `angle`, `mapobj`, zwykły string oraz odczyt `6.8` z `iotstatus/props`, a zdarzenia MQTT `6.1/6.3/6.8` natychmiast odświeżają mapę. `decode_map_partial` uzupełnia padding base64 i usuwa białe znaki.
- **Zmienna pokoju w trybie LAN**: lokalne API `/api/v1/devices` udostępnia `panel_device_id` z lustra kanonicznego rejestru panelu, a aplikacja używa go (oraz ostatniego segmentu `binding.topic`) do dopasowania urządzeń Zigbee2MQTT/OpenBeken/Dreame/Tuya przy `PATCH` zmiany pokoju — wcześniej `external_id` (friendly_name/client_id) nie pokrywał się z `ieee`/`mac` w panelu.
- **Dreame: ustawienia techniczne end-to-end**: `dnd` (tryb ciszy) dołączył do właściwości zapisywalnych, a zakres `wetness_level` poszerzono do 0-500 (właściwość analogowa sięgająca ~400 przy trasach custom cleaning). Whitelisty lokalnego API i panelu przyjmują `dnd` jako boolean, a karta odkurzacza w aplikacji zyskała sekcję „Ustawienia techniczne": przełączniki (blokada dzieci, tryb ciszy, wznów po dokowaniu, wzmocnienie na dywanie, tryb własny, mop w stacji), wybór poziomu mycia mopa i suwak mokrości mopa.

## 0.3.29
- **Dreame: porcjowanie `get_properties`, 4-stopniowe pobieranie mapy i segmenty pokoi**: zapytania `get_properties` są dzielone na paczki zgodne z limitem protokołu MIoT (maks. 15 właściwości, maks. 10 dla pól bulk `MAP_LIST`/`AUTO_SWITCH_SETTINGS`/`CLEANING_PROPERTIES`), dzięki czemu odczyt liczników eksploatacji (`maintenance`) oraz statystyk działa niezawodnie, a błąd pojedynczej paczki nie kasuje reszty stanu. Rozbudowano pobieranie mapy o zapisane mapy z `MAP_LIST` (`decode_saved_map` dla inline `map` oraz `rismobj`), przetwarzanie odpowiedzi `out` z `REQUEST_MAP`, odczyt `OBJECT_NAME` (`6.3`) przez `iotstatus/props`, poprawione payloady `getDownloadUrl` (bez `uid`) i `getOss1dDownloadUrl` (bez wiodącego `/`) oraz `siid`/`piid` jako stringi w `iotstatus/history`. Mapa odświeża się już w pierwszym cyklu po starcie, zwraca bezpieczny kod przyczyny `reason` przy braku danych, a widoczne segmenty pokoi są eksportowane do `state.map_segments`.
- **Natychmiastowe odświeżanie rejestru kanonicznego**: dodano komendę `refresh_canonical_registry`, aby zmiana pokoju urządzenia kanonicznego w panelu od razu aktualizowała lokalny cache hosta LAN bez czekania 300 s.

## 0.3.28
- **Dreame: protokół, mapa, reset liczników i bezpieczeństwo**: naprawiono podwójny padding PKCS7 w nagłówku `dreame-rlc`, zapis odświeżonych tokenów OAuth oraz odcisku `vs`, deduplikację sesji, sprawdzanie błędów listowych w `set_properties`, domyślny poziom wody `1` w sprzątaniu segmentów i host MQTT dla Mova/Trouver. Naprawiono odpytywanie historii `MAP_DATA` (jednostka sekund i sortowanie chronologiczne), pobieranie `OBJECT_NAME` (`getOss1dDownloadUrl` z ponawianiem po błędzie), drenaż kolejki klatek P, orientację/podświetlenie/cache PNG oraz natychmiastowe odświeżanie liczników eksploatacyjnych po akcji `reset`. Usunięto deadlock przy zatrzymywaniu kanału MQTT pod lockiem i dodano ochronę SSRF + limit 10 MB w `get_file()`.
- **Lokalne API (`:8124`)**: dodano walidację `cleangenius`/`cleangenius_mode`, zamykanie połączenia keep-alive przy zbyt dużym lub błędnym `Content-Length` (HTTP 413/400 bez desynchronizacji 501), bezpieczne porównywanie bajtów UTF-8 w nagłówku `Authorization`, atomowe tworzenie tokenu (`0600`), lekki rate-limit błędów autoryzacji i wymuszeń mapy, obsługę kolorów hex `#RRGGBB` z zachowaniem jasności HSB oraz blokadę adresów WAN/loopback przy ręcznej rejestracji Tuya.
- **Tuya i pakowanie edge/HAOS**: atomowy zapis `devices.conf` z lockfile (`flock`), pomijanie zapisu przy 0 nowych urządzeń, maskowanie dynamicznych tokenów/kodów w błędach, bezpieczny parser JSON5 dla zagnieżdżonych `dps` i komentarzy przed `]`, transliteracja polskich znaków, normalizacja jasności `0..100` <-> `0..254`, wyznaczanie typu urządzenia i usuwanie wyczyszczonych urządzeń po pustym retained `status`. Dodatek `tuya2mqtt` (`0.1.5`) przypięty konkretnym digestem SHA-256 i czyszczący przestarzały `devices.conf` przy starcie.

## 0.3.27
- **Naprawiona mapa i dekodowanie klatek Dreame**: w skompilowanej jednoplatformowej binarce agenta `_dmap()` nie potrafiło rozwiązać `DreameMapTracker` z modułu `dreame_map.py`, przez co każde żądanie mapy zwracało "map support unavailable" — agent ma teraz fallback na proxy globals udostępniające symbole wbudowanego modułu. Dodatkowo `Dockerfile.edge` nie kopiował `dreame_map.py`, więc obraz edge był zepsuty.
- **Poprawione pobieranie nazwy pliku mapy**: `OBJECT_NAME` niesie opcjonalny sufiks `,key` — agent dzieli go raz, żeby poprawnie wydobyć nazwę pliku chmurowego i klucz AES.
- **Odkurzacze Dreame widoczne od razu w kanonicznym rejestrze**: kreator po pobraniu listy urządzeń Dreame natychmiast uruchamia upload inwentarza — wcześniej nowo podpięte odkurzacze nie pojawiały się w kanonicznych urządzeniach do godzinnego odświeżenia.
- **Aplikacja**: urządzenia kanoniczne tylko-natywne (bez encji HA, np. odkurzacz Dreame) nie są już przypięte do karty Ulubione — renderują się na stronach pokoi (lub "Bez pokoju") w trybie HA z tymi samymi kartami i wejściem do mapy Dreame.

## 0.3.26
- **Mapa i wybór pokoju sprzątania odkurzacza**: agent dekoduje dane mapy Dreame (`dreame_map.py`, przeniesiony dekoder z referencji Tasshack/dreame-vacuum) i udostępnia segmenty pokoi, geometrię mapy oraz status czujników przez lokalne API — aplikacja pokazuje mapę i pozwala sprzątać wybrane pokoje.
- **CleanGenius i statystyki urządzenia**: sterowanie automatycznym trybem CleanGenius, podgląd parametrów eksploatacyjnych i bogatsza karta odkurzacza w aplikacji.

## 0.3.25
- **Integracja Dreame Cloud (oficjalne API)**: agent loguje się kontem Dreame/MovaHome/Tineco przez lokalne API (`/api/v1/dreame-cloud/*`), utrzymuje sesje w `dreame_sessions.json` (tryb 0600, do 30 dni) i synchronizuje urządzenia jako natywne źródło `dreame` w kanonicznym rejestrze — bez rootowania i bez integracji HA. Obsługiwane są uniwersalne akcje start/pause/stop/dock/locate, ustawianie parametrów (siła ssania, woda, tryb sprzątania) oraz czyszczenie wybranych segmentów.
- **Powiadomienia zdarzeń odkurzacza**: agent emituje zdarzenia `clean_finished`, `wash_finished`, `error` i `maintenance` w update'ach stanu; panel zapisuje je jako trwałe powiadomienia mobilne (dedupe per użytkownik+urządzenie+zdarzenie).
- **Aplikacja**: kreator podpięcia konta Dreame (logowanie, lista urządzeń, status sesji) oraz dedykowana karta odkurzacza w widokach natywnych i standalone — status sprzątania, bateria, tryb sprzątania, siła ssania i poziom wody.

## 0.3.24
- **Lokalne API hosta odzwierciedla scalony rejestr kanoniczny**: agent pobiera z panelu `GET /api/v1/devices/registry` (po każdym uploadzie inwentarza oraz z TTL 5 min) i dopasowuje natywne urządzenia do wpisów kanonicznych po źródle i external id/topic. Lokalny endpoint `/api/v1/devices` zwraca teraz pokój, nazwę wyświetlaną, powiązania `ha_entity_ids` i źródło `home_assistant` — scalone urządzenia (np. tuya2mqtt w garażu) dostają badgy DomNaPstryk i routing sterowania w aplikacji także w trybie LAN, bez encji HA.

## 0.3.23
- **Lista sesji logowania Tuya w lokalnym API**: `GET /api/v1/tuya-cloud/sessions` zwraca identyfikatory i stan aktywnych sesji QR (potwierdzone sesje przeżywają restart agenta do 30 dni) — bez tokenów i kodów. Umożliwia wznowienie rejestracji urządzeń bez ponawiania logowania w aplikacji Tuya.
- **Automatyczne dopasowanie OpenBeken ↔ Home Assistant naprawione**: nowsze firmware OpenBeken publikuje konfiguracje MQTT discovery z podstawowym topiciem `~` (np. `"stat_t": "~/1/get"`, `"cmd_t": "cmnd/<client>/..."`), a agent rozpoznawał tylko postać `<client>/<key>` — `ha_ids` było zawsze puste i urządzenia nigdy się nie scalały. Agent parsuje teraz wszystkie pola topicowe (`*_t`, `*_topic`, `topic`) oraz `cmnd/`/`tele/`/`stat/` i base topic `~`, więc kanoniczny rejestr scali urządzenia OpenBeken z wpisami HA po identyfikatorach discovery.
- **Puste odpowiedzi `/get` nie kasują już meta pól OpenBeken**: własne puste zapytania agenta (`<client>/ip/get` itd.) wracały przez subskrypcję `+/+/get` i nadpisywały zapamiętane `ip`/`mac`/`host`/`build` pustymi wartościami — meta klucze nie trafiają już do `variables`, a puste payloady są ignorowane.

## 0.3.22
- **Fix błędu Errno 13 po zalogowaniu QR Tuya na HAOS**: agent działa jako nieuprzywilejowany użytkownik, a katalog `/data` add-onu należy do root — zapis `tuya_sessions.json` był odrzucany i cały login kończył się błędem. `run.sh` nadaje teraz `/data` użytkownikowi agenta, a zapis sesji jest best-effort: przy błędzie uprawnień logowanie działa dalej (sesja tylko nie przeżyje restartu agenta).

## 0.3.21
- **Trwałe logowanie Tuya w kreatorze**: potwierdzone sesje logowania QR są zapisywane w `AGENT_DATA_DIR/tuya_sessions.json` (tryb 0600) i przeżywają restart agenta do 30 dni; wyjście z kreatora nie wylogowuje już użytkownika — telefon przechowuje tylko identyfikator sesji w secure storage. Wylogowanie pozostaje jawną akcją.
- Lokalne API zamyka teraz połączenie po odrzuconym żądaniu z nieprzeczytaną treścią — wcześniej pozostałość body była misparsowana jako kolejne żądanie i zwracała HTTP 501.

## 0.3.20
- **Local key Tuya walidowany na dokładnie 16 znaków**: `tuyapi` odrzuca każdy inny klucz (`TypeError: Key is missing or incorrect`) i mostek tuya2mqtt wpadał w crash-loop przy starcie. Rejestracja przez lokalne API (`POST /api/v1/tuya2mqtt/devices`) i przez logowanie QR chmurowe odrzuca teraz nieprawidłowy klucz z czytelnym błędem zamiast zapisywać go do `devices.conf`/`devices_json`; `has_key` na liście urządzeń oznacza tylko klucz o poprawnej długości.

## 0.3.19
- **Logowanie QR Tuya odporne na błędy i nakładające się poll'e**: pobieranie listy urządzeń po potwierdzeniu logowania jest teraz single-flight (wcześniej każdy poll statusu uruchamiał pełne pobranie urządień z chmury Tuya, a nakładające się requesty multiplowały obciążenie API). Błędy sieciowe przy fetchu urządzeń (`Tuya sharing request failed`, `cannot reach Tuya login service`) nie wywracają już sesji — wracają jako `pending` i są ponawiane; sesja wchodzi w `error` tylko przy realnych błędach API Tuya.

## 0.3.18
- **Lokalne API hosta startuje bez skonfigurowanych edge'y MQTT**: wcześniej `local_api` wyłączało się, gdy żaden z brokerów Zigbee2MQTT/OpenBeken/tuya2mqtt nie był skonfigurowany, przez co panel zwracał `local_host_unavailable` i kreator Tuya nie mógł pobrać konfiguracji. Endpointy rejestracji urządzeń Tuya i logowania chmurowego QR nie zależą od MQTT i działają teraz zawsze (przy `local_api_enabled: true`).

## 0.3.17
- **Logowanie kontem Tuya w kreatorze**: lokalne API `:8124` obsługuje `/api/v1/tuya-cloud/*` — logowanie QR kodem z aplikacji Tuya Smart / Smart Life (user code), pobranie listy sparowanych urządzeń z local key i hurtowa rejestracja w tuya2mqtt (jedna aktualizacja `devices.conf`/`devices_json` i jeden restart mostka). Sesje logowania są tymczasowe w pamięci agenta i wygasają same; tokeny nigdy nie są zapisywane ani logowane. Wymaga `cryptography` w obrazie agenta.

## 0.3.16
- Poprawki rejestracji Tuya na HAOS: `hassio_api` + rola `manager` (Supervisor inaczej odrzuca listowanie/restart cudzego add-onu), wykrywanie odpowiedzi `result: error`, `devices_json` ma pierwszeństwo przed `/data/devices.conf`.
- Skompilowany obraz add-onu zawiera teraz `local_api.py`, więc lokalne API `:8124` i endpointy Tuya działają też w buildzie ELF.
- Timeouty Supervisor API skrócone do bezpiecznego budżetu poniżej timeoutu klienta mobilnego; na HAOS `tuya2mqtt` bez `mqtt_host` domyślnie łączy się z `core-mosquitto`.
- Walidacja device id / local key zgodna z formatem Tuya (klucz nie jest obcinany do hex i nie jest zamieniany na małe litery).

## 0.3.15
- **Rejestracja urządzeń Tuya z aplikacji**: lokalne API hosta (`:8124`) obsługuje `GET /api/v1/tuya2mqtt/status`, `GET /api/v1/tuya2mqtt/registered` i `POST /api/v1/tuya2mqtt/devices` — kreator integracji Tuya w aplikacji mobilnej dopisuje device id + local key do `devices.conf` (stack edge, `TUYA2MQTT_DEVICES_CONF`) albo do opcji add-onu `devices_json` przez Supervisor API (HAOS) i restartuje tuya2mqtt.

## 0.3.14
- **Host-local API** (`local_api_*`, port `8124` mapowany na hosta): agent serwuje kanoniczną listę urządzeń i sterowanie natywne (Zigbee2MQTT/tuya2mqtt/OpenBeken) bezpośrednio po LAN lub przez tunel `<subdomena>-api` — aplikacja mobilna omija wtedy przekaźnik panelu. Token bearer generowany automatycznie, wydawany aplikacji przez panel.
- Tunel frpc działa też w trybie standalone i proxy dopisuje drugą subdomenę `-api` dla lokalnego API (wcześniej tunel był wyłączony bez HA UI).

## 0.3.13
- Trzecie natywne źródło MQTT: bridge **tuya2mqtt** (`tuya2mqtt_enabled` / `tuya2mqtt_base_topic`). Agent subskrybuje `<base>/#`, buduje inwentarz z topiców stanu/DPS i steruje przez whitelistowane komendy `<urządzenie>/(command|*_command|DPS/N/command)` — bez Home Assistant Core.
- Fixy tuya2mqtt/edge: awaria białego RGB, blokady stanów, walidacja i hardening setupu.

## 0.3.12
- Tryb `AGENT_MODE=standalone`: agent może działać na hoście bez Home Assistant (native edge: Zigbee2MQTT/OpenBeken + panel).
- W trybie standalone agent może opcjonalnie używać HA (`HA_URL`/`HA_TOKEN` lub `HA_API_BASE`/`HA_TOKEN`) jako źródła inwentarza do dopasowania urządzeń w panelu.

## 0.3.11
- OpenBeken edge nasłuchuje retention `homeassistant/#` i wyciąga z discovery configów mapowanie client-id → identyfikator rejestru HA (`ha_name` w inventory), dzięki czemu panel może scalić natywny i HA widok tego samego urządzenia.
- Przed każdym inventory agent prosi urządzenia OpenBeken o odświeżenie pól self-state (`<client>/<pole>/get` dla ip/mac/host/build/rssi/uptime); odpowiedzi na tematach `<client>/<pole>/get` są traktowane jak pola meta.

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
