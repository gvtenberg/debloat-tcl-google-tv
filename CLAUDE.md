# CLAUDE.md

**Sections**: Language · Economical reading · Documentation · How we work · Who the user is · Reply after changing things · Tests · Version and git · Commands · Conventions · Known pitfalls

Guide for debloating a TCL TV with Google TV (Android TV 11, 32-bit, 2 GB RAM) from the computer via ADB over the network, without root. No build and no version number (for now). General rules: `~/.claude/CLAUDE.md`.

## Language

- Chat, choice-window questions and `docs/` in plain English.
- Portuguese: `README.md` (main guide, for non-IT readers), `TESTES-PENDENTES.md`, script messages and comments, package descriptions in `listas/`.
- `README.en.md` is the English translation and follows every change in `README.md`.

## Economical reading

- At the start do not read `docs/` or `TESTES-PENDENTES.md`. To resume: only the "Status" section of `docs/melhorias-futuras.md`.
- The READMEs are long: search the `##` title with `grep`, do not read them whole.

## Documentation

- **Public repository:** never put private data in git: real IPs, MAC, serial number, Wi-Fi or router names, e-mail, photos of third parties (`SobreTV.jpg` and `Screenshot.png` are in `.gitignore`). Use example IPs (`192.168.1.50`). Device-specific details go to Claude's local memory.
- `docs/arquitetura.md` (file map) · `docs/melhorias-futuras.md` (Status + ideas) · `docs/historico.md` (one or two lines per change, with date).
- When changing a script, list or behavior: update the README (both languages) and the Status in the same commit.

## How we work

- Every change on the TV must be reversible (`pm disable-user`, `pm uninstall -k --user 0`); never wipe partitions or data.
- Ask in the chat before installing any app. Prefer open source from the official release (GitHub), with SHA-256 checked.
- Never type passwords, log in, sign up or accept terms of use for the user.
- The network uses Pi-hole: warn when a connection may be blocked by it.
- Small specs (`docs/specs/`) only if a big change comes up; today the work goes in "stages" recorded in the history.

## Who the user is

Not from IT: plain language, exact commands to type and the click path on the TV remote.

## Reply after changing things

**What changed** (short) · **What I tested** (one line) · **Tests**: number and title only. Say which commits were made and that nothing was pushed.

## Tests

- Manual tests are GitHub cards (issues): the Action `.github/workflows/testes.yml` creates one card per new test in `TESTES-PENDENTES.md` and closes those that leave the file (only after a push). `/testes` reads the cards (`node .github/scripts/ler-resultados.js`) and deletes resolved ones (`node .github/scripts/apagar-testes.js T03`).
- `TESTES-PENDENTES.md` is only the source of the cards, in Portuguese, compact: "## seção", "> antes" (optional), "### Tnn – título", "F: o que fazer", "E: o que deve acontecer"; question: "### Pn – título" + "?: pergunta". Never read it whole; search `### Tnn`.
- Never delete a test without "Passou" on the card or the user's OK in the chat; new numbers only, never reused, appended at the end.
- Test on the real TV over ADB before asking the user to test; no screenshots unless asked.

## Version and git

- No version number: commits as "type: short summary" (`feat`, `fix`, `docs`, `chore`…); date in `docs/historico.md`.
- Commit only after the user confirms the TV is working. Never `git push` without being asked.

## Commands

- Connect: `adb connect <IP>:5555` · scripts: `TV_IP=<IP> ./scripts/<script>.sh`
- Reboot the TV from the computer: `adb -s <IP>:5555 reboot` (the remote has no restart option).
- Check the scripts: `bash -n scripts/*.sh`

## Conventions

- Scripts in `scripts/` use `scripts/comum.sh` and the `TV_IP` variable.
- Package lists in `listas/`: one package per line, `# [Origem] descrição`; a commented line = app kept.
- The TV's IP may change (DHCP). If `adb connect` fails, look for port 5555 on the local network.

## Known pitfalls

- Do not disable `com.google.android.tv.remote.service` (handles the remote's microphone).
- Do not force-stop Key Mapper (turns off its accessibility service). It needs `APP_AUTO_START` because of `TclAppBoot`.
- Installing or removing a launcher clears the home-screen choice: run `scripts/trocar-launcher.sh` afterwards.
- "Iniciar rápido" (quick start) stays off: each power-on is a full boot, so the log from before it is lost.
