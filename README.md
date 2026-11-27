# Tifa Glacier rice

This repository stores the MangoWM/Dux Modular Shell setup, the paired wallpaper palette, terminal and Neovim themes, GTK/launcher styling, shell dotfiles, fonts, cursor theme, and image assets. Its `origin` remote is `https://github.com/KKLG-5090/minmayloearchrice.git`.

## Restore

Install the required packages listed in `packages/arch.txt` from your configured Arch repositories, then clone or copy this repository into your home directory. Run:

```sh
python3 rice.py restore --dry-run
python3 rice.py restore
```

The restore command backs up every path it replaces under `~/.local/share/rice-backups/<timestamp>/`. It substitutes the original home path with the target home path in copied configs and merges only the wallpaper fields into DMS session state. For a trial restore, use `python3 rice.py restore --target-home /tmp/rice-test-home`.

Log out and back in after restoring so DMS, MangoWM, GTK, and session environment variables are reloaded. DMS regenerates the Kitty, Alacritty, GTK, and Mango color files from `~/.config/dms/themes/tifa-ice.json` when it starts. It uses Glacier for light mode and the PC rice’s original palette for dark mode. `Super+Shift+M` toggles light and dark mode.

The Glacier wallpapers are restored from the snapshot. The PC rice’s wallpaper collection and per-monitor images are also available under `wallpapers/pc/`; copy or select them as desired. `wallpapers/pc/wallpaper.jpg` differs from the Glacier snapshot’s `Downloads/wallpaper.jpg`.

## Shared shortcuts

The Mango keybindings match the current desktop setup, including named scratchpads, workspace profiles, screenshot shortcuts and the wallpaper carousel. `Super+Shift+M` remains available here for this rice’s light/dark toggle. The included wallpaper carousel plugin must be enabled in DMS. The profile shortcuts use `swaync-client` for do-not-disturb; if SwayNC is not running those commands have no effect. The crop screenshot shortcut uses grim, Satty, jq and wl-clipboard. The DMS-managed bindings file starts with `# Kept by dms setup` to protect it from regeneration.

## Save a later revision

```sh
python3 rice.py capture
git add -A
git commit -m "Update rice"
git push origin main
```

The capture list is explicit in `rice.py`. It includes `.bashrc`, `.bash_profile`, `.gtkrc-2.0`, and `.Xresources`. It excludes `.gitconfig`, `.npmrc`, shell history, authentication files, KDE Connect device IDs, DMS launcher history, caches, downloads unrelated to the rice, and the Plasma removal script. The DMS session snapshot holds only wallpaper paths, light/dark state, and desktop widget positions. Check `git diff --cached` before pushing to any remote.

To restore an older Git version, check out that commit in a separate clone or worktree and run its `rice.py restore` script. The image files are included because the live DMS and fastfetch configs refer to them.
