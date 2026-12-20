# Macquish (formerly WacOS) — `build-71`

A **macOS-style desktop shell, app suite, and customization package for Windows 11**, bringing the macOS Menu Bar, Dock, Spotlight, Launchpad, Mission Control, Dynamic Island/Notch, Liquid Glass visuals, macOS traffic-light window controls, 22 companion apps, and an optional macOS-style lock screen (`AuthUX`) — plus a custom one-click tuning script (`Apply-Macquish-Tweaks.cmd`).

> **Package metadata (`bin/versao.txt`)**  
> Build: `build-71` · Upstream commit: `c1007f1695f326739a1525ab99bde6c9f113f584` · Timestamp: `2026-12-16 05:08`  
> Upstream releases: [github.com/renzyxreal/WacOS](https://github.com/renzyxreal/WacOS) (fallback mirror: [gitlab.com/renzyx/WacOS](https://gitlab.com/renzyx/WacOS))

> **Important Redistribution Notice**  
> As stated in `README.txt`, `icones/LEIA-ME.txt`, and `icones/simbolos/LEIA-ME.txt`, bundled Apple-owned assets (SF Pro/SF Mono fonts, SF Symbols, macOS icons, system sounds, cursors) and the VIN STAR Sequoia icon pack are for **personal use only** and should **not** be redistributed publicly. See [Licensing, Credits & Redistribution](#licensing-credits--redistribution) below.

---

## Table of Contents

- [Features at a Glance](#features-at-a-glance)
- [System Requirements](#system-requirements)
- [Quick Start & Installation](#quick-start--installation)
- [Included Applications & Core Binaries](#included-applications--core-binaries)
- [One-Click Tweaks (`Apply-Macquish-Tweaks.cmd`)](#one-click-tweaks-apply-macquish-tweakscmd)
- [Keyboard Shortcuts & Emergency Controls](#keyboard-shortcuts--emergency-controls)
- [Optional Lock Screen (`tools/authux`) — Experimental](#optional-lock-screen-toolsauthux--experimental)
- [Updating & Uninstalling](#updating--uninstalling)
- [Scripts & Tools Reference](#scripts--tools-reference)
- [Directory Structure & Assets](#directory-structure--assets)
- [Known Notes in This Package](#known-notes-in-this-package)
- [Licensing, Credits & Redistribution](#licensing-credits--redistribution)

---

## Features at a Glance

- **No-Admin Isolated Install**: Installs per-user into `%LOCALAPPDATA%\Programs\Macquish` using isolated `Macqs*.exe` binaries; user configuration lives in `%APPDATA%\Macqs`. Designed to stay isolated from legacy `WacOS` / `SequoiaShell` installations.
- **Full macOS Shell (`MacqsShell.exe`)**: Menu Bar (with glass effect, weather, battery indicator, Siri trigger), Dock (magnification, physics, minimize-into-icon, Genie animation, smart auto-hide), Spotlight, Launchpad, Mission Control, and App Switcher.
- **Visual Themes & Liquid Glass**: Supports multiple visual styles and icon sets — **Tahoe** (Liquid Glass refraction/tinting/GPU acceleration), **Sequoia**, **Golden Gate**, and **Leopard** — plus dark/light appearance, accent tinting, and MacBook-style rounded screen corners (`MacqsCantos.exe`).
- **Dynamic Island / Notch**: Configurable notch/island overlay with glass rendering, notifications, volume indicator, clipboard copy indicator, Claude status indicator, and animated mascot (`feijao`, customizable eyes/color/accessory).
- **Window Traffic Lights**: macOS-style window buttons on standard and custom-titlebar apps (64-bit & 32-bit hooks via `MacqsWindow.dll` / `MacqsWindow32.dll` / `MacqsGancho*.dll`), also usable standalone without the shell via `MacqsTitleBars.exe`.
- **Siri / AI Integration**: Toggleable menu bar Siri button and Dynamic Island AI assistant with voice support (`ilha_ia_voz`, `windows` engine, configurable provider/model, Siri sounds).
- **22 Companion Apps**: Finder, System Settings, Activity Monitor, Terminal, Notes, Music, QuickTime Player, Preview, Photos, Calendar, Reminders, Contacts, Clock, Weather, Calculator, TextEdit, Screenshot, Force Quit, Time Machine, Maps, App Store, and Archive Utility.
- **Bilingual Installer & UI**: Follows your Windows display language (**English** or **Portuguese**). `AuthUX` supports 13 languages.
- **SHA-256 Verified Auto-Updater**: Checks GitHub Releases (`renzyxreal/WacOS`) first and falls back to GitLab (`renzyx/WacOS`), refusing unverified packages without a matching SHA-256 digest and project-owned download URL.
- **Experimental macOS-Style Lock Screen (`AuthUX`)**: Optional replacement for the Windows 11 24H2/25H2 sign-in/lock screen with System Restore point creation, crash watchdog, boot failsafe, emergency hotkey, and WinRE recovery script.

---

## System Requirements

| Component | Requirement |
| --- | --- |
| **Macquish Shell & Apps** | Windows 11 **22H2 or newer** (build `22621+`). No administrator rights required. |
| **AuthUX Lock Screen** *(optional, experimental)* | Windows 11 **24H2 or 25H2, 64-bit** only — builds `26100`, `26120`, `26200`, or Insider `26300`. Requires administrator privileges. Have your BitLocker recovery key handy if BitLocker is enabled. |
| **SmartScreen Warning** | Binaries are not code-signed yet. Click **More info → Run anyway** if Windows SmartScreen prompts. |

---

## Quick Start & Installation

### Option 1: GUI Installer (Recommended)

1. Extract the folder to a local location (e.g. `Downloads\macquish`).
2. Run **`macquish.exe`**.
3. Choose one of the **4 install modes**:
   1. **Full Macquish** — Menu bar, Dock, Finder (optional default folder handler), Shell, and companion apps.
   2. **Selected apps only** — Shortcuts added under Start Menu → `Macquish` without replacing the Windows taskbar or Explorer.
   3. **Mac title bars only** — Runs `MacqsTitleBars.exe` on other apps without the Macquish Shell.
   4. **Apps + title bars** — Selected companion apps plus standalone Mac title bars.

### Option 2: PowerShell / Batch Installer

Run **`instalar.cmd`** (wraps `instalar.ps1`). In addition to mode selection, it:

- Copies `bin/`, `icones/`, `sons/`, `tools/`, and `cursor-leopard/Leopard` (into `cursor/Leopard`) and unblocks downloaded files.
- Installs bundled SF Pro & SF Mono fonts per-user into `%LOCALAPPDATA%\Microsoft\Windows\Fonts` (or prompts `tools/baixar-apple.ps1` to download fonts, macOS alert sounds, and the Tahoe cursor if omitted from the package).
- Optionally applies the macOS Tahoe cursor scheme (backing up the previous scheme in `instalacao.log` for uninstall).
- Offers optional Start-at-logon Scheduled Tasks (`Macquish` or `Macquish Title Bars`).
- Offers optional per-user file-type registration for **Music** and **QuickTime Player**.
- Logs every change to `%LOCALAPPDATA%\Programs\Macquish\instalacao.log`.

---

## Included Applications & Core Binaries

All files reside in `bin/` (30 files, 120.7 MB total) plus `macquish.exe` (4.55 MB) at the root.

### Core Shell & Windowing

| Binary | Size | Description |
| --- | --- | --- |
| `macquish.exe` | 4.55 MB | Macquish Setup (GUI installer, English/Portuguese) |
| `bin/MacqsShell.exe` | 12.62 MB | Macquish Shell (Menu Bar, Dock, Spotlight, Launchpad, Mission Control, Dynamic Island) |
| `bin/MacqsTitleBars.exe` | 4.05 MB | Standalone macOS title bars for other Windows apps |
| `bin/MacqsCantos.exe` | 0.38 MB | Rounded screen corners helper (`cantos_tela`) |
| `bin/MacqsWindow.dll` / `MacqsWindow32.dll` | 0.75 / 0.65 MB | macOS window frame renderer (64-bit / 32-bit) |
| `bin/MacqsGancho.dll` / `MacqsGancho32.dll` | 4.5 / 4.0 KB | Window frame loader hooks (64-bit / 32-bit) |

### 22 Companion Apps

| App | Executable | Size | Notes |
| --- | --- | --- | --- |
| **Finder** | `MacqsFinder.exe` | 5.89 MB | Supports `--quieto --padrao on/off` default folder handler |
| **System Settings** | `MacqsSettings.exe` | 6.55 MB | Includes **General → Software Update** |
| **Activity Monitor** | `MacqsActivityMonitor.exe` | 4.53 MB | System & process monitor |
| **App Store** | `MacqsAppStore.exe` | 4.58 MB | App catalog interface |
| **Archive Utility** | `MacqsArchiveUtility.exe` | 5.75 MB | Archive handling utility |
| **Calculator** | `MacqsCalculator.exe` | 4.48 MB | Calculator |
| **Calendar** | `MacqsCalendar.exe` | 5.83 MB | Calendar |
| **Clock** | `MacqsClock.exe` | 4.30 MB | Clock |
| **Contacts** | `MacqsContacts.exe` | 4.26 MB | Contacts |
| **Force Quit Applications** | `MacqsForceQuit.exe` | 4.18 MB | Force-quit unresponsive apps |
| **Maps** | `MacqsMaps.exe` | 4.24 MB | Maps |
| **Music** | `MacqsMusic.exe` | 4.22 MB | Supports `.mp3`, `.m4a`, `.flac`, `.wav`, `.aac`, `.ogg`, `.wma`, `.aif`, `.aiff`, `.opus` |
| **Notes** | `MacqsNotes.exe` | 4.75 MB | Notes |
| **Photos** | `MacqsPhotos.exe` | 4.33 MB | Photos |
| **Preview** | `MacqsPreview.exe` | 4.31 MB | Image/document preview |
| **QuickTime Player** | `MacqsQuickTime.exe` | 4.20 MB | Supports `.mp4`, `.mov`, `.m4v`, `.mkv`, `.avi`, `.wmv`, `.webm`, `.mpg`, `.mpeg`, `.3gp` |
| **Reminders** | `MacqsReminders.exe` | 4.23 MB | Reminders |
| **Screenshot** | `MacqsScreenshot.exe` | 4.30 MB | Screen capture resident app |
| **Terminal** | `MacqsTerminal.exe` | 4.32 MB | Terminal |
| **TextEdit** | `MacqsTextEdit.exe` | 4.27 MB | Text editor |
| **Time Machine** | `MacqsTimeMachine.exe` | 4.16 MB | Time Machine UI |
| **Weather** | `MacqsWeather.exe` | 4.58 MB | Weather |

---

## One-Click Tweaks (`Apply-Macquish-Tweaks.cmd`)

A self-contained `.cmd` + PowerShell script that applies a curated dark-mode **macOS Tahoe Liquid Glass** profile, hardens exclusions, tunes Windows visuals/power, and live-reloads `MacqsShell.exe`.

```bat
:: Standard run (interactive pause at end)
Apply-Macquish-Tweaks.cmd

:: Preview changes without modifying any files or system settings
set MQ_DRYRUN=1 && Apply-Macquish-Tweaks.cmd

:: Non-interactive run (e.g. from scripts)
set MQ_NO_PAUSE=1 && Apply-Macquish-Tweaks.cmd
```

What it configures (with automatic `.bak` backups saved in `%APPDATA%\Macqs` and Windows originals saved to `windows-visual-backup.json`):

1. **Merges 60 keys into `%APPDATA%\Macqs\ajustes.txt`** (thread-safe via mutex `Local\Macqs_Ajustes_Lock`, UTF-8 BOM, LF endings, sorted keys, atomic `.tmp` replace):
   - **Appearance & Tahoe Liquid Glass (19 keys)**: `liquid_glass=1`, `golden_gate=0`, `leopard=0`, `liquid_estilo=nitido`, `liquid_refracao=0.85`, `vidro_tinta=0.36`, `vidro_contorno=135`, `vidro_real=1`, `vidro_gpu=1`, `vidro_economia=1`, `barra_vidro=1`, `menu_vidro=1`, `reduzir_transparencia=0`, `tema=escuro`, `destaque=azul`, `tingir_janelas=1`, `idioma=en`, `mesa_icones=0`, `bloqueio_estilo=serifa`.
   - **Rounded Display Corners (2 keys)**: `cantos_tela=1`, `cantos_tela_raio=12`.
   - **Dynamic Island / Notch (16 keys)**: `ilha=1`, `ilha_estilo=notch`, `ilha_escala=95`, `ilha_tamanho=normal`, `ilha_vidro=1`, `ilha_contorno=0`, `ilha_passar=1`, `ilha_notificacoes=1`, `ilha_volume=1`, `ilha_copiado=1`, `ilha_claude=1`, `ilha_mascote=1`, `ilha_mascote_tipo=feijao`, `ilha_mascote_cor=destaque`, `ilha_mascote_olhos=redondos`, `ilha_mascote_acessorio=broto`.
   - **Siri / AI Assistant (7 keys)**: `barra_siri=1`, `ilha_ia=1`, `ilha_ia_voz=1`, `ilha_ia_motor=windows`, `siri_provedor=11`, `siri_modelo=gpt-6-luna`, `siri_sons=1`. *(Commented as using local Codex CLI without an API key; adjust `siri_provedor` / `siri_modelo` in System Settings if you use another provider.)*
   - **macOS Traffic Lights (3 keys)**: `janelas_mac=1`, `barra_mac_propria=1`, `semaforos_direita=0`.
   - **Dock Feel & Smart Auto-Hide (8 keys)**: `tamanho=51`, `ampliacao=1`, `ampliacao_tamanho=74`, `dock_fisica=1`, `dock_minimizar_no_icone=1`, `ocultar=inteligente`, `animar_abertura=1`, `genio=1`.
   - **Menu Bar Polish (5 keys)**: `barra_seta=1`, `barra_bateria_estilo=interno`, `barra_clima=1`, `barra_ocultar=0`, `barra_ocultar_maximizada=0`.
2. **Migrates optional extras**: Copies `clima.txt` and `siri-instrucoes.txt` from `%APPDATA%\Shell` (legacy WacOS path) if not yet present in `%APPDATA%\Macqs`.
3. **Updates `janelas-excluidas.txt`**: Appends 9 process exclusions so helper/overlay/crash processes do not receive Mac title-bar hooks (`litewallpaper.runtime.exe`, `litewallpaper.exe`, `werfault.exe`, `updater.exe`, `geminiapplauncher.exe`, `msedgewebview2.exe`, `runtimebroker.exe`, `mobsync.exe`, `mspcmanager.exe`).
4. **Windows Visual Polish**: Sets DWM accent to Apple Blue `#007AFF` (`AccentColor=0xFFFF7A00`, `ColorizationColor=0xC4007AFF`), sets `MenuShowDelay=120` ms, and sets wallpaper to `icones/bloqueio/sequoia-floresta.jpg` (checked in install dir first, then script dir).
5. **Power Plan (`High Performance (Cool)`)**: Idempotently duplicates the High Performance scheme (`8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c`) without altering Balanced, tuning min/max CPU (`5%`/`100%`), cooling policy (active on AC / passive on DC), boost mode (`4` AC / `3` DC), EPP (`20` AC / `45` DC), and PCIe ASPM (`0` AC / `2` DC), then activates it.
6. **Live Reload & Work-Area Fix**: Sends `ShellJanelasExcluidas` and `ShellAjustesMudaram` to window class `Macq_Mensagens`, then resets any stale bottom work-area clamp via `SystemParametersInfoW(SPI_SETWORKAREA)` (fixes a `build-71` quirk where hidden Dock height stayed reserved).

---

## Keyboard Shortcuts & Emergency Controls

### Macquish Shell

| Action | Shortcut |
| --- | --- |
| **Spotlight** | `Win + Space` |
| **Launchpad** | `Win` *(tap)* |
| **Mission Control** | `Win + Tab` |
| **App Switcher** | `Alt + Tab` |
| **Quit Macquish cleanly** | `Ctrl + Alt + Shift + F12` |
| **Emergency exit** *(restores Explorer)* | `Ctrl + Alt + Shift + F11` |

### AuthUX Lock Screen *(if installed)*

| Action | Shortcut / Behavior |
| --- | --- |
| **Emergency switch to Windows screen** | `Ctrl + Alt + Shift + W` *(press twice within 2 seconds)* |
| **Safe Mode** | Always displays the standard Windows lock screen |

---

## Optional Lock Screen (`tools/authux`) — Experimental

`tools/authux/` provides an experimental macOS-style lock and sign-in screen (clock, photo, password pill) based on **AuthUX** by the World Windows Federation. It works by pointing the `LogonUX` and `LockScreenHost` runtime classes to `C:\Windows\System32\AuthUX.dll`.

- **Supported OS**: Windows 11 24H2/25H2 x64 (builds `26100`, `26120`, `26200`, `26300`). Other builds are rejected.
- **Languages**: Follows Windows display language across 13 locales (`en`, `pt`, `de`, `es`, `fr`, `it`, `ja`, `ko`, `pl`, `ru`, `tr`, `vi`, `zh`). Override via:
  ```bat
  reg add HKLM\SOFTWARE\AuthUX /v Idioma /t REG_SZ /d en /f
  ```
- **Automated Safety Nets**:
  - Creates a System Restore point before installing (`Before AuthUX (macquish lock screen)`), unless `-SemPontoDeRestauracao` is passed.
  - **`AuthUX-Vigia` (SYSTEM watchdog)**: Tracks a heartbeat (`C:\ProgramData\AuthUX\vivo-<session>`), detects 3 `LogonUI.exe` crashes within 2 minutes or a hung/black screen (~60 s), and listens for `Ctrl+Alt+Shift+W` ×2.
  - **`AuthUX-RedeDeSeguranca` (boot failsafe)**: If no user session (`sihost.exe`) becomes active within 10 minutes after boot, restores Windows logon keys and restarts once.
  - **Quick restore**: Start menu → `AuthUX` → *Windows default sign-in screen*, or run `C:\AuthUX-backup\restaurar.cmd` (works in Windows, Safe Mode, and WinRE recovery Command Prompt — note drive letter may differ in WinRE).
- **Important**: See [Known Notes in This Package](#known-notes-in-this-package) regarding `CREDITS.txt` / `LICENSE.txt` before running `tools/authux/instalar.ps1`.

---

## Updating & Uninstalling

### Update

- **In-app**: **System Settings → General → Software Update → Update Now** (runs `tools/atualizar-github.ps1`).
- **From a newer extracted package**: Run **`atualizar.cmd`** (calls `instalar.ps1 -Atualizar`). Replaces `bin/`, `icones/`, `sons/`, `tools/`, and `cursor/Leopard` with automatic rollback on failure while preserving `%APPDATA%\Macqs`, fonts, cursor, Start menu shortcuts, and auto-start tasks. Defers silently if interactive Macquish apps have unsaved sessions open.

### Uninstall

- **From Windows Settings**: **Settings → Apps → Installed apps → Macquish → Uninstall**, or run **`desinstalar.cmd`** (`desinstalar.ps1`).
- Cleanly stops `MacqsShell.exe` / `MacqsTitleBars.exe`, reverses window frame hooks (`--desfazer-janelas`), restarts `explorer.exe` if needed, removes Scheduled Tasks, Start menu shortcuts, registered fonts, cursor overrides (restoring backups), optional file associations (Music/QuickTime), icon overrides (if backups exist), and `%LOCALAPPDATA%\Programs\Macquish`.
- Prompts separately before deleting `%APPDATA%\Macqs` or clearing the Windows icon/thumbnail cache.
- **AuthUX** *(if installed)* is uninstalled separately via `tools/authux/desinstalar.ps1` (logs to `C:\AuthUX-backup\uninstall.log`).

---

## Scripts & Tools Reference

| Script | Purpose |
| --- | --- |
| `instalar.cmd` / `instalar.ps1` | Main installer & updater (`-Atualizar`, `-Silencioso`). Handles all 4 install modes, rollback, fonts, cursors, tasks, and file registrations. |
| `atualizar.cmd` | Shortcut calling `instalar.ps1 -Atualizar`. |
| `desinstalar.cmd` / `desinstalar.ps1` | Full uninstaller with rollback for hooks, cursor, fonts, taskbar multi-monitor state, and optional settings/cache cleanup. |
| `Apply-Macquish-Tweaks.cmd` | One-click Tahoe Liquid Glass config, exclusions, DWM accent, wallpaper, power plan, and live reload (`MQ_DRYRUN=1`, `MQ_NO_PAUSE=1`). |
| `tools/atualizar-github.ps1` | Release checker & SHA-256-verified updater (`-Verificar`, `-Saida <file>`, `-Bin <dir>`). Checks GitHub `renzyxreal/WacOS`, falls back to GitLab `renzyx/WacOS`. |
| `tools/baixar-apple.ps1` | On-device downloader for assets excluded from git: `-Fontes` (SF Pro/SF Mono via Apple CDN + 7-Zip), `-Sons` (14 macOS AIFF alerts converted to WAV), `-Cursor` (Tahoe cursor via DeviantArt + Downloads scan). |
| `tools/musica-registrar.ps1` | Registers/unregisters (`-Desfazer`) `MacqsMusic.exe` as an HKCU audio app (`MacqAppMusic.Audio`); `-AbrirAjustes` opens Windows Default Apps. |
| `tools/quicktime-registrar.ps1` | Registers/unregisters (`-Desfazer`) `MacqsQuickTime.exe` as an HKCU video app (`MacqAppQuickTime.Video`); `-AbrirAjustes` opens Windows Default Apps. |
| `tools/icones-sistema.ps1` | Optional per-user (`HKCU`) Windows folder/drive/Recycle Bin/file-type icon swapper with JSON backup and `-Desfazer`. |
| `tools/icones-sistema-extra.ps1` | Optional `desktop.ini` user-folder icons and elevated `HKLM\...\Shell Icons` (`0`, `3`, `4`) swapper with backup and `-Desfazer`. |
| `tools/dialogo-desligar.ps1` | Disables macOS-style Open/Save dialog CLSID overrides in `HKCU` (64-bit & WOW6432Node). |
| `tools/authux/instalar.ps1` | Installs experimental AuthUX lock screen (`-Quiet`, `-SemPontoDeRestauracao`). |
| `tools/authux/desinstalar.ps1` | Removes AuthUX and restores Windows lock screen keys (Safe Mode friendly). |
| `tools/authux/vigia.ps1` | Background SYSTEM watchdog for AuthUX crashes, freezes, and `Ctrl+Alt+Shift+W` ×2 hotkey. |
| `tools/authux/rede-de-seguranca.ps1` | 10-minute boot failsafe restoring default Windows logon if nobody signs in. |
| `tools/authux/restaurar.cmd` | Offline/WinRE/Windows recovery launcher calling `authux-logon.exe /restaurar`. |

---

## Directory Structure & Assets

Full extracted package size: **~346 MB** across **1,263 files** (largest single file: `bin/MacqsShell.exe` at 12.62 MB).

> **Git repository note (`.gitignore`)**: Non-redistributable Apple, VIN STAR, and cursor assets (`fontes/`, `sons/`, `cursor/`, `cursor-leopard/`, `icones/sequoia/`, `icones/simbolos/`, `icones/bloqueio/`, `icones/goldengate/`, `icones/leopard/`) are excluded from Git tracking. You can fetch SF Pro/SF Mono fonts, the 14 macOS alert sounds, and the Tahoe cursor locally using `tools/baixar-apple.ps1` (or during `instalar.cmd`). Note that `Apply-Macquish-Tweaks.cmd` safely skips the wallpaper step if `icones/bloqueio/sequoia-floresta.jpg` is absent.

```text
macquish/
├── macquish.exe                 # GUI installer (4.55 MB)
├── Apply-Macquish-Tweaks.cmd    # Custom one-click Tahoe Liquid Glass + system tweaks script
├── instalar.cmd / instalar.ps1  # CLI/PowerShell installer & updater
├── atualizar.cmd                # Update wrapper (instalar.ps1 -Atualizar)
├── desinstalar.cmd / .ps1       # Full uninstaller
├── README.txt                   # Original concise install notes
├── README.md                    # This documentation
├── bin/                         # 30 files (120.7 MB): MacqsShell, 22 apps, TitleBars, Cantos, 4 DLLs, versao.txt
├── fontes/                      # 30 .otf files (145.46 MB): SF Pro (Display/Rounded/Text) & SF Mono
├── icones/                      # 1,093 files (56.19 MB):
│   ├── bloqueio/                #   5 files (12.26 MB): Sequoia forest wallpaper + Tahoe light/dark JPG & MP4
│   ├── extra/                   #   13 PNGs (0.54 MB): 3rd-party app icons (Chrome, Firefox, Discord, Ableton, etc.)
│   ├── goldengate/              #   130 PNGs (12.07 MB): Golden Gate icon theme
│   ├── leopard/                 #   383 PNGs + 1 JPG (15.76 MB): Mac OS X Leopard icon theme
│   ├── menubar/                 #   46 SVGs (0.09 MB): Menu bar icons
│   ├── sequoia/                 #   272 PNGs + 1 JSON (12.64 MB): macOS Sequoia icons (VIN STAR)
│   ├── simbolos/                #   143 SVGs + 1 TXT (0.49 MB): SF Symbols SVG set
│   ├── tahoe/                   #   47 PNGs + 3 JSON (1.55 MB): MacTahoe icon set (vinceliuice, GPL-3.0)
│   └── tahoe-macosicons/        #   25 PNGs + 22 JSON (0.78 MB): macOSicons.com Tahoe icons & metadata cache
├── sons/mac/                    # 52 files (11.39 MB): 26 WAV + 26 original AIFF/AIF/CAF system/alert sounds
├── cursor/                      # 18 files (4.06 MB): macOS Tahoe cursor (With Shadow) + cursores.txt
├── cursor-leopard/              # 16 files (0.10 MB): Mac OS X Leopard cursors (RaZcaL inSIDe, 2006)
└── tools/                       # 15 files (3.24 MB): helper scripts + authux/ (AuthUX.dll, authux-logon.exe, recovery)
```

---

## Known Notes in This Package

- **Missing AuthUX license/credits files**: `tools/authux/instalar.ps1` (line 38) requires `CREDITS.txt` and `LICENSE.txt` inside `tools/authux/`, which are not included in this extracted folder, so `tools/authux/instalar.ps1` will exit with code `5` until those files are restored from the upstream release.
- **Outdated fallback URL in `instalar.ps1`**: Line 40–42 of `instalar.ps1` still references the suspended GitHub account `renzyxx/WacOS` if compiled binaries are missing; the updater (`tools/atualizar-github.ps1`) correctly points to `renzyxreal/WacOS` and `gitlab.com/renzyx/WacOS`.
- **Optional modules not bundled in `build-71`**: `instalar.ps1` checks for `bin/DialogoMac.dll`, `tools/dialogo-ligar.ps1`, and `bin/icones-sistema/` before prompting for those extras; they are absent in this package, so those prompts are skipped automatically.
- **`api-cache/*.json` files**: Verified to contain public icon catalog metadata from `macOSicons.com` only (no API keys or tokens present).

---

## Licensing, Credits & Redistribution

| Component | Source / Author | License / Redistribution Note |
| --- | --- | --- |
| **Macquish (formerly WacOS)** | `github.com/renzyxreal/WacOS` / `gitlab.com/renzyx/WacOS` | Compiled `build-71` package. |
| **Apple fonts, icons, sounds, SF Symbols** | Apple Inc. (`developer.apple.com/fonts`, `TIUCSIB/sfsymbols-svg`, `extratone/macOSsystemsounds`) | **Personal use only — do not redistribute.** Use `tools/baixar-apple.ps1` to download on the end-user PC instead of committing to public repos. |
| **Sequoia icons** (`icones/sequoia/`) | VIN STAR (`vinstartheme.com`) | Explicitly marked **do not redistribute** in `icones/LEIA-ME.txt`. |
| **MacTahoe icons** (`icones/tahoe/`) | `vinceliuice` | GPL-3.0 (per `icones/LEIA-ME.txt`). |
| **Tahoe macOSicons** (`icones/tahoe-macosicons/`) | `macOSicons.com` community uploaders | Individual uploader credits recorded in `api-cache/*.json`. |
| **macOS Tahoe cursor** (`cursor/`) | `jimmyxd2` (DeviantArt `#1208233550`) | Personal download via DeviantArt (`tools/baixar-apple.ps1 -Cursor`). |
| **Mac OS X Leopard cursor** (`cursor-leopard/`) | `RaZcaL inSIDe` (v1.1, 2006, DeviantArt) | Original `Readme.txt` included. |
| **AuthUX** (`tools/authux/`) | World Windows Federation (`github.com/world-windows-federation/AuthUX`, based on `ConsoleLogon`) | **GNU GPL v3.0** (no warranty). Source archive (`AuthUX-source`) is published alongside the upstream GitHub release. |
