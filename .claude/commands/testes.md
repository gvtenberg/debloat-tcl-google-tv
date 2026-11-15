I have updated the tests. $ARGUMENTS

1. Read the GitHub cards: `node .github/scripts/ler-resultados.js` (shows only the marked or commented ones). **Do not read the whole `TESTES-PENDENTES.md`**; if you need a test's text, search `### T12` and read only that block.
2. "passou" (passed): delete it with `node .github/scripts/apagar-testes.js T03 T05` (the script checks the count). A comment with a new idea goes to `docs/melhorias-futuras.md`.
3. "falhou" (failed): read the comments, check the TV over ADB and fix. If the fix changes something on the TV that is not just a fix, ask me first (choice window).
4. Answered question (P..): record the answer where it belongs and delete the block with the script.
5. If there was a change: record it in `docs/historico.md` (date, no version), update the "Status" in `docs/melhorias-futuras.md`, and append new tests at the end of the file in the compact format, in Portuguese (new number; the last one: `grep -o '### [TP][0-9]*' TESTES-PENDENTES.md | tail -1`).
6. Commit ("type: summary"; no push) and reply in the CLAUDE.md format. New cards and closing resolved ones only happen after `git push`.
