# KennyOS and KennyDE plan

_Kept in the kennyde repo (docs/plan.md); this copy is the one to edit. Last updated 2026-12-25._

## The short answer

Do one short KennyDE milestone first (**KennyDE 0.2: stable and portable**), then shift the main focus to KennyOS. Keep building the rest of KennyDE alongside, driven by what the OS needs.

Why this order: KennyOS will consume KennyDE as packages. If KennyDE is versioned, installs cleanly with `make install` on any distro, and has no Arch-only pieces left, the OS work never has to reach into KennyDE’s code, and KennyDE stays usable on its own (Arch, Gentoo, or anything else). The rest of the DE work (dropping the last Xfce parts, KennyDE Settings) doesn’t block the OS and fits better once the OS shows what it needs.

## Mission and scope

**KennyDE is a light, good-looking desktop made of small standalone apps**: Openbox, picom and Cairo-Dock at its heart, tied together by Looks and KennyDE’s own tools, and portable to any Linux distro. Each piece does one job and can be swapped; nothing depends on another desktop’s components.

KennyDE comes in two tiers. **Core** is what makes it a desktop; removing a core piece breaks something. **Default apps** are KennyDE’s suggestions; swapping one never breaks the desktop.

### Core

| Part | What KennyDE uses | Status |
| --- | --- | --- |
| Login screen | LightDM with Slick Greeter | In use |
| Window manager and effects | Openbox (openbox-kenny) with picom | In use |
| Dock, Applications menu, tray | Cairo-Dock with Jeff’s plug-ins (Cairo-Tray, GMenu Session menu, Dock Settings command) | In use |
| Looks | Kenny Glow GTK, icon, cursor and Openbox themes; Cairo-Dock styles; wallpapers; fonts | In use; Look Builder planned |
| Personal settings | KennyDE Preferences (desktop settings only, no admin rights) | In use |
| System settings | KennyDE System Settings (KennyOS Settings in the full distro): users, login screen, date and time | Planned |
| Live theme and fonts | xsettingsd (started by KennyDE) | In use |
| Monitors | autorandr | Installed; Displays page planned |
| Power | KennyDE’s own standalone power manager (kennyde-power) | Planned; xfce4-power-manager until then |
| Notifications | dunst, themed to match | Planned; xfce4-notifyd until then |
| Password prompts | polkit-gnome (standalone, themed) | In use |
| Screen lock | light-locker | In use |
| Keyring | gnome-keyring | In use |
| File pickers and portals | xdg-desktop-portal-gtk | In use |
| Wallpaper | feh (or PCManFM’s desktop, by a switch) | In use; PCManFM switch planned |
| Tray tools | kenny-volume-tray, kenny-battery-tray, touchpad-tray, nm-applet | In use |
| Bluetooth | blueman | To decide |
| Printing | system-config-printer and CUPS | To decide |
| Drives and phones | udisks2 and gvfs (mounted from PCManFM) | To check |
| KennyDE’s tools | kennyde-session, kenny-menu, kenny-open, kenny-obmenu, kenny-fnkey, kenny-dock-settings | In use |
| Hardware extras | kennyde-rog (ASUS ROG), optional | In use |
| First run | A short welcome: pick a Look, set default apps, add an account | Planned |

### Default apps

| Role | Default | Note |
| --- | --- | --- |
| Terminal | ROXTerm | AUR-only on Arch: KennyOS ships it in its own repo; XTerm is the fallback elsewhere |
| Web browser | Firefox |  |
| Text editor | L3afpad | Check whether it is still in Arch’s repos |
| File manager | PCManFM with Xarchiver |  |
| Image viewer | Ristretto | An Xfce app (fine as an app; could be swapped) |
| Media player | mpv |  |
| PDF viewer | To decide | Master PDF Editor is in use now |
| Screenshots | Flameshot |  |
| Task manager | xfce4-taskmanager | An Xfce app (fine as an app; could be swapped) |
| Audio mixer | pavucontrol |  |

### Looks

A **Look** is a named bundle that changes the whole desktop at once: GTK theme, icon theme, cursor, Openbox theme, Cairo-Dock style, wallpaper and fonts, with a preview image. KDE Plasma’s Global Themes are the closest idea elsewhere; a KennyDE Look also styles the dock.

- **Files**: a `.look` file, plus a folder of the same name with `preview.png` and the dock style (`dock/style.conf` and images). Shipped Looks live in `/usr/share/kennyde/looks`, your own in `~/.local/share/kennyde/looks`.
- **Look Builder** (in KennyDE Preferences): save the current setup as a new Look (name it, preview taken automatically), edit one, and export or import a Look as a single file to share.
- **Spec**: write down the `.look` format (keys, which are optional, how the dock style merges) so others can make Looks.

## Principles

- **KennyDE is a desktop, not a distro.** It never assumes a package manager, init system or distro. Distro-specific things live in the distro (KennyOS) or in optional extras.
- **KennyOS is a distro that ships KennyDE as its desktop**, plus branding, installer, defaults, repo and update tools.
- **One source, many packagings**: every KennyDE repo installs with `make install` (PREFIX, LIBDIR, SYSCONFDIR, DESTDIR), and each distro wraps that in its own package format (PKGBUILD, ebuild, and so on).
- **Optional means optional**: features that need a specific tool (Arch-Update, asusctl for ROG, obmenu-generator) start only when that tool is installed, and the desktop works fine without them.

