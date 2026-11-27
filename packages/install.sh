#!/usr/bin/env bash
set -euo pipefail

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
mapfile -t repo_packages < "$package_dir/arch.txt"
mapfile -t foreign_packages < "$package_dir/foreign.txt"

case "${1:---check}" in
  --check)
    missing=0
    for package in "${repo_packages[@]}" "${foreign_packages[@]}"; do
      if ! pacman -Qq "$package" >/dev/null 2>&1; then
        printf 'Missing: %s\n' "$package"
        missing=1
      fi
    done
    if (( missing == 0 )); then
      echo 'All rice packages are installed.'
    fi
    exit "$missing"
    ;;
  --install)
    sudo pacman -Syu --needed "${repo_packages[@]}"
    if ! command -v yay >/dev/null 2>&1; then
      echo 'Install an AUR helper such as yay, then install packages/foreign.txt.' >&2
      exit 1
    fi
    yay -S --needed "${foreign_packages[@]}"
    ;;
  *)
    echo "Usage: $0 [--check|--install]" >&2
    exit 2
    ;;
esac
