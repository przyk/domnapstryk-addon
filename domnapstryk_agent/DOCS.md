# DomNaPstryk Agent - Dokumentacja

Dodatek zapewnia zdalną diagnostykę stanu instalacji Home Assistant oraz szyfrowany tunel zdalnego dostępu dla systemów podłączonych do **DomNaPstryk**.

## Szybkie uruchomienie (bez kopiowania tokena)

1. Wejdź na `https://domnapstryk.pl/start`, wybierz swoją subdomenę i przejdź do kreatora.
2. Zainstaluj i uruchom dodatek **DomNaPstryk Agent** bez wpisywania tokena.
3. Kreator automatycznie wykryje Twój dom w tej samej sieci Wi-Fi (dla telefonu na LTE użyj 4-znakowego kodu z zakładki **Log** dodatku).
4. Po sparowaniu dodatek sam skonfiguruje zaufane proxy (`172.30.32.0/23`) i zrestartuje Home Assistant.

## Konfiguracja opcji

* **Adres panelu (`panel_url`)** - adres HTTPS serwera serwisowego (domyślnie `https://domnapstryk.pl`).
* **Token agenta (`agent_token`)** - opcjonalny; potrzebny tylko przy ręcznej konfiguracji serwisowej (ma pierwszeństwo przed automatycznym parowaniem).
* **Interwał raportowania (`interval_s`)** - częstotliwość raportu diagnostycznego w sekundach (domyślnie `60`).

## Ręczna konfiguracja proxy / przywracanie backupu

Przed każdą automatyczną zmianą dodatek tworzy kopię zapasową:
* **Home Assistant 2026.8+**: `/homeassistant/.storage/http.bak-domnapstryk` (ustawienia proxy możesz też zmienić ręcznie w **Ustawienia -> System -> Sieć -> Serwer HTTP / Reverse Proxy**).
* **Starsze wersje HA (< 2026.8)**: `/homeassistant/configuration.yaml.bak-domnapstryk`.
