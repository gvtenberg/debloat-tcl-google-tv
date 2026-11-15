# Future improvements

**Sections**: Status · Ideas

## Status

- **Done:** stages 1 to 4 (debloat, remote buttons, keyboard, more TCL apps); launcher trial set up (01/11/2026).
- **In progress:** launcher trial – Vibe is the home screen; the user picks the winner, then the others are removed and both READMEs updated.
- **Pending from the user:**
  - Volume changes by 2: caused by Key Mapper's accessibility service (TV firmware bug, Key Mapper issue #2242, "unfixable"); confirmed 15/11/2026 with a virtual USB key. T06 tests volume and the Settings button without Key Mapper; then decide whether to keep it.
  - Settings button no longer opens the side panel with the real remote (opens fine with keys simulated from the computer); T06.
  - Auto-updates: Play Store set to "do not auto-update" and Aurora Store only notifies (15/11/2026); SmartTube and Vibe are done by the user (T05).
  - Wi-Fi: fixed IP for the TV in the router (DHCP reservation); point the Home Assistant ADB integration to the TV's current IP.
  - Next time the TV loses internet: do not turn it off; call Claude to check it live (T03).
  - SmartTube beta 32.74/32.75 (11-14/11/2026) has public reports of videos freezing at 0:59 or buffering forever; do T04 to tell this apart from a real internet loss.
- **Planned:** none.
- **Not planned:** TCL CHANNEL app (full of ads; rejected 01/11/2026); turning "Iniciar rápido" on (traffic in standby).

## Ideas

- One app with antenna and internet channels together (user's main wish; none found yet).
- Pi-hole blocklist with TCL telemetry domains.
- Animation speed 0.5x to make the TV feel faster.
- Remap a remote button to open Settings (less needed with Vibe's gear menu).
- Turn ADB over the network off when not in use (anyone on the Wi-Fi can control the TV); conflicts with the Home Assistant integration.
