# Debloating a TCL Google TV (Android TV 11), no root

> 🇧🇷 **Versão em português:** [README.md](README.md) is the main version of this guide.

A guide to making a TCL TV with Google TV **faster, ad-free and free of useless apps**, using only a computer on the same Wi-Fi network. **No root needed**, nothing is deleted from the TV and **everything is reversible**.

The work was done with the help of [Claude Code](https://claude.com/claude-code). At the end of this guide you'll find the prompts used, so you can repeat the process on your own TV, even if it's another brand.

> ⚠️ **Disclaimer:** you do this at your own risk. The commands here only *disable* apps (which one command undoes), but every TV is different. Read before running anything.

> ℹ️ The scripts, their messages and the comments in the app lists are in Portuguese. The commands work the same on any TV language; on the TV, menu names below are given in English.

---

## 📺 TV used in this guide

| Item | Value |
|---|---|
| Brand | TCL |
| System | Google TV, **Android TV 11** (API 30) |
| OS build | `RP1A.200622.001 release-keys` |
| Firmware (Product information) | `V8-R51MT05-LF1V652` |
| Product / device name | `G03_4K_GB` / `BeyondTV4` |
| Line / platform | `2021RT51MUHDGTV`, **Realtek RTD288O** chip (`rtd288o`) |
| RAM | 2 GB |
| Architecture | **32-bit** (`armeabi-v7a`) |
| Remote | TCL RC902V (Bluetooth, with microphone) |
| Security patch | December 5, 2024 |

You'll find this information under **Settings > System > About**. From the computer, with ADB connected:
```bash
adb shell getprop ro.product.brand        # brand
adb shell getprop ro.build.fingerprint    # full build
adb shell getprop ro.board.platform       # chip
adb shell getprop ro.product.cpu.abi      # architecture (armeabi-v7a = 32-bit)
```

## 📊 Result

| | Before | After |
|---|---|---|
| Free memory with the TV idle | ~370 MB | **~555 MB** (+50%) |
| Home screen | Google TV with recommendations and ads | [LTvLauncher](https://github.com/leanbitlab-org/LtvLauncher), clean and open source |
| Disabled apps | 4 | 34 |
| Automatic TCL firmware updates | on | off |

**Still working:** antenna TV, HDMI inputs, SmartTube, Jellyfin, Netflix, Prime Video, HBO Max, Aurora Store, X-plore, TV Bro, voice search (including inside SmartTube), Chromecast, the "Ambient" screensaver and TCL Channel. In Stage 2, the remote's **YouTube** and **TCL Channel** buttons are set to open SmartTube and the TV app.

**Known side effects** (both come from disabling the Google TV launcher):
- The remote's **Settings** (gear) button stops working, because the Google TV launcher was what handled it. Open settings from the LTvLauncher icon.
- In the "Ambient" screensaver, pressing **down** on the remote shows "Couldn't load content. Try again later." instead of the options panel. The screensaver itself keeps working. Only that shortcut fails: the screensaver (`dreamx`) depends on several Google TV launcher services, which is disabled, and the log shows `Unknown Dispatch Action`. The same settings screen (photo source, speed, on-screen info) opens normally from **Settings > System > Ambient mode**.

---

## 🧰 What you need

- A computer running **Linux** (I used Zorin OS 18, based on Ubuntu). On Windows/macOS the `adb` commands are the same, but the `.sh` scripts need Linux, macOS or WSL.
- The computer and the TV **on the same network**.
- **ADB** (Android Debug Bridge), an open-source Android tool:
  ```bash
  sudo apt install adb
  ```
- The TV remote in hand: on the first connection, the TV asks for authorization on screen.

> 💡 **Using Pi-hole/AdGuard?** The launcher download comes from GitHub. If something doesn't download, temporarily disable blocking.

---

## 🪜 Step by step

### 1. Turn on developer mode and debugging on the TV
1. On the TV: **Settings > System > About**.
2. Click **"Android TV OS build" 7 times** until "You are now a developer" appears.
3. Go back to **Settings > System > Developer options** and turn on **USB debugging**. If it's there, also turn on **Network debugging / ADB over network**.
4. Find the TV's IP under **Settings > Network & Internet** (click your Wi-Fi network). Example: `192.168.1.50`.

### 2. Connect the computer to the TV
```bash
adb connect 192.168.1.50:5555
```
The TV will show **"Allow debugging?"**: check **"Always allow from this computer"** and select **OK**. Be quick, because the window closes if you touch anything else. If it disappears, run `adb disconnect` and `adb connect` again.

Check:
```bash
adb devices -l     # should show "device" (not "unauthorized")
```

### 3. Download this repository
```bash
git clone https://github.com/gvtenberg/debloat-tcl-google-tv.git
cd debloat-tcl-google-tv
export TV_IP=192.168.1.50     # replace with YOUR TV's IP
```

### 4. Back up the current state (changes nothing)
```bash
./scripts/backup.sh
```
Saves the app list, settings and memory usage to `backup/<date-time>/`. That folder is kept out of Git.

### 5. Phase 1: disable ads, telemetry and useless apps
**First, open [`listas/fase1-debloat.txt`](listas/fase1-debloat.txt)** and put `#` at the start of the line of any app **you use**. Examples: Spotify, or Miracast/T-Cast screen mirroring.
```bash
./scripts/debloat.sh listas/fase1-debloat.txt
```

What gets disabled, in short:
- **TCL, ads and telemetry:** app showcase, the TCL CHANNEL app (free movies with ads), promotional "stickers", promotional messages, telemetry (`com.tcl.bi`), log collection, T-Guard, the "Dashboard" with gift box/promotions, the passive TCL Home service (runs at boot and updates itself) and the **firmware updater** (each update brought more ads).
- **TCL, rarely used features:** Alexa, game bar, hearing assistant, e-manual, browser, gallery, USB media player, Miracast, T-Cast and multi-screen.
- **Google/Android:** automatic partner app installer (`gtvpai`), phone setup, feedback, TalkBack, SMS, camera and printing.
- **Third party:** Spotify.

> ❗ **Don't disable `com.google.android.tv.remote.service`.** The name is misleading: besides phone remote control, it handles the **Bluetooth remote's microphone**. Without it, voice search opens but stays "mute".

**Test the TV** (antenna, HDMI, your apps, voice) before moving on. To restart the TV from the computer:
```bash
adb reboot
```

### 6. Phase 2: replace the home screen with an open-source launcher
The Google TV launcher (`launcherx`) is what shows recommendations and ads, and it uses the most RAM (~155 MB). We replace it with **[LTvLauncher](https://github.com/leanbitlab-org/LtvLauncher)**: open source (GPL-3.0), free and ad-free.

The script downloads the APK **straight from the official GitHub release**, checks the SHA-256 published by GitHub and installs it:
```bash
./scripts/instalar-launcher.sh              # detects the TV's architecture by itself
./scripts/debloat.sh listas/fase2-launcher.txt
```
The second line disables the Google TV launcher and the setup wizard (`setupwraith`). If the wizard stayed enabled, it would take over the home screen instead of the new launcher.

Press **Home** on the remote: LTvLauncher should open. Arrange favorites from the launcher's gear. For basic use you **don't need to grant** the extra permissions it offers (accessibility, notifications, overlay).

### 7. Restart and test everything
```bash
adb reboot
```

### 8. Stage 2: the remote's YouTube and TCL Channel buttons
After the debloat, the remote's **YouTube** and **TCL Channel** buttons stop doing anything:
- TCL's system (`TclPhoneWindowManager`) has the official YouTube app (`com.google.android.youtube.tv`) **hard-coded**. Without it installed, the button does nothing.
- The TCL Channel button called the `com.tcl.partnercustomizer` app, which was also removed.

The fix is **[Key Mapper](https://github.com/keymapperorg/KeyMapper)** (open source, GPL-3.0, FOSS build). It uses an accessibility service to catch the key **before** TCL's system and open the app you choose. It uses ~15 MB of RAM.

**1. Install and enable it from the computer:**
```bash
./scripts/instalar-keymapper.sh
```
The script downloads the APK from GitHub, checks the SHA-256, installs it and:
- enables Key Mapper's accessibility service;
- adds the app to the battery optimization exceptions;
- 🔴 **[TCL] grants the `APP_AUTO_START` permission.** Without it, TCL's startup blocker (`TclAppBoot`) stops Key Mapper from starting after the TV restarts, and the buttons stop working after every boot. That's why remappers like "Home Button" often "don't work" on TCL TVs.

**2. Create the mappings on the TV, with the remote.** Each button needs **its own** key map. If you put two buttons in the same map, Key Mapper reads it as "press both together".
1. Open **Key Mapper** and select **"+ New key map"**.
2. **"Tap to record trigger"** and press the **YouTube** button. **"Key code 4065"** should appear.
3. **"Add action"** → **"Launch app"** → **SmartTube**.
4. Save with the **← arrow** in the bottom-left corner.
5. Back on Key Mapper's home screen, select **"+"** again to create the **second** map: record the **TCL Channel** button (**"Key code 4020"**) → **"Launch app"** → **TV**.
6. Save. Key Mapper's home screen should show **two separate cards**.

> Codes 4065 (YouTube) and 4020 (TCL Channel) are from this remote (TCL RC902V). Other remotes may differ; Key Mapper shows the code while recording.

**To undo:** `./scripts/remover-keymapper.sh`

**Backing up the mappings:** Key Mapper's own backup (⋮ menu) **doesn't work** on many Google TVs, because they lack Android's file picker (only an empty "stub"). Use the ADB backup instead. It stays on the computer and restores to the same TV after reinstalling the app or a reset:
```bash
adb backup -f backup/keymapper.ab io.github.sds100.keymapper   # on the TV: "Back up my data", blank password
adb restore backup/keymapper.ab                                # to restore (confirm on the TV)
```

### 9. Stage 3: on-screen keyboard with Home Assistant (or a phone remote app)
**Symptom:** with Home Assistant running, the keyboard doesn't appear on screen when you click a text field (SmartTube search, browser address bar, etc.).

**Cause:** Home Assistant's **"Android TV Remote"** integration uses the same protocol as the phone remote app (port 6466). While a "phone remote" is connected, Google TV swaps the TV keyboard for a **bridge keyboard** (`ImeBridgeService`) that sends typing to the phone. Since HA stays connected all the time, the on-screen keyboard is gone for good. Disabling just the bridge **isn't enough**: on HA's next reconnect, `tv.remote.service` forces it back. And `tv.remote.service` can't be disabled, because it handles the remote's microphone.

**Fix:**
1. **In Home Assistant**, replace the **Android TV Remote** integration with **Android Debug Bridge** (ADB), which ships with HA and doesn't touch the keyboard:
   - **Settings > Devices & services > + Add integration > Android Debug Bridge**.
   - **Host:** the TV's IP. **Port:** `5555`. Leave the ADB key and ADB server **blank**.
   - On the TV, accept **"Allow debugging?"** with **"Always allow from this computer"** checked.
   - In the integration options, turn off screen capture (screencap) as an image, so it doesn't load the TV.
   - Test the new entity (state, open app in `app_id`, volume). Keys are sent with the `androidtv.adb_command` action (e.g. `HOME`, `BACK`, `UP`).
   - **Disable** (don't delete) the **Android TV Remote** integration and update automations and dashboards to the new entity.
2. **On the computer**, make Gboard the default keyboard and disable the bridge:
   ```bash
   ./scripts/teclado-gboard.sh
   ```
3. Restart the TV (`adb reboot`) and check that the keyboard shows up.

**To undo:** `./scripts/teclado-gboard.sh reverter` and re-enable the Android TV Remote integration in HA.

---

## ↩️ How to undo

Each phase is undone with the same list file:
```bash
./scripts/reverter.sh listas/fase2-launcher.txt   # brings back the Google TV launcher
./scripts/reverter.sh listas/fase1-debloat.txt    # re-enables the Phase 1 apps
```
To re-enable **a single app**:
```bash
adb shell pm enable com.tcl.miracast
```
To remove LTvLauncher (do this **after** reverting Phase 2, or the TV is left without a home screen):
```bash
adb uninstall com.leanbitlab.ltvL
```

---

## ❓ FAQ

**Startup is still slow. Can it be improved?**
Not much. Measured from the log, Android takes ~23 s just to load the system, before any app, and that doesn't change without root. The debloat removes ~30 apps from startup, and the lightweight launcher appears and responds faster. TCL has the **Settings > System > Power > Quick start** option, which turns on in a few seconds because it keeps the TV in standby with the system in RAM. **In this guide it was left off**: in standby, the TV kept sending data over the network all the time (seen in Pi-hole). Unplugging it from the wall or power strip always forces a full startup.

**Why disable instead of uninstall?**
`pm disable-user` is reversible with one command and doesn't touch the system partition. If an app refuses to be disabled, the script uses `pm uninstall -k --user 0`, which is also reversible (`cmd package install-existing <package>`).

**The TV has a "user" or profile I didn't create. Can I remove it?**
List users with `adb shell pm list users`. This TV had an orphaned work profile (`new_user`, type `MANAGED`) with no admin app, probably left over from an interrupted setup. It was removed with `adb shell pm remove-user <ID>`. ⚠️ That removal **can't be undone** and erases that profile's data. **Never remove user 0**, which is the main one.

**Will a TV update undo everything?**
It may re-enable apps. That's why TCL's updater (`com.tcl.versionUpdateApp`) stays disabled. If you ever want to update, re-enable it, update and run the scripts again.

**What about YouTube and the Play Store?**
On this TV they had already been removed before (`pm uninstall --user 0`). [SmartTube](https://github.com/yuliskov/SmartTube) and [Aurora Store](https://gitlab.com/AuroraOSS/AuroraStore) took their place. That's not part of the scripts; it's optional.

Later the **Play Store came back**, because TCL's apps only show up there (not in Aurora). Since it wasn't deleted, only removed from the profile, one command is enough:
```bash
adb shell cmd package install-existing com.android.vending
```
It shows up in LTvLauncher's app list and is already signed in with the TV's Google account. To remove it again: `adb shell pm uninstall -k --user 0 com.android.vending`. With both stores installed, the TV asks which one to use when opening a store link.

**Some internet channels in the TV app stopped working. Did the debloat break them?**
No. The internet channels don't come from the TV app, but from **TCL Live** (`com.tcl.channelplus`), which stays enabled. On this TV, channel 60 (CNN) returned an **HTTP 400** error from the video server, meaning the server rejects the request. It wasn't Pi-hole, which would cause a DNS error. Restarting the app (`adb shell am force-stop com.tcl.channelplus`) and clearing the cache (`adb shell pm trim-caches 999G`, which clears every app's cache without deleting data) didn't help. In the Play Store, TCL Live shows as **"no longer compatible with your device"**, so there's no update. The channel list comes from TCL's servers, and only TCL can fix it. To see your channel's error, open it and run:
```bash
adb logcat -d | grep -E "Response code|TclLiveSession"
```
For free internet channels, alternatives in the Play Store: **Pluto TV** and the broadcasters' own apps (for example, **CNN Brasil**). Antenna channels aren't affected.

**Is there a firmware update or a newer TCL TV app?**
For this platform (R51MT05), this TV's **V652** is the latest version found in channels that track TCL updates. TV apps from newer models don't work: TCL Live is a factory app, and Android only accepts updates to it signed with the same key. The official alternative is **TCL CHANNEL** (`com.tcl.waterfall.overseas`), TCL's free app with movies and live channels over the internet, updated through the Play Store. It's a separate app, it doesn't combine antenna and internet in one place, and its screen is full of ads and movie promotions. That's why it stays disabled in this guide. To try it: `adb shell pm enable com.tcl.waterfall.overseas`. The first time, it asks you to accept its terms of use.

**The computer or Home Assistant lost the connection to the TV.**
The router may have given the TV a different IP. Check under **Settings > Network & Internet** and set up an **IP reservation (static DHCP)** for the TV on the router (or on Pi-hole, if it hands out IPs). That way the address won't change again.

---

## 💬 Prompts used (to repeat with Claude Code)

Run [Claude Code](https://claude.com/claude-code) **in an empty folder** on your computer, with a photo of your TV's "About" screen inside it. Replace the data between `<>`. The original prompts were written in Portuguese; these are translations.

**Legend:** 🌐 works for any Android TV / Google TV · 🔵 specific to **Google TV** · 🔴 specific to **TCL** / this model

1. 🌐 **Initial prompt (full debloat):**
   > Identify the TV connected to the same Wi-Fi as my computer (TV IP: `<IP>`). The TV is mine and has pending updates, because each update brought more ads and made it slower. It came with lots of ads and apps I don't use and can't remove from the menu. I want the TV fast, with a clean screen, no ads, no useless apps, and debloated. Do this using this computer and guide me step by step. If you have questions, ask before proceeding. All changes must be reversible. I put a photo of the TV settings in the folder (file `<photo>.jpg`) so you can identify the brand, model and system. Don't install apps without my explicit permission in the chat; prefer free, open-source apps installed straight from official repositories (GitHub, for example). `<I use Pi-hole, let me know if any connection gets blocked.>` Day to day I use: `<list of apps>`. Occasionally I use: `<list of apps>`. Don't type passwords or do logins or subscriptions for me. If you need me to do something on the TV, tell me exactly how.

2. 🔵 **When voice search stops working in an app:**
   > The microphone didn't work in the `<SmartTube>` app: it opens, but nothing happens after I speak, as if it were muted. It worked before these changes. Investigate through the TV's log while I test.

   *(Here the cause was `com.google.android.tv.remote.service`. This applies to Google TV, but how the remote connects to the microphone depends on the brand.)*

3. 🔵 **To replace the home screen:**
   > I want an open-source launcher instead of the Google TV home screen. Search for options on GitHub, show me the repository, the license and the exact APK for my TV's architecture, and only install it after I approve.

4. 🔴 **About slow startup:**
   > Startup is very slow (from the power button until the home screen appears). Measure through the log where the delay is and tell me what can and can't be improved without root.

   *(The "Quick start" option and the boot delay for apps, "tboost", are TCL things.)*

5. 🌐 **To restart without the remote:**
   > When you need to restart the TV, restart it from the computer.

6. 🔴 **To remap remote buttons:**
   > I want the remote's YouTube button to open SmartTube and the TCL Channel button to open the TV app. Right now neither opens anything. Find out from the log which code each button sends and what handles it, and suggest an open-source app to remap them (only install with my permission). Then restart the TV and confirm it still works.

   *(The keys handled in `TclPhoneWindowManager` and the `APP_AUTO_START` block are TCL's. The idea of using an accessibility-based remapper applies to any Android TV.)*

7. 🔵 **When the keyboard disappears with Home Assistant:**
   > I want the Google keyboard to work while Home Assistant is running. Right now, with it on, no keyboard appears on screen. Investigate the cause and give me suggestions before changing anything.

   *(The `ImeBridgeService` bridge keyboard and the Android TV Remote integration affect any Google TV or Android TV with the "Android TV Remote Service", of any brand.)*

> ℹ️ **What's specific to what:**
> - **Any Android TV:** ADB over the network, backup, `pm disable-user`, revert scripts.
> - **Google TV:** `launcherx`, `setupwraith`, `dreamx`, `gtvpai`, `tv.remote.service` and the need to disable the launcher to replace it (Google TV ignores the "default launcher").
> - **TCL:** all the `com.tcl.*` packages in [`listas/fase1-debloat.txt`](listas/fase1-debloat.txt), the Power > Quick start menu, key codes 4065/4020 and the `APP_AUTO_START` permission.
> - **This model (Realtek RT51M, 32-bit):** the launcher's `armeabi-v7a` APK. TVs with a 64-bit chip use `arm64-v8a`.
>
> On another brand (Samsung isn't Android; Philips, Sony, Xiaomi, etc. are), use prompt 1: Claude lists the apps on *your* TV and builds its own list.

---

## 📁 Structure

```
listas/fase1-debloat.txt      apps disabled in Phase 1 (with a description of each)
listas/fase2-launcher.txt     Google TV launcher and setup wizard
scripts/backup.sh             saves the TV's state (read-only)
scripts/debloat.sh            disables the apps in a list
scripts/reverter.sh           re-enables the apps in a list
scripts/instalar-launcher.sh  downloads (official GitHub), verifies and installs LTvLauncher
scripts/instalar-keymapper.sh downloads, verifies, installs and enables Key Mapper (remote buttons)
scripts/remover-keymapper.sh  undoes the Key Mapper installation
scripts/teclado-gboard.sh     makes Gboard the default keyboard and turns off the bridge keyboard ("reverter" undoes)
scripts/trocar-launcher.sh    switches the default launcher among the installed ones (ltv, plume, arc, vibe)
scripts/comum.sh              functions shared by the scripts
```

The scripts expect the `TV_IP` variable (`export TV_IP=192.168.1.50`).
