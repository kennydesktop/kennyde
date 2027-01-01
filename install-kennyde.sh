#!/bin/bash
# install-kennyde.sh: install KennyDE on Arch Linux.
#
# Builds and installs, in order, the KennyDE packages that aren't in Arch's repos (all from
# their GitHub PKGBUILDs), plus KennyDE's default apps from the official repos, and sets up
# LightDM if no login screen is installed yet. Run it as your normal user (it asks for sudo).
#
#   ./install-kennyde.sh            KennyDE with its default apps
#   ./install-kennyde.sh --minimal  just the desktop (no browser, mail, office, media apps)
#   ./install-kennyde.sh --rog      also the ASUS ROG extras (GPU tray, ROG keys)
#   ./install-kennyde.sh --rebuild  build the KennyDE packages again even if installed (to update)
set -euo pipefail
MINIMAL=0; ROG=0; REBUILD=0
for a in "$@"; do case "$a" in --minimal) MINIMAL=1 ;; --rog) ROG=1 ;; --rebuild) REBUILD=1 ;; -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
  *) echo "unknown option $a"; exit 2 ;; esac; done
[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, not root (it uses sudo where needed)."; exit 1; }
command -v pacman >/dev/null || { echo "This installer is for Arch Linux."; exit 1; }

say() { printf '\n\033[1;36m== %s\033[0m\n' "$*"; }

say "Updating the system"
sudo pacman -Syu --needed --noconfirm git

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
# the dependency lists live in the kennyde repo (install/deps/), shared with the source installer
git clone -q --depth 1 https://github.com/kennydesktop/kennyde "$WORK/kennyde-src"
. "$WORK/kennyde-src/install/deps.sh"
DEPS="$WORK/kennyde-src/install/deps/arch.txt"

say "Installing build tools and KennyDE's desktop pieces"
# the volume tray talks PulseAudio (pactl): PipeWire's PulseAudio server, unless PulseAudio is used
SOUND=pipewire-pulse; pacman -Qq pulseaudio >/dev/null 2>&1 && SOUND=""
# shellcheck disable=SC2046
sudo pacman -S --needed --noconfirm $SOUND $(deps_for "$DEPS" build core apps)
if [ $MINIMAL = 0 ]; then
  say "Installing KennyDE's default apps"
  # shellcheck disable=SC2046
  sudo pacman -S --needed --noconfirm $(deps_for "$DEPS" extra-apps)
fi

# name | GitHub repo | branch | PKGBUILD folder : built in this order (each needs the ones before it)
PKGS=(
  "cairo-dock-kenny|kennydesktop/kennyde|main|packaging/cairo-dock-kenny"
  "cairo-dock-plug-ins-jeff|snekiepete/cairo-dock-plug-ins|jeff|packaging/arch"
  "cairo-tray|snekiepete/cairo-tray|main|packaging/arch"
  "kenny-glow-theme|snekiepete/kenny-glow|main|packaging/arch"
  "kennyde-artwork|kennydesktop/kennyde-artwork|main|packaging/arch"
  "kennyde|kennydesktop/kennyde|main|packaging/arch"
  "kennyde-preferences|kennydesktop/kennyde-preferences|main|packaging/arch"
)
[ $ROG = 1 ] && PKGS+=("kennyde-rog|kennydesktop/kennyde-rog|main|packaging/arch")
# laptops: the touchpad tray, when the machine has a touchpad
grep -qi touchpad /proc/bus/input/devices 2>/dev/null && PKGS+=("touchpad-tray|snekiepete/touchpad-tray|main|packaging/arch")

for entry in "${PKGS[@]}"; do
  IFS='|' read -r name repo branch dir <<<"$entry"
  if [ $REBUILD = 0 ] && pacman -Qq "$name" >/dev/null 2>&1; then
    echo "$name is already installed (use --rebuild to build it again)"; continue
  fi
  say "Building $name (github.com/$repo)"
  src="$WORK/src-${repo//\//-}-$branch"
  [ -d "$src" ] || git clone -q --depth 1 --branch "$branch" "https://github.com/$repo" "$src"
  mkdir -p "$WORK/$name" && cp -r "$src/$dir/." "$WORK/$name/"      # the PKGBUILD and any patches
  (cd "$WORK/$name" && makepkg -si --noconfirm --needed)
done

if ! systemctl is-enabled display-manager.service >/dev/null 2>&1; then
  say "Setting up the login screen (LightDM with Slick Greeter)"
  # shellcheck disable=SC2046
  sudo pacman -S --needed --noconfirm $(deps_for "$DEPS" login)
  sudo sed -i 's/^#\?greeter-session=.*/greeter-session=lightdm-slick-greeter/' /etc/lightdm/lightdm.conf
  sudo sed -i 's/^#\?user-session=.*/user-session=kennyde/' /etc/lightdm/lightdm.conf
  sudo systemctl enable lightdm.service
else
  echo "A login screen is already set up; choose \"KennyDE\" in its session list."
fi
sudo systemctl enable NetworkManager.service 2>/dev/null || true
# Bluetooth, when the machine has an adapter: BlueZ, the Blueman tray (it autostarts), and the service
if ls /sys/class/bluetooth/hci* >/dev/null 2>&1; then
  say "Setting up Bluetooth (BlueZ + Blueman)"
  # shellcheck disable=SC2046
  sudo pacman -S --needed --noconfirm $(deps_for "$DEPS" bluetooth)
  sudo systemctl enable --now bluetooth.service 2>/dev/null || true
fi

# the login screen's look: KennyDE wallpaper and theme (only if you have no greeter config yet)
if pacman -Qq lightdm-slick-greeter >/dev/null 2>&1 && [ ! -f /etc/lightdm/slick-greeter.conf ]; then
  say "Giving the login screen the KennyDE look"
  sudo tee /etc/lightdm/slick-greeter.conf >/dev/null <<'CONF'
[Greeter]
background=/usr/share/backgrounds/kennyde/kennyde-glow-denim-2560x1600.jpg
draw-user-backgrounds=false
draw-grid=false
theme-name=Kenny-Glow-Denim
icon-theme-name=Kenny-Glow-Denim
cursor-theme-name=Kenny-Glow-Denim-Cursors
cursor-theme-size=24
font-name=Inter 11
CONF
fi

say "KennyDE is installed"
echo "Reboot (or log out) and pick KennyDE at the login screen."
[ $ROG = 1 ] && echo "ROG keys: after your first KennyDE login, run: kennyde-keybinds /usr/share/kennyde-rog/kennyde-rog-keybinds.xml"
echo "Optional extras from the AUR: masterpdfeditor (PDFs), gtk-engine-murrine (older GTK 2 apps)."
