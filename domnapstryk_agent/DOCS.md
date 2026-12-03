# DomNaPstryk Agent — Dokumentacja

Dodatek zapewnia zdalną diagnostykę stanu instalacji Home Assistant oraz opcjonalny, szyfrowany tunel zdalnego dostępu dla systemów objętych opieką **DomNaPstryk**.

## Konfiguracja opcji

* **Adres panelu (`panel_url`)** — adres HTTPS serwera serwisowego (domyślnie `https://domnapstryk.pl`). Połączenia nieszyfrowane (`http://`) są odrzucane.
* **Token agenta (`agent_token`)** — jednorazowo wygenerowany w panelu token przypisany do Twojej instalacji.
* **Interwał raportowania (`interval_s`)** — częstotliwość wysyłania raportu stanu w sekundach (domyślnie `60`).

## Zdalny dostęp przez tunel HTTPS (opcjonalnie)

Jeżeli w panelu DomNaPstryk włączysz tunel zdalnego dostępu (np. `twojdom.ha.domnapstryk.pl`), Home Assistant wymaga jednorazowego wpisania sieci wewnętrznej dodatków HAOS jako zaufanego serwera proxy (`trusted_proxies`).

Dodaj do pliku `/config/configuration.yaml` w Home Assistant:

```yaml
http:
  use_x_forwarded_for: true
  trusted_proxies:
    - 172.30.32.0/23
    - 127.0.0.1
```

Po zapisaniu zmian zrestartuj Home Assistant (**Ustawienia → System → Uruchom ponownie**).

## Bezpieczeństwo

* Komunikacja odbywa się wyłącznie ruchem wychodzącym (TLS) — nie wymaga przekierowania portów na routerze.
* Proces działa na nieuprzywilejowanym koncie (`uid 10001`) pod kontrolą profilu **AppArmor**.
* Logowanie do interfejsu Home Assistant przez tunel nadal wymaga pełnego uwierzytelnienia kontem użytkownika HA (wraz z 2FA).
