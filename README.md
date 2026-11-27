# Tifa Ice rice

This repository stores the MangoWM/Dux Modular Shell setup, the paired wallpaper palette, terminal and Neovim themes, GTK/launcher styling, shell dotfiles, fonts, cursor theme, and image assets. Its `origin` remote is `https://github.com/KKLG-5090/minmayloearchrice.git`.

## Restore

Check the package lists first. `packages/arch.txt` contains repository packages; `packages/foreign.txt` contains the Dux companion apps installed outside the configured repositories. The installer updates and installs the repository packages with pacman, then uses `yay` for the foreign packages. From this repository, run:

```sh
packages/install.sh --check
packages/install.sh --install
```

On a fresh install, `yay` must be available before the foreign package step. Package versions captured from this machine are in `packages/versions.tsv`; the installer uses current package versions. After installing packages, restore the home files:

```sh
python3 rice.py restore --dry-run
python3 rice.py restore
```

For a fresh graphical login, the current greetd configuration is saved at `system/greetd/config.toml`. Install it with `sudo install -Dm644 system/greetd/config.toml /etc/greetd/config.toml`, then enable greetd with `sudo systemctl enable greetd` if it is not already enabled. These system changes are not performed by the home restore script.

The restore command backs up every path it replaces under `~/.local/share/rice-backups/<timestamp>/`. It substitutes the original home path with the target home path in copied configs and merges only the wallpaper fields into DMS session state. For a trial restore, use `python3 rice.py restore --target-home /tmp/rice-test-home`.

Log out and back in after restoring so DMS, MangoWM, GTK, and session environment variables are reloaded. DMS regenerates the Kitty, Alacritty, GTK, and Mango color files from `~/.config/dms/themes/tifa-ice.json` when it starts. `Super+Shift+M` toggles light and dark mode.

## Save a later revision

```sh
python3 rice.py capture
git add -A
git commit -m "Update rice"
git push origin main
```

The capture list is explicit in `rice.py`. It includes `.bashrc`, `.bash_profile`, `.gtkrc-2.0`, and `.Xresources`. It excludes `.gitconfig`, `.npmrc`, shell history, authentication files, KDE Connect device IDs, DMS launcher history, caches, downloads unrelated to the rice, and the Plasma removal script. The DMS session snapshot holds only wallpaper paths, light/dark state, and desktop widget positions. Check `git diff --cached` before pushing to any remote.

The Nier sound theme is a separate, locally installed theme whose own README says the audio belongs to the game's artists. Its name is retained in GTK settings, but the audio files are not copied into this repository.

To restore an older Git version, check out that commit in a separate clone or worktree and run its `rice.py restore` script. The image files are included because the live DMS and fastfetch configs refer to them.
