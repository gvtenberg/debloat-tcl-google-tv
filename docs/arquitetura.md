# File map

**Sections**: Scripts and lists · Documentation · Local only (not in git)

## Scripts and lists

The list of scripts and package lists, with what each one does, is in the "📁 Estrutura" section of `README.md` (keep it there, not here).

## Documentation

- `README.md` – main guide in Portuguese, for non-IT readers. `README.en.md` – English translation.
- `CLAUDE.md` – instructions for Claude.
- `docs/melhorias-futuras.md` – Status and ideas · `docs/historico.md` – history by date.
- `TESTES-PENDENTES.md` – source of the test cards (GitHub issues).
- `.github/workflows/testes.yml` + `.github/scripts/` – create/close the cards, read results (`ler-resultados.js`), delete resolved tests (`apagar-testes.js`).
- `.claude/commands/testes.md` – the `/testes` command.

## Local only (not in git)

- `backup/` – TV state backups and the Key Mapper backup (`.ab`): device-specific.
- `SobreTV.jpg`, `Screenshot.png` – photos with device data or third-party images.
- `*.apk`, `apks/` – downloaded binaries (not redistributed).
