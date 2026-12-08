# Tifa Glacier

A Tifa-inspired **MangoWM + Dux Modular Shell** rice for Arch Linux. Glacier's cool light palette pairs with the original dark palette from the companion [PC configs](https://github.com/KKLG-5090/pc_configs) setup. Both share the same Mango shortcuts.

![Glacier wallpaper](snapshot/home/Downloads/wallpaper.jpg)

<sub>One of the included Glacier wallpapers.</sub>

## The setup

| Component | Choice |
| --- | --- |
| OS | Arch Linux |
| Window manager | MangoWM on Wayland |
| Shell and bar | Dux Modular Shell |
| Theme | Glacier light / original PC dark |
| Terminals | Kitty and Alacritty with Fish and Starship |
| Editor | Neovim |
| Launcher | DMS Spotlight; Rofi configuration also included |
| File picker and folder opener | Yazi through `xdg-desktop-portal-termfilechooser` and `org.freedesktop.FileManager1` |
| Fonts | Zen Maru Gothic for DMS, Maple Mono NF for Kitty, plus Sora and DotGothic16 |
| Cursor | Breeze |

The snapshot includes GTK styling, Fish and Starship configurations, fonts, image assets, MIME defaults, and DMS settings. Fish selects the light or dark Starship and Atac themes from the DMS-generated Kitty palette; the saved watcher updates an open prompt when the theme changes. DMS generates the terminal, GTK and Mango colors from [`tifa-ice.json`](snapshot/home/.config/dms/themes/tifa-ice.json).

## Shortcuts

`Super` is the Windows/logo key. The full binding list lives in [`snapshot/home/.config/mango/`](snapshot/home/.config/mango/).

| Keys | Action |
| --- | --- |
| `Super + Shift + M` | Switch light / dark theme |
| `Super + Enter` | Open plain Kitty |
| `Super + T` | Open plain Kitty |
| `Super + Space` | Open launcher |
| `Super + Q` | Close window |
| `Super + H / J / K / L` | Focus a window |
| `Super + 1–9` | Switch workspace |
| `Super + Shift + 1–9` | Move window to workspace |
| `Super + Alt + Enter` | Toggle terminal scratchpad |
| `Super + Alt + Y / B / E` | Toggle Yazi / btop / Neovim scratchpad |
| `Super + Ctrl + W` | Open wallpaper carousel |
| `Alt + Shift + S` | Capture and crop a screenshot |
| `Ctrl + Shift + S` | Capture the full screen |

Enable the included wallpaper carousel plugin in DMS. Profile shortcuts use `swaync-client` for do-not-disturb; SwayNC must be running for that part to work.

`Super + Enter` and `Super + T` open Kitty without Zellij. Zellij remains available to start manually with `zellij`. The theme shortcut uses the saved Quickshell crossfade overlay when its dependencies are available.

## Install and restore

Review [`packages/arch.txt`](packages/arch.txt) and [`packages/foreign.txt`](packages/foreign.txt), then check or install the package inventory:

```sh
packages/install.sh --check
packages/install.sh --install
```

The installer uses pacman for repository packages and `yay` for the foreign packages. Install `yay` first on a new system. [`packages/versions.tsv`](packages/versions.tsv) records versions from the capture machine; installation uses current versions. Review hardware-specific monitor and input settings before restoring.

The capture includes Fish and Starship settings. To make Fish the login shell on a restored system, run `chsh -s /usr/bin/fish` and log in again; the home restore does not change the account's login shell.

The Yazi file picker needs `xdg-desktop-portal-termfilechooser-hunkyburrito-git` from the foreign package list. After installing it, restart the user portal with `systemctl --user restart xdg-desktop-portal.service` and reopen the browser. The Mango portal config prefers Yazi for upload/save dialogs and falls back to GTK when the terminal picker is unavailable. Browser "Show in folder" actions use the saved per-user `org.freedesktop.FileManager1` service to open Yazi in Kitty. Direct folder opens use the saved `yazi.desktop` entry. Both require `python-gobject`, Kitty, and Yazi; a new login makes the D-Bus service override reliable if another file manager already owns its name.

For Firefox-based browsers that still use a graphical picker, set `widget.use-xdg-desktop-portal.file-picker` to `1` in `about:config`, then restart the browser. Apps must request the FileChooser portal for this setting to apply.

```sh
git clone https://github.com/KKLG-5090/minmayloearchrice.git
cd minmayloearchrice
python3 rice.py restore --dry-run
python3 rice.py restore
```

The restore script backs up replaced paths under `~/.local/share/rice-backups/<timestamp>/`, rewrites the original home path for the destination, and merges the saved wallpaper and shared desktop widget fields into DMS session state. Monitor-specific widget positions stay local to each device. Run it while DMS is stopped, then log out and back in.

The current greetd configuration is saved in [`system/greetd/config.toml`](system/greetd/config.toml). Installing it requires a separate system-level step; the home restore does not change `/etc/greetd`.

For a trial restore into a separate directory:

```sh
python3 rice.py restore --target-home /tmp/rice-test-home
```

## Wallpapers

The saved light wallpaper is the original Glacier `wallpaper.jpg`; the restored dark wallpaper is `tifa-glacier-dark.jpg`. Both are under [`snapshot/home/Downloads/`](snapshot/home/Downloads/) and are restored to `~/Downloads`. The newer `wallhaven-poj8ge_2.png` and the remaining PC wallpaper collection are also included. The PC and Glacier `wallpaper.jpg` files are different images.

If DMS is running while the wallpaper paths change, apply both images through its live IPC from your desktop terminal:

```sh
sh apply-wallpapers.sh
```

## Repository layout

```text
snapshot/home/          Rice configuration, themes, fonts and Glacier images
snapshot/               DMS session fields and source-home information
packages/arch.txt       Package inventory for this rice
wallpapers/pc/          Companion PC wallpaper collection
rice.py                 Capture and restore script
```

## Update the snapshot

After changing the live rice, capture a new snapshot and review the result:

```sh
python3 rice.py capture
git diff
git add -A
git diff --cached
git commit -m "Update rice"
git push origin main
```

The explicit capture list is in [`rice.py`](rice.py). It includes shell startup files and excludes authentication files, Git credentials, shell history, KDE Connect device IDs, DMS launcher history and caches. The DMS session snapshot contains wallpaper and desktop widget fields. Review changes for private information before pushing. The Nier sound theme is installed separately; its audio is not included. Third-party themes and artwork retain their respective licenses.

To restore an older Git version, check out that commit in a separate clone or worktree and run its `rice.py restore` script.
