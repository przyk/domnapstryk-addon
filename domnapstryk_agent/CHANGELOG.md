# Historia zmian

## 0.2.0
- Zmiana nazwy i identyfikatora na **DomNaPstryk Agent** (`domnapstryk_agent`).
- Hardening kontenera: separacja uprawnień (`su-exec` na `uid 10001`), `tini` jako proces init oraz dedykowany profil **AppArmor**.
- Wymuszenie połączeń `https://` do panelu oraz szyfrowania TLS dla tunelu `frpc`.
- Przekazywanie sekretów tunelowych przez izolowane środowisko procesu bez zapisu w jawnym tekście na dysku.

## 0.1.0
- Pierwsza wersja agenta diagnostyki i komend serwisowych.
