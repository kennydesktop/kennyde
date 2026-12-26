# cairo-dock-kenny

Arch's `cairo-dock` 3.7.0 built with KennyDE's patches. It replaces `cairo-dock` (it provides it, so
`cairo-dock-plug-ins`, Jeff's plug-ins fork and `cairo-tray` keep working).

| Patch | What it does |
| --- | --- |
| `0001-taller-applets.patch` | An applet's own **Icon's size** may be taller than the dock's icons, so the Applications menu and the clock can be bigger while the launchers stay as they are. Upstream limits the height to the dock's icon size, which squishes a wider applet. |
| `0002-tall-icon-reflections.patch` | Such a taller icon keeps the same reflection height as the other icons, so its reflection isn't cut off at the bottom of the dock. |

Build and install (pacman asks to replace `cairo-dock`; answer **y**):

    cd packaging/cairo-dock-kenny && makepkg -si

When Cairo-Dock has a new release, bump `pkgver` and the first checksum, and check the patch still applies.
