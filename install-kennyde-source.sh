#!/bin/bash
# install-kennyde-source.sh: install KennyDE from source on any Linux distro.
#
# Builds every KennyDE part from its GitHub repo and installs it with `make install` /
# `cmake --install` (PREFIX=/usr). On Arch and Gentoo it first installs the dependencies from
# install/deps/<distro>.txt; anywhere else it lists what KennyDE needs and lets you install it.
# On Arch, install-kennyde.sh (real packages, easy to remove and update) is the better choice.
#
#   ./install-kennyde-source.sh              the desktop and its parts
#   ./install-kennyde-source.sh --rog        also the ASUS ROG extras (GPU tray, ROG keys)
#   ./install-kennyde-source.sh --no-deps    skip installing dependencies
#   ./install-kennyde-source.sh --stock-dock use your distro's Cairo-Dock (no taller applets)
#   PREFIX=/usr/local ./install-kennyde-source.sh   somewhere else than /usr
set -euo pipefail
ROG=0; DEPS_ON=1; STOCK_DOCK=0
for a in "$@"; do case "$a" in
  --rog) ROG=1 ;; --no-deps) DEPS_ON=0 ;; --stock-dock) STOCK_DOCK=1 ;;
  -h|--help) sed -n '2,14p' "$0"; exit 0 ;;
  *) echo "unknown option $a"; exit 2 ;; esac; done
[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, not root (it uses sudo where needed)."; exit 1; }
PREFIX=${PREFIX:-/usr}
CAIRO_DOCK_VERSION=3.7.0
say() { printf '\n\033[1;36m== %s\033[0m\n' "$*"; }

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
fetch() {   # fetch REPO BRANCH -> folder
  local dir="$WORK/${1//\//-}"
  [ -d "$dir" ] || git clone -q --depth 1 --branch "$2" "https://github.com/$1" "$dir"
  echo "$dir"
}
KD=$(fetch kennydesktop/kennyde main)
# shellcheck source=install/deps.sh
. "$KD/install/deps.sh"

# ---- dependencies ----
. /etc/os-release
distro=""
for id in $ID ${ID_LIKE:-}; do
  case "$id" in arch) distro=arch ;; gentoo) distro=gentoo ;; esac
  [ -n "$distro" ] && break
done
if [ $DEPS_ON = 1 ] && [ -n "$distro" ]; then
  say "Installing dependencies ($distro)"
  list="$KD/install/deps/$distro.txt"
  # shellcheck disable=SC2046
  case "$distro" in
    arch)   sudo pacman -S --needed --noconfirm $(deps_for "$list" build core apps) ;;
    gentoo) sudo emerge --noreplace --ask=n $(deps_for "$list" build core apps) ;;
  esac
elif [ $DEPS_ON = 1 ]; then
  say "Dependencies"
  echo "There's no dependency list for \"$ID\" yet. KennyDE needs, by function (Arch names, to find yours):"
  sed -n '/^# \[build\]/,/^# \[extra-apps\]/p' "$KD/install/deps/arch.txt" | grep -v '^# \[extra'
  read -rp "Press Enter once they're installed (or Ctrl+C to stop) " _
fi

build_cmake() {   # build_cmake SOURCE [cmake options]: configure, build, sudo install
  local src="$1"; shift
  cmake -B "$src/build" -S "$src" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DCMAKE_INSTALL_LIBDIR=lib -Wno-dev "$@" >/dev/null
  cmake --build "$src/build" -j"$(nproc)" >/dev/null
  sudo cmake --install "$src/build" >/dev/null
}

# ---- the dock: Cairo-Dock with KennyDE's patches (taller applets, their reflections) ----
if [ $STOCK_DOCK = 0 ]; then
  say "Building Cairo-Dock $CAIRO_DOCK_VERSION with KennyDE's patches"
  curl -fsSL "https://github.com/Cairo-Dock/cairo-dock-core/archive/refs/tags/$CAIRO_DOCK_VERSION.tar.gz" \
    | tar -xz -C "$WORK"
  core="$WORK/cairo-dock-core-$CAIRO_DOCK_VERSION"
  for p in "$KD"/packaging/cairo-dock-kenny/*.patch; do patch -d "$core" -Np1 -i "$p" >/dev/null; done
  build_cmake "$core"
fi

say "Building Cairo-Dock's plug-ins (with the GMenu session menu)"
build_cmake "$(fetch snekiepete/cairo-dock-plug-ins jeff)"
say "Building Cairo-Tray"
build_cmake "$(fetch snekiepete/cairo-tray main)"

# ---- the rest: plain make install ----
PARTS=(
  "snekiepete/kenny-glow|Kenny Glow themes"
  "kennydesktop/kennyde-artwork|KennyDE artwork and fonts"
  "kennydesktop/kennyde|KennyDE"
  "kennydesktop/kennyde-preferences|KennyDE Preferences"
)
grep -qi touchpad /proc/bus/input/devices 2>/dev/null && PARTS+=("snekiepete/touchpad-tray|the touchpad tray")
[ $ROG = 1 ] && PARTS+=("kennydesktop/kennyde-rog|the ROG extras")
for entry in "${PARTS[@]}"; do
  IFS='|' read -r repo label <<<"$entry"
  say "Installing $label"
  src=$(fetch "$repo" main)
  make -C "$src" -s >/dev/null
  sudo make -C "$src" -s install PREFIX="$PREFIX" >/dev/null
done

command -v gtk-update-icon-cache >/dev/null && for t in "$PREFIX"/share/icons/*/; do
  [ -f "$t/index.theme" ] && sudo gtk-update-icon-cache -qf "$t" 2>/dev/null || true; done
command -v fc-cache >/dev/null && sudo fc-cache -f >/dev/null 2>&1 || true

say "KennyDE is installed"
echo "Pick \"KennyDE\" in your login screen's session list (LightDM with Slick Greeter suggested)."
echo "Each part can be removed again with 'sudo make uninstall' in its repo."
[ $ROG = 1 ] && echo "ROG keys: after your first KennyDE login, run: kennyde-keybinds $PREFIX/share/kennyde-rog/kennyde-rog-keybinds.xml"
true
