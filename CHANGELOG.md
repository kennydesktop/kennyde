# Changelog

## 0.2.0 (2027-01-01)

KennyDE 0.2: stable and portable.
- Portable: suspend uses `loginctl` (logind or elogind); without systemd, `kenny-menu --watch` keeps the Applications menu current.
- Installers: `install-kennyde-source.sh` builds every part on any distro (`make install`), with dependency lists per distro in `install/deps/` (Arch, Gentoo draft); `install-kennyde.sh` (Arch packages) reads the same lists and builds the patched dock.
- Version file: every KennyDE part installs `/usr/share/kennyde/versions/<name>`.
- cairo-dock-kenny: Cairo-Dock 3.7.0 with taller applets and their reflections.
- kenny-winsize: apps open at their last size (and, optionally, position).
- Looks: Kenny Gemstone; Looks set the dock clock and a display font (Kenny Sans for titles and menus).
- kenny-iconalias: one shared list of odd icon names, linked into every KennyDE icon theme.
- Right-click menu (Quick, Applications menu, obmenu-generator), kenny-open, kenny-obmenu; kenny-menu: your own sections and sub-menus.
- Bluetooth set up by the installer when there's an adapter.
