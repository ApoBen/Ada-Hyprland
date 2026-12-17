[English](README.en.md) | [Türkçe](README.md)

<h1 align="center">Ada-Hyprland</h1>

<p align="center">
  An AMOLED-black Hyprland desktop that mixes KDE habits with terminal simplicity.<br>
  Dynamic island · music wave · frozen-screen screenshots · right-click file conversion · ESP32 serial monitor
</p>

<p align="center">
  <img alt="Version" src="https://img.shields.io/badge/version-0.1.0-1f6feb?style=flat-square">
  <img alt="License" src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue?style=flat-square">
  <img alt="Distro" src="https://img.shields.io/badge/distro-Arch%20Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white">
  <img alt="Hyprland" src="https://img.shields.io/badge/Hyprland-0.57%20Lua-58E1FF?style=flat-square&logo=hyprland&logoColor=black">
  <img alt="Quickshell" src="https://img.shields.io/badge/UI-Quickshell%20QML-41CD52?style=flat-square&logo=qt&logoColor=white">
  <img alt="Language" src="https://img.shields.io/badge/UI%20language-Turkish-E30A17?style=flat-square">
</p>

<p align="center">
  <img src="docs/ekran/ada-panel.png" width="820" alt="The island at the top of the screen, expanded: clock, date, headset battery, volume, workspaces, CPU and memory, quick toggles">
  <br><sub>The island ("ada" in Turkish) opens when the pointer reaches it. Notifications, the playing song and plugged-in boards show up here too.</sub>
</p>

> **Note:** I wrote this for my own machine and use it every day. The interface is Turkish only. Tested on Arch Linux with Hyprland 0.57 (Lua config) and Quickshell 0.3. The layout is tuned for 1920×1080.

---

## What is in it?

| Part | What it does |
|---|---|
| **Island** | An iPhone-style dynamic island at the top. Shows notifications, controls the playing song with its cover, toggles volume, Bluetooth, power profile, do-not-disturb and game mode. Saves and restores window layouts. |
| **Music wave** | While a song plays, both sides of the island move with the real audio (left / right channel), coloured from the album cover. Short media counts as music, long as video; the limit is a setting. |
| **Island settings** | Wave, music limit, what the island shows, which changes open it, tray icons and serial speed, all inside the island. |
| **Screenshots** | The screen freezes the moment you press the key, and you select from the frozen image, so open menus are captured too. Area / window / screen; image, video with audio and GIF. Can also copy the text in the selection (OCR). |
| **Right-click convert** | In Dolphin: make JPG / PNG / WebP / PDF, shrink, copy text, set as wallpaper; turn videos into MP4 / GIF / MP3 or shrink them; merge PDFs, turn pages into images. The original file is never touched. |
| **Desktop menu** | Right-click the empty desktop: apps, files, terminal, screenshot, layouts, theme, settings. |
| **App grid** | Type `all` in the launcher to see every app. Drag one onto another to make an Android-style folder. |
| **ESP32 / serial boards** | Plug in a board and the island shows its name and port; one click opens a serial monitor. |
| **Corners** | Top left: all windows. Top right: a small terminal. Bottom right: show desktop. None of them work in fullscreen or games. |
| **KDE habits** | Alt+Tab, drag a window to an edge for half / quarter screen, Ctrl+Esc to show the desktop. |
| **Theme** | `tema` picks one of 30+ palettes and applies it to window borders, terminal, island, lock screen and Dolphin together. AMOLED black by default. |
| **Terminal** | kitty + fish + starship, fastfetch sized to the window. Text is selected like in any app: Shift + arrows, Ctrl + A, Ctrl + C / X, Backspace. `yt query` searches YouTube from the terminal and plays in mpv. |
| **Markdown** | Double-click a `.md` file to read it in kitty with glow, dark theme. |
| **Cursor** | A small pixel cursor set drawn in code (`uret.py`). |

