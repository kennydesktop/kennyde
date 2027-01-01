PREFIX  ?= /usr
BINDIR  ?= $(PREFIX)/bin
LIBDIR  ?= $(PREFIX)/lib/kennyde
DATADIR ?= $(PREFIX)/share/kennyde
SYSCONFDIR ?= /etc
DESTDIR ?=

# distro-specific paths, written into the core autostart entries at install time
# (override on the command line, e.g. Gentoo: POLKIT_AGENT=/usr/libexec/polkit-gnome-authentication-agent-1)
POLKIT_AGENT ?= $(firstword $(wildcard \
	/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 \
	/usr/libexec/polkit-gnome-authentication-agent-1 \
	/usr/lib/polkit-1-gnome/polkit-gnome-authentication-agent-1) \
	/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1)
TRAY_WATCHER ?= $(firstword $(wildcard \
	/usr/lib/cairo-dock/cairo-tray-watcher \
	/usr/libexec/cairo-dock/cairo-tray-watcher) \
	/usr/lib/cairo-dock/cairo-tray-watcher)

all:

install:
	install -Dm644 VERSION $(DESTDIR)$(PREFIX)/share/kennyde/versions/kennyde
	install -Dm755 kennyde-session    $(DESTDIR)$(PREFIX)/bin/kennyde-session
	install -Dm755 kennyde-autostart  $(DESTDIR)$(LIBDIR)/kennyde-autostart
	install -Dm755 kennyde-xdg-autostart $(DESTDIR)$(LIBDIR)/kennyde-xdg-autostart
	install -Dm755 kennyde-compositor $(DESTDIR)$(LIBDIR)/kennyde-compositor
	install -Dm755 kennyde-wallpaper  $(DESTDIR)$(LIBDIR)/kennyde-wallpaper
	install -Dm755 kennyde-settings   $(DESTDIR)$(LIBDIR)/kennyde-settings
	install -Dm755 bin/kenny-menu         $(DESTDIR)$(BINDIR)/kenny-menu
	install -Dm755 bin/kenny-volume-tray  $(DESTDIR)$(BINDIR)/kenny-volume-tray
	install -Dm755 bin/kenny-battery-tray $(DESTDIR)$(BINDIR)/kenny-battery-tray
	install -Dm755 bin/kenny-fnkey         $(DESTDIR)$(BINDIR)/kenny-fnkey
	install -Dm755 bin/kennyde-keybinds    $(DESTDIR)$(BINDIR)/kennyde-keybinds
	install -Dm755 bin/kenny-dock-settings $(DESTDIR)$(BINDIR)/kenny-dock-settings
	install -Dm755 bin/kenny-open         $(DESTDIR)$(BINDIR)/kenny-open
	install -Dm755 bin/kenny-obmenu       $(DESTDIR)$(BINDIR)/kenny-obmenu
	install -Dm755 bin/kenny-iconalias    $(DESTDIR)$(BINDIR)/kenny-iconalias
	install -Dm755 bin/kenny-winsize      $(DESTDIR)$(BINDIR)/kenny-winsize
	install -Dm644 data/icon-aliases.csv  $(DESTDIR)$(DATADIR)/icon-aliases.csv
	install -Dm644 data/kennyde-dock-settings.desktop $(DESTDIR)$(PREFIX)/share/applications/kennyde-dock-settings.desktop
	install -Dm644 openbox/kennyde-keybinds.xml $(DESTDIR)$(DATADIR)/openbox/kennyde-keybinds.xml
	install -Dm644 systemd/user/kenny-menu-sync.path    $(DESTDIR)$(PREFIX)/lib/systemd/user/kenny-menu-sync.path
	install -Dm644 systemd/user/kenny-menu-sync.service $(DESTDIR)$(PREFIX)/lib/systemd/user/kenny-menu-sync.service
	install -d $(DESTDIR)$(SYSCONFDIR)/xdg/autostart $(DESTDIR)$(DATADIR)/autostart-user
	install -m644 autostart/*.desktop $(DESTDIR)$(SYSCONFDIR)/xdg/autostart/
	install -m644 autostart-user/*.desktop $(DESTDIR)$(DATADIR)/autostart-user/
	install -Dm644 kennyde.desktop    $(DESTDIR)$(PREFIX)/share/xsessions/kennyde.desktop
	install -Dm644 data/kennyde-mimeapps.list $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde-mimeapps.list
	install -Dm644 data/kennyde-portals.conf $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/kennyde-portals.conf
	install -Dm644 data/polkit/49-kennyde-power.rules $(DESTDIR)$(PREFIX)/share/polkit-1/rules.d/49-kennyde-power.rules
	install -d $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde $(DESTDIR)$(DATADIR)/cairo-dock
	cp -r defaults/xdg/. $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde/
	cp -r defaults/cairo-dock/. $(DESTDIR)$(DATADIR)/cairo-dock/
	install -d $(DESTDIR)$(DATADIR)/looks
	cp -r data/looks/. $(DESTDIR)$(DATADIR)/looks/
	install -Dm644 data/kennyde.Xresources $(DESTDIR)$(DATADIR)/Xresources
	sed -i 's|@LIBDIR@|$(LIBDIR)|; s|@DATADIR@|$(DATADIR)|' \
		$(DESTDIR)$(PREFIX)/bin/kennyde-session $(DESTDIR)$(LIBDIR)/kennyde-autostart \
		$(DESTDIR)$(LIBDIR)/kennyde-wallpaper
	sed -i 's|@LIBDIR@|$(LIBDIR)|g; s|@POLKIT_AGENT@|$(POLKIT_AGENT)|g; s|@TRAY_WATCHER@|$(TRAY_WATCHER)|g; s|@BINDIR@|$(BINDIR)|g' \
		$(DESTDIR)$(SYSCONFDIR)/xdg/autostart/kennyde-*.desktop \
		$(DESTDIR)$(PREFIX)/lib/systemd/user/kenny-menu-sync.service
	rm -f $(DESTDIR)$(DATADIR)/session.conf

uninstall:
	rm -f $(DESTDIR)$(PREFIX)/share/kennyde/versions/kennyde
	rm -f $(DESTDIR)$(SYSCONFDIR)/xdg/autostart/kennyde-*.desktop $(DESTDIR)$(LIBDIR)/kennyde-xdg-autostart
	rm -f $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde-mimeapps.list
	rm -f $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/kennyde-portals.conf
	rm -f $(DESTDIR)$(PREFIX)/share/polkit-1/rules.d/49-kennyde-power.rules
	rm -rf $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde $(DESTDIR)$(DATADIR)/cairo-dock
	rm -f $(DESTDIR)$(LIBDIR)/kennyde-wallpaper
	rm -f $(DESTDIR)$(BINDIR)/kenny-menu $(DESTDIR)$(BINDIR)/kenny-volume-tray $(DESTDIR)$(BINDIR)/kenny-battery-tray \
	      $(DESTDIR)$(BINDIR)/kenny-fnkey $(DESTDIR)$(BINDIR)/kennyde-keybinds \
	      $(DESTDIR)$(BINDIR)/kenny-dock-settings $(DESTDIR)$(PREFIX)/share/applications/kennyde-dock-settings.desktop \
	      $(DESTDIR)$(BINDIR)/kenny-open $(DESTDIR)$(BINDIR)/kenny-obmenu $(DESTDIR)$(BINDIR)/kenny-iconalias $(DESTDIR)$(BINDIR)/kenny-winsize \
	      $(DESTDIR)$(DATADIR)/icon-aliases.csv
	rm -rf $(DESTDIR)$(DATADIR)/openbox
	rm -f $(DESTDIR)$(PREFIX)/lib/systemd/user/kenny-menu-sync.path $(DESTDIR)$(PREFIX)/lib/systemd/user/kenny-menu-sync.service
	rm -rf $(DESTDIR)$(DATADIR)/autostart-user
	rm -f $(DESTDIR)$(PREFIX)/bin/kennyde-session $(DESTDIR)$(LIBDIR)/kennyde-autostart \
	      $(DESTDIR)$(LIBDIR)/kennyde-compositor $(DESTDIR)$(DATADIR)/session.conf \
	      $(DESTDIR)$(PREFIX)/share/xsessions/kennyde.desktop

.PHONY: all install uninstall
