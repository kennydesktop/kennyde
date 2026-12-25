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

say "Updating the system and installing build tools"
sudo pacman -Syu --needed --noconfirm base-devel git

# name | GitHub repo | branch : built in this order (each needs the ones before it)
PKGS=(
  "cairo-dock-plug-ins-jeff|snekiepete/cairo-dock-plug-ins|jeff"
  "cairo-tray|snekiepete/cairo-tray|main"
  "kenny-glow-theme|snekiepete/kenny-glow|main"
  "kennyde-artwork|kennydesktop/kennyde-artwork|main"
  "kennyde|kennydesktop/kennyde|main"
  "kennyde-preferences|kennydesktop/kennyde-preferences|main"
)
[ $ROG = 1 ] && PKGS+=("kennyde-rog|kennydesktop/kennyde-rog|main")
# laptops: the touchpad tray, when the machine has a touchpad
grep -qi touchpad /proc/bus/input/devices 2>/dev/null && PKGS+=("touchpad-tray|snekiepete/touchpad-tray|main")

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
for entry in "${PKGS[@]}"; do
  IFS='|' read -r name repo branch <<<"$entry"
  if [ $REBUILD = 0 ] && pacman -Qq "$name" >/dev/null 2>&1; then
    echo "$name is already installed (use --rebuild to build it again)"; continue
  fi
  say "Building $name (github.com/$repo)"
  mkdir -p "$WORK/$name"
  curl -fsSL "https://raw.githubusercontent.com/$repo/$branch/packaging/arch/PKGBUILD" -o "$WORK/$name/PKGBUILD"
  (cd "$WORK/$name" && makepkg -si --noconfirm --needed)
done

say "Installing KennyDE's desktop pieces"
# the volume tray talks PulseAudio (pactl): PipeWire's PulseAudio server, unless PulseAudio is used
SOUND=pipewire-pulse; pacman -Qq pulseaudio >/dev/null 2>&1 && SOUND=""
sudo pacman -S --needed --noconfirm $SOUND \
  xorg-server networkmanager picom xfce4-power-manager polkit-gnome network-manager-applet flameshot feh xterm xorg-xrdb \
  xdg-desktop-portal-gtk upower libpulse wireplumber inter-font ttf-jetbrains-mono \
  pcmanfm l3afpad xarchiver ristretto
if [ $MINIMAL = 0 ]; then
  say "Installing KennyDE's default apps"
  sudo pacman -S --needed --noconfirm firefox thunderbird mpv libreoffice-fresh
fi

if ! systemctl is-enabled display-manager.service >/dev/null 2>&1; then
  say "Setting up the login screen (LightDM with Slick Greeter)"
  sudo pacman -S --needed --noconfirm lightdm lightdm-slick-greeter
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
  sudo pacman -S --needed --noconfirm bluez bluez-utils blueman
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