<table>
  <tr>
    <td><img src="docs/ekran/sag-tik.png" alt="Right-click menu on the empty desktop"></td>
    <td><img src="docs/ekran/cekim.png" alt="Capture chooser: image, video, GIF and area, window, screen"></td>
  </tr>
  <tr>
    <td align="center"><sub>Desktop menu</sub></td>
    <td align="center"><sub>Capture chooser (Super + S, S)</sub></td>
  </tr>
</table>

<p align="center"><img src="docs/ekran/ada-ayar.png" width="820" alt="Island settings page"></p>
<p align="center"><img src="docs/ekran/uygulamalar.png" width="820" alt="Grid of all apps"></p>
<p align="center"><img src="docs/ekran/terminal.png" width="820" alt="fastfetch in two kitty windows"></p>

## Shortcuts

| Keys | Action |
|---|---|
| `Super` or `Super + Space` | Search apps (Vicinae) |
| `Super + Enter` / `B` / `E` | Terminal / browser / files |
| `Super + S` | Freeze, select an area, annotate (`S` again: capture chooser) |
| `Super + Shift + S` | Copy the text in a selection |
| `Super + R` / `Super + Shift + R` | Record video / GIF (press again to stop) |
| `Print` | Select and copy to clipboard |
| `Super + C` | Clipboard history |
| `Super + P` | Shrink the window to a pinned corner |
| `Super + D` | Window layouts |
| `Super + T` / `Super + W` | Theme / next wallpaper |
| `Super + Shift + G` | Game mode |
| `Ctrl + Esc` | Show desktop |
| `Alt + Tab`, `Super + G` | Switch windows / all windows |
| `Super + K` | Full list |

## Install

```sh
git clone https://github.com/ApoBen/Ada-Hyprland
cd Ada-Hyprland
./kur.sh --paketler   # also installs packages (needs sudo; paru or yay for AUR)
```

If the packages are already there, just `./kur.sh`. It copies the config into your home; any file it replaces is moved to `~/.config/ada-yedek-DATE/`, so copying that folder back undoes it. Then pick **Hyprland** at the login screen.

Put your monitors, keyboard layout, browser and autostart programs in **`~/.config/hypr/kisisel.lua`**; the installer never touches that file again.

Optional black login screen (greetd + tuigreet):

```sh
sudo cp /etc/greetd/config.toml /etc/greetd/config.toml.yedek
sudo install -m644 ekstra/greetd.toml /etc/greetd/config.toml
```

## Layout

| Path | Purpose |
|---|---|
| `ev/.config/hypr/` | Hyprland (Lua), lock screen, idle, shortcut list |
| `ev/.config/quickshell/pencereler/` | Island, wave, Alt+Tab, clipboard, app grid, desktop menu, capture chooser (QML) |
| `ev/.local/bin/` | `ekran` (capture), `donustur` (convert), `tema` (theme), `duzen` (layouts), `seri` (serial), `ayarlar` (settings), `yt`, `ekran-ocr` |
| `ev/.local/share/kio/servicemenus/` | Dolphin's "Dönüştür" (convert) menu |
| `ev/.config/{kitty,fish,bash,fastfetch,btop}`, `starship.toml` | Terminal |
| `ev/.local/share/vicinae/` | AMOLED theme and the `all` command |
| `ekstra/` | Example `kisisel.lua`, login screen config |

## Tests

```sh
ekran --test      # crop and recording maths
donustur --test   # every conversion, with awkward file names
tema --test       # every palette
seri --test
node ~/.config/quickshell/pencereler/klasor.test.js
```

After editing the Hyprland config: `Hyprland --verify-config`.

## Thanks

[Hyprland](https://hypr.land), [Quickshell](https://quickshell.org), [Vicinae](https://github.com/vicinaehq/vicinae), [Satty](https://github.com/gabm/Satty), [Bibata](https://github.com/ful1e5/Bibata_Cursor) (cursors the pixel set does not draw come from it) and [Omarchy](https://omarchy.org) for the idea.

## License

[GPL-3.0-or-later](LICENSE).
