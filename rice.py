#!/usr/bin/env python3
"""Capture and restore the allowlisted desktop rice in this Git repository."""

import argparse
import json
import shutil
import subprocess
import tempfile
from datetime import datetime, timezone
from pathlib import Path


ROOT = Path(__file__).resolve().parent
SNAPSHOT = ROOT / "snapshot"
PATHS = (
    ".bashrc",
    ".bash_profile",
    ".gtkrc-2.0",
    ".Xresources",
    ".config/dms/settings.json",
    ".config/dms/themes",
    ".config/dms/plugins.lock.json",
    ".config/dms/plugins/dankKDEConnect.meta",
    ".config/dms/plugins/wallpaperCarousel",
    ".config/fish/config.fish",
    ".config/fish/quotes.txt",
    ".config/starship.toml",
    ".config/starship-dark.toml",
    ".config/atac/tifa-ice-light.toml",
    ".config/atac/tifa-ice-dark.toml",
    ".config/quickshell/theme-crossfade",
    ".config/mango/config.conf",
    ".config/mango/dms",
    ".config/mango/profiles",
    ".local/bin/mango-satty-screenshot",
    ".local/bin/dms-theme-crossfade",
    ".local/bin/watch-dms-terminal-theme",
    ".local/bin/atac-color-relay",
    ".local/bin/yazi-filemanager-service",
    ".local/share/dbus-1/services/org.freedesktop.FileManager1.service",
    ".local/share/applications/yazi.desktop",
    ".config/kitty/kitty.conf",
    ".config/kitty/dank-tabs.conf",
    ".config/kitty/dank-theme.conf",
    ".config/alacritty/alacritty.toml",
    ".config/alacritty/dank-theme.toml",
    ".config/nvim",
    ".config/fastfetch/config.jsonc",
    ".config/gtk-3.0",
    ".config/gtk-4.0",
    ".config/rofi",
    ".config/waybar",
    ".config/environment.d/90-dms.conf",
    ".config/xdg-desktop-portal/mango-portals.conf",
    ".config/xdg-desktop-portal-termfilechooser/config",
    ".config/mimeapps.list",
    ".config/fontconfig/fonts.conf",
    ".local/share/fonts/Sora",
    ".local/share/fonts/dotgothic16",
    ".local/share/fonts/maple-mono",
    ".local/share/fonts/zen-maru-gothic",
    ".local/share/icons/Tifa-Ice",
    ".icons/Cartoonish-Bold",
    ".icons/default/index.theme",
    "Downloads/wallpaper.jpg",
    "Downloads/tifa-glacier-dark.jpg",
    "Downloads/wallhaven-poj8ge_2.png",
    "Downloads/tifa-fan-character-art-4k-t3.jpg",
    "Downloads/i-animated-this-tifa-art-into-live-wallpapers-with-light-v0-5_fojgY_qe5iZJl5kU7HWr3A57UQuXT-MzrX7CEj1vc.webp",
    "Downloads/fetch.png",
)
SESSION_KEYS = (
    "configVersion",
    "isLightMode",
    "perModeWallpaper",
    "wallpaperPath",
    "wallpaperPathLight",
    "wallpaperPathDark",
    "desktopWidgetInstancePositions",
    "lockScreenAutoPositions",
    "islandFreePositions",
)


def copy_path(src: Path, dst: Path) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    if src.is_dir():
        shutil.copytree(src, dst, symlinks=True, ignore=shutil.ignore_patterns("icon-theme.cache"))
    else:
        shutil.copy2(src, dst, follow_symlinks=False)


