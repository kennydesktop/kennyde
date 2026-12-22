# KennyDE

A desktop session for Arch and Gentoo, put together from existing parts:
Openbox (windows), Cairo-Dock with Cairo-Tray and the GMenu Session menu (dock,
menu, tray), picom (compositor), xfsettingsd (settings), the Kenny Glow theme and
Desktop Preferences (control center).

After installing, pick **KennyDE** on the login screen.

## What starts, and in what order

Everything starts from the standard XDG autostart folders (`~/.config/autostart/`,
`/etc/xdg/autostart/`), in phases (the `X-GNOME-Autostart-Phase` key):

| Phase | KennyDE starts |
|---|---|
| Initialization | settings daemon (`xfsettingsd`), polkit agent |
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

## Defaults for every user

KennyDE's look and settings ship as system defaults, so a new user gets the
KennyDE desktop on first login:

- `/etc/xdg/kennyde/`: Openbox (`openbox/rc.xml`, `menu.xml`), picom, GTK 3,
  xfsettingsd (theme, icons, cursor, fonts), power manager, PCManFM. The session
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
Desktop Preferences), installs KennyDE's default apps, and sets up LightDM if you have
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
