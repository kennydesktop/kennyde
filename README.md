# KennyDE

A desktop session for Arch and Gentoo, put together from existing parts:
Openbox (windows), Cairo-Dock with Cairo-Tray and the GMenu Session menu (dock,
menu, tray), picom (compositor), xfsettingsd (settings), the Kenny Glow theme and
Desktop Preferences (control center).

After installing, pick **KennyDE** on the login screen.

## What starts, and in what order

1. **The KennyDE core, in order**, set in `~/.config/kennyde/session.conf` (copied
   from `/usr/share/kennyde/session.conf` on first login): settings daemon
   (`xfsettingsd`), polkit agent, compositor (`picom`, reading
   `~/.config/picom/picom.conf`), Cairo-Tray watcher, dock. The order matters: the
   tray watcher must be up before the dock and tray apps.
2. **Everything else from the standard XDG autostart folders**
   (`~/.config/autostart/`, `/etc/xdg/autostart/`): tray apps, power manager and
   anything that installs an autostart entry. KennyDE ships entries (marked
   `OnlyShowIn=KennyDE`) for the power manager, Flameshot, touchpad-tray and
   Arch-Update, and puts an `nm-applet --indicator` entry in your
   `~/.config/autostart` on first login so the network icon shows in Cairo-Tray.
   To turn an entry off, put a copy with `Hidden=true` in `~/.config/autostart`.
3. Your own `~/.config/kennyde/autostart.sh`, if it exists.

Each program starts once, even if several entries list it, and nothing the core
already started is started again.

To see what would start, without starting anything:
`KENNYDE_DRYRUN=1 /usr/lib/kennyde/kennyde-autostart`.

## Install

```sh
make install          # PREFIX=/usr, SYSCONFDIR=/etc by default; DESTDIR for packaging
```

Arch: `packaging/arch/PKGBUILD`.

## License

GPL-3.0-or-later