def capture(home: Path) -> None:
    temp = Path(tempfile.mkdtemp(prefix=".snapshot-", dir=ROOT))
    try:
        (temp / "source-home.txt").write_text(str(home) + "\n")
        for relative in PATHS:
            src = home / relative
            if not src.exists():
                raise FileNotFoundError(src)
            copy_path(src, temp / "home" / relative)
        session = json.loads((home / ".local/state/dms/session.json").read_text())
        rice_session = {key: session[key] for key in SESSION_KEYS if key in session}
        (temp / "dms-session-rice.json").write_text(json.dumps(rice_session, indent=2) + "\n")
        if SNAPSHOT.exists():
            shutil.rmtree(SNAPSHOT)
        temp.rename(SNAPSHOT)
        capture_package_versions()
        print(f"Captured {len(PATHS)} paths into {SNAPSHOT}")
    finally:
        if temp.exists():
            shutil.rmtree(temp)


def capture_package_versions() -> None:
    lines = ["package\tversion\tsource"]
    for filename, source in (("arch.txt", "repo"), ("foreign.txt", "foreign")):
        for name in (ROOT / "packages" / filename).read_text().splitlines():
            name = name.strip()
            if not name or name.startswith("#"):
                continue
            result = subprocess.run(["pacman", "-Q", name], capture_output=True, text=True)
            version = result.stdout.strip().split(maxsplit=1)[-1] if result.returncode == 0 else "missing"
            lines.append(f"{name}\t{version}\t{source}")
    (ROOT / "packages" / "versions.tsv").write_text("\n".join(lines) + "\n")


def replace_home(path: Path, old: bytes, new: bytes) -> None:
    paths = path.rglob("*") if path.is_dir() else (path,)
    for item in paths:
        if item.is_symlink() or not item.is_file():
            continue
        data = item.read_bytes()
        if old in data:
            item.write_bytes(data.replace(old, new))


def restore(home: Path, dry_run: bool) -> None:
    old_home = (SNAPSHOT / "source-home.txt").read_text().strip().encode()
    if not old_home:
        raise ValueError("Snapshot has no source home")
    if home == Path("/"):
        raise ValueError("Refusing to restore into /")
    missing = [relative for relative in PATHS if not (SNAPSHOT / "home" / relative).exists()]
    if missing:
        raise FileNotFoundError(f"Incomplete snapshot: {missing}")
    session_path = home / ".local/state/dms/session.json"
    backup = home / ".local/share/rice-backups" / datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    for relative in PATHS:
        dst = home / relative
        print(f"{'Would restore' if dry_run else 'Restoring'} {dst}")
        if dry_run:
            continue
        if dst.exists() or dst.is_symlink():
            saved = backup / relative
            saved.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(str(dst), str(saved))
        copy_path(SNAPSHOT / "home" / relative, dst)
        replace_home(dst, old_home, str(home).encode())
    print(f"{'Would merge' if dry_run else 'Merging'} wallpaper choices into {session_path}")
    if dry_run:
        return
    session_path.parent.mkdir(parents=True, exist_ok=True)
    if session_path.exists():
        saved = backup / ".local/state/dms/session.json"
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(session_path, saved)
        session = json.loads(session_path.read_text())
    else:
        session = {}
    rice_session = json.loads((SNAPSHOT / "dms-session-rice.json").read_text())
    for key, value in rice_session.items():
        if isinstance(value, str):
            value = value.replace(old_home.decode(), str(home))
        session[key] = value
    temp = session_path.with_suffix(".json.tmp")
    temp.write_text(json.dumps(session, indent=2) + "\n")
    temp.replace(session_path)
    for command in (
        ["fc-cache", "-f", str(home / ".local/share/fonts")],
        ["gtk-update-icon-cache", "-f", str(home / ".local/share/icons/Tifa-Ice")],
    ):
        if shutil.which(command[0]):
            subprocess.run(command, check=True)
    print(f"Restore complete. Previous files, if any, are in {backup}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("capture", "restore"))
    parser.add_argument("--target-home", type=Path, default=Path.home())
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    if args.action == "capture":
        if args.dry_run or args.target_home.expanduser().resolve() != Path.home().resolve():
            parser.error("capture only supports the current home without --dry-run")
        capture(Path.home())
    else:
        restore(args.target_home.expanduser().resolve(), args.dry_run)
