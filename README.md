# DomNaPstryk — Repozytorium dodatków Home Assistant

Oficjalne repozytorium dodatków (Add-ons) dla instalacji **Home Assistant OS** objętych zdalną opieką serwisową **[DomNaPstryk](https://domnapstryk.pl)**.

[![Dodaj repozytorium do mojego Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fprzyk%2Fdomnapstryk-addon)

## Szybka instalacja

Kliknij powyższy przycisk **Add repository to My Home Assistant**, aby automatycznie dodać repozytorium do swojego systemu, lub dodaj je ręcznie:

1. Otwórz swój Home Assistant i przejdź do **Ustawienia → Dodatki → Sklep z dodatkami**.
2. Kliknij menu **⋮** (prawy górny róg) → **Repozytoria**.
3. Wklej adres tego repozytorium i kliknij **Dodaj**:
   ```text
   https://github.com/przyk/domnapstryk-addon
   ```
4. Zainstaluj dodatek **DomNaPstryk Agent** (gotowy obraz multi-arch `aarch64` / `amd64` pobierany bezpośrednio z rejestru kontenerów).
5. W zakładce **Konfiguracja** wklej swój indywidualny `agent_token`, zapisz zmiany i uruchom dodatek.

## Architektura bezpieczeństwa i prywatność

Dodatek został zaprojektowany zgodnie z zasadą minimalnych uprawnień (*least privilege*):

* **Wyłącznie ruch wychodzący (outbound TLS):** instalacja nie wymaga otwierania żadnych portów na routerze klienta ani publicznego adresu IP.
* **Izolacja kontenera:** proces agenta działa na nieuprzywilejowanym koncie użytkownika (`uid 10001`), bez dostępu do hosta, bez flag `privileged`, `docker_api` czy `host_network`, pod kontrolą dedykowanego profilu **AppArmor**. Do rejestracji urządzeń Tuya add-on ma `hassio_api` z rolą `manager` — wyłącznie po to, by zaktualizować i zrestartować add-on DomNaPstryk Tuya2MQTT.
* **Ochrona poświadczeń:** opcje startowe są wczytywane jednorazowo do pamięci i natychmiast usuwane z katalogu tymczasowego; sekrety tunelowe przekazywane są wyłącznie przez izolowane środowisko procesu potomnego (nigdy w jawnym tekście na dysku), a logi podlegają automatycznej redakcji.
* **Zakres diagnostyki:** dodatek raportuje wyłącznie parametry techniczne instalacji (wersję HA, liczbę encji, encje niedostępne `unavailable`, oczekujące aktualizacje oraz komunikaty z modułu Repairs). Nie pobiera historii stanów, nagrań z kamer ani haseł użytkowników Home Assistanta.

## Licencja i bezpieczeństwo

* Oprogramowanie własnościowe **DomNaPstryk** — szczegóły w pliku [LICENSE](./LICENSE).
* Zgłaszanie podatności bezpieczeństwa opisano w pliku [SECURITY.md](./SECURITY.md).
