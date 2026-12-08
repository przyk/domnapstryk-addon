# Changelog

## 0.3.1
- Nowa komenda zdalna `update_entity` (aktualizacje HA z panelu, `update.install`).
- Agent raportuje swoją wersję (`agent_version`) do panelu.

## 0.3.0
- Automatyczne parowanie bez kopiowania tokena (filtr IP + 4-znakowy kod fallback w logach).
- Automatyczna konfiguracja `trusted_proxies` (`172.30.32.0/23`) z obsługą HA 2026.8+ (`.storage/http`) oraz starszych wersji (`configuration.yaml`), z backupem i rollbackiem.
- `agent_token` jest teraz opcjonalny (`password?`).

## 0.2.0
- Obsługa tunelu zwrotnego `frpc` i profilu AppArmor.