## Phase 0: finish what’s in flight (days)

Test and settle the work from the last few days, so the 0.2 release is built on things that are known to work.

- [ ] Menu page (Applications menu: hide, move, rename, sections, sub-menus)
- [ ] Desktop right-click menu styles (Quick, same as the Applications menu, obmenu-generator)
- [ ] Text size, desktop click switches
- [ ] Cairo-Tray: rows, size ratio, resize on Apply, top/bottom clicks, odd icon on the top row
- [ ] Dock Settings menu entry
- [ ] xsettingsd in daily use (after the DPI fix)
- [ ] Lock before switching users (cairo-dock-switch-lock)

## Phase 1: KennyDE 0.2, stable and portable (about a week)

### Remove the last Arch assumptions

- [ ] **About page versions**: read KennyDE’s own version from a file every KennyDE package installs (for example `/usr/share/kennyde/version`), and use the distro’s package tool only as an extra (pacman on Arch, qlist/equery on Gentoo).
- [ ] **Fn-key suspend** (`kenny-fnkey`): use `loginctl suspend`, which works with systemd’s logind and with elogind on OpenRC, instead of `systemctl suspend`.
- [ ] **Automatic menu refresh**: the systemd user units stay for systemd systems; add a fallback for systems without them (kenny-menu watching the app folders itself, or a refresh at login).
- [ ] **Installer**: split `install-kennyde.sh` into a portable part (build and `make install` each repo) and per-distro dependency lists; or retire it in favour of distro packages (KennyOS installs KennyDE from its own repo anyway).
- [ ] **Dependencies**: one list in the README, by function (“a compositor: picom”, “a notification daemon”), with the package names for Arch and Gentoo.

### Packaging

- [ ] Arch: PKGBUILDs (done).
- [ ] Gentoo: ebuilds for each KennyDE repo in an overlay (this was shelved earlier; it becomes needed if KennyOS is Gentoo-based, and is a good portability test either way).
- [ ] Version numbers and tags on every repo, with a short changelog.

### Release

- [ ] Fresh install test on the Arch VM, and on a Gentoo VM if that base is chosen.
- [ ] Tag **KennyDE 0.2.0** (kennyde, kennyde-preferences 1.x, cairo-tray 1.1.x, kennyde-artwork, kenny-glow-theme).

## Phase 2: KennyOS (the main focus after 0.2)

### Decide the base: Arch or Gentoo

|  | Arch-based | Gentoo-based |
| --- | --- | --- |
| Speed to a first ISO | Fast: archiso builds a live ISO from a package list | Slower: stages, a binary package host or long builds |
| Installs for users | Binary, quick | Binary if you host a binhost, otherwise compiling |
| Packaging KennyDE | PKGBUILDs already exist | Ebuilds to write (Phase 1) |
| Control and tuning | Good | Total (USE flags, init choice) |
| Init | systemd | OpenRC or systemd |
| Upkeep | Rolling updates to keep up with | More work per update, more control |

A common path: start Arch-based to reach a working KennyOS quickly, keep KennyDE portable, and revisit Gentoo later (for example a KennyOS Gentoo edition).

### Build out

1. **Identity**: name, `os-release`, logo and branding (boot menu, Plymouth, LightDM, About).
2. **Package repo**: a KennyOS repo for KennyDE and its extras (an Arch repo, or a Gentoo overlay plus binhost).
3. **Live ISO**: boots into KennyDE (archiso on Arch; catalyst or a custom build on Gentoo).
4. **Installer**: graphical installer that partitions, creates the first user, sets time zone and keyboard, and installs KennyDE.
5. **Defaults**: what a fresh KennyOS has: apps, Kenny Glow, LightDM and Slick Greeter, PipeWire, NetworkManager, printing.
6. **Updates**: how updates reach users and how breakage is handled (an update tray, release notes).
7. **Hardware extras**: ROG support (kennyde-rog) as an optional package; NVIDIA handling.
8. **Docs and website**.

## KennyDE work that continues alongside

None of these block the OS; schedule them as the OS needs them.

- **Drop the last Xfce parts** (for a desktop with no other desktop’s components): notifications to dunst; power management to KennyDE’s own kennyde-power; then xfconf and the Xfce libraries go away.
- **KennyDE Preferences / KennyDE Settings split**: Settings is the admin side (users, login screen, date and time). The KennyOS installer will create the first user; the Users page is for later accounts.
- **PCManFM desktop switch** (desktop icons and PCManFM’s right-click menu).
- **Kenny Glow icon theme** (in progress separately), packaged into kenny-glow-theme.
- **Displays page** using autorandr.
- **Cairo-Dock applets** of KennyDE’s own, and the Conky setup.

## Decisions needed

- [ ] Arch or Gentoo as KennyOS’s first base
- [ ] Retire `install-kennyde.sh`, or keep it as a portable installer for other distros
- [ ] Ebuilds now (Phase 1) or only if the base is Gentoo
- [ ] When to do the KennyDE Settings split (before or after the first KennyOS ISO)
