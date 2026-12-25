<p align="center">
  <img src="https://raw.githubusercontent.com/kennydesktop/kennyde-artwork/main/icons/hicolor/256x256/apps/kennyde.png" width="160" alt="KennyDE logo">
</p>

<h1 align="center">KennyDE</h1>

<p align="center"><b>A glass-and-glow desktop for Arch Linux, built on Openbox and Cairo-Dock.</b></p>

<p align="center"><img src="docs/screenshot.png" alt="KennyDE desktop" width="820"></p>

KennyDE is a complete, lightweight X11 desktop put together from proven parts: Openbox
for windows, Cairo-Dock with Cairo-Tray for the dock, menu and tray, picom for shadows
and glow, xsettingsd for live theme and font settings, autorandr for monitors, the Kenny Glow theme, and KennyDE Preferences as its
control center.

- **One-command install** on Arch: builds everything that isn't in Arch's repos, sets up a
  login screen if you have none
- **Works for every user out of the box**: theme, dock, wallpaper, fonts, keys and default
  apps ship as system defaults, and anything you change in `~/.config` wins
- **Standards-based**: XDG autostart (in phases), menus, default apps (`kennyde-mimeapps.list`)
  and portals, so apps behave like on any other desktop
- **Laptop-ready**: volume, battery and network in the tray, media and Fn keys, an on-screen
  volume display; [extras for ASUS ROG laptops](https://github.com/kennydesktop/kennyde-rog)

**Quick install:** see [Install on Arch Linux](#install-on-arch-linux) below, then pick
**KennyDE** on the login screen.

| Repository | What it is |
|---|---|
| [kennyde](https://github.com/kennydesktop/kennyde) | the desktop: session, startup, defaults, menu, trays, keys, installer |
| [kennyde-artwork](https://github.com/kennydesktop/kennyde-artwork) | logo, icons, wallpapers, login badge (CC BY-SA 4.0) |
| [kennyde-rog](https://github.com/kennydesktop/kennyde-rog) | ASUS ROG laptop extras: GPU tray, ROG keys |
| [kenny-glow](https://github.com/snekiepete/kenny-glow) | the Kenny Glow theme (icons, cursors, GTK, Openbox) |
| [cairo-tray](https://github.com/snekiepete/cairo-tray), [cairo-dock-plug-ins](https://github.com/snekiepete/cairo-dock-plug-ins/tree/jeff) | Cairo-Dock's tray (StatusNotifier) and plug-ins |
| [kennyde-preferences](https://github.com/kennydesktop/kennyde-preferences) | the control center |

Status: **v0.1.0**, the first release. Arch Linux; Gentoo is planned.

## How it works

### What starts, and in what order

Everything starts from the standard XDG autostart folders (`~/.config/autostart/`,
`/etc/xdg/autostart/`), in phases (the `X-GNOME-Autostart-Phase` key):

| Phase | KennyDE starts |
|---|---|
| Initialization | settings daemon (`xsettingsd`, via `kennyde-settings`), polkit agent |
| WindowManager | compositor (`picom`, reading `~/.config/picom/picom.conf`) |
| Panel | Cairo-Tray watcher (waits until it's on D-Bus) |
| Desktop | Cairo-Dock |
| Applications | everything else: power manager, Flameshot, touchpad-tray, Arch-Update, tray apps, and anything that installs an autostart entry |

The core entries are `/etc/xdg/autostart/kennyde-*.desktop`, marked
`OnlyShowIn=KennyDE` so other desktops ignore them. KennyDE also puts an
`nm-applet --indicator` entry in your `~/.config/autostart` on first login so the
network icon shows in Cairo-Tray.

**To change or turn off any part**, put a file with the same name in
`~/.config/autostart`: your own `Exec=` replaces the command (another compositor
or dock, say), and `Hidden=true` turns it off.

Each program starts once, even if several entries list it.

To see what would start, without starting anything:
`KENNYDE_DRYRUN=1 /usr/lib/kennyde/kennyde-autostart`.

## Menu and trays

- `kenny-menu` arranges the Applications Menu (sections, sub-menus, newly installed apps
  sorted by category). It runs at login, and `kenny-menu-sync.path` (systemd user unit,
  started by the session) re-runs it whenever apps are installed or removed.
  `kenny-menu --undo` removes the layout.
- `kenny-volume-tray`: volume in Cairo-Tray, scroll to change it, on-screen pop-up.
- `kenny-battery-tray`: battery level and time left.

Both trays use the Kenny Glow icons when the icon theme has them, and the standard
freedesktop icons otherwise.

## Laptop keys

KennyDE's default Openbox config binds the volume, mute, mic-mute, touchpad and sleep keys,
and Super+F12 for airplane mode (`kenny-fnkey`). If you already have your own
`~/.config/openbox/rc.xml`, `kennyde-keybinds` merges them in without touching keys you've
bound yourself. ROG laptops: see [kennyde-rog](https://github.com/kennydesktop/kennyde-rog).

## Default applications

`/etc/xdg/kennyde-mimeapps.list` sets what opens what in a KennyDE session:
PCManFM (folders), Firefox (web), Thunderbird (mail, calendar), l3afpad (text),
Ristretto (images), Master PDF Editor (PDF, Firefox if it isn't installed), mpv
(video, music), Xarchiver (archives), LibreOffice (office files). Your own choices
in `~/.config/mimeapps.list` always win.

## Portals

`/usr/share/xdg-desktop-portal/kennyde-portals.conf` picks the GTK portal for file
dialogs, "open with", printing and settings in Flatpak apps and Firefox, and
gnome-keyring for stored passwords.

## Power

`/usr/share/polkit-1/rules.d/49-kennyde-power.rules` lets local admin (wheel) users suspend,
hibernate and change screen brightness without a password prompt, so the power manager
never asks for one (for example when its idle timer fires just after you unlock).

## Defaults for every user

KennyDE's look and settings ship as system defaults, so a new user gets the
KennyDE desktop on first login:

- `/etc/xdg/kennyde/`: Openbox (`openbox/rc.xml`, `menu.xml`), picom, GTK 3,
  xsettingsd (theme, icons, cursor, fonts), power manager, PCManFM. The session
  puts this folder first in `XDG_CONFIG_DIRS`, so each program reads it unless you
  have your own file in `~/.config`, which always wins.
- `/usr/share/kennyde/cairo-dock/`: the KennyDE dock, copied to `~/.config/cairo-dock`
  on first login (Cairo-Dock doesn't read `/etc/xdg`).
- The wallpaper (from [kennyde-artwork](https://github.com/kennydesktop/kennyde-artwork)).
  `~/.fehbg` (what `feh --bg-fill` writes) replaces it.

Fonts: Inter (interface) and JetBrains Mono (monospace). Terminal: XTerm, styled by
`/usr/share/kennyde/Xresources` (your `~/.Xresources` wins).

## Install on Arch Linux

```sh
curl -fsSLO https://raw.githubusercontent.com/kennydesktop/kennyde/main/install-kennyde.sh
less install-kennyde.sh          # read it first
bash install-kennyde.sh          # --minimal: no default apps; --rog: ASUS ROG extras
```

It builds the KennyDE packages that aren't in Arch's repos from their GitHub PKGBUILDs
(Cairo-Dock plug-ins with Cairo-Tray, the Kenny Glow theme, KennyDE and its artwork,
KennyDE Preferences), installs KennyDE's default apps, and sets up LightDM if you have
no login screen yet. Then pick **KennyDE** at the login screen.

## Install from source

```sh
make install          # PREFIX=/usr, SYSCONFDIR=/etc by default; DESTDIR for packaging
```

Arch: `packaging/arch/PKGBUILD`.

## Artwork

The logo, icons, login badge and wallpapers are in their own repo,
[kennyde-artwork](https://github.com/kennydesktop/kennyde-artwork), under CC BY-SA 4.0.

## License

GPL-3.0-or-later

## Docs

- [KennyOS and KennyDE plan](docs/plan.md): mission, scope, phases and decisions.
- [KennyDE icon set standard](docs/icon-standard.md): how every KennyDE icon set is drawn, named and delivered.
