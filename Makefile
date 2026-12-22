PREFIX  ?= /usr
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
	install -Dm755 kennyde-session    $(DESTDIR)$(PREFIX)/bin/kennyde-session
	install -Dm755 kennyde-autostart  $(DESTDIR)$(LIBDIR)/kennyde-autostart
	install -Dm755 kennyde-xdg-autostart $(DESTDIR)$(LIBDIR)/kennyde-xdg-autostart
	install -Dm755 kennyde-compositor $(DESTDIR)$(LIBDIR)/kennyde-compositor
	install -Dm755 kennyde-wallpaper  $(DESTDIR)$(LIBDIR)/kennyde-wallpaper
	install -d $(DESTDIR)$(SYSCONFDIR)/xdg/autostart $(DESTDIR)$(DATADIR)/autostart-user
	install -m644 autostart/*.desktop $(DESTDIR)$(SYSCONFDIR)/xdg/autostart/
	install -m644 autostart-user/*.desktop $(DESTDIR)$(DATADIR)/autostart-user/
	install -Dm644 kennyde.desktop    $(DESTDIR)$(PREFIX)/share/xsessions/kennyde.desktop
	install -Dm644 data/kennyde-mimeapps.list $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde-mimeapps.list
	install -Dm644 data/kennyde-portals.conf $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/kennyde-portals.conf
	install -d $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde $(DESTDIR)$(DATADIR)/cairo-dock $(DESTDIR)$(PREFIX)/share/backgrounds/kennyde
	cp -r defaults/xdg/. $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde/
	cp -r defaults/cairo-dock/. $(DESTDIR)$(DATADIR)/cairo-dock/
	install -m644 data/backgrounds/*.jpg $(DESTDIR)$(PREFIX)/share/backgrounds/kennyde/
	install -Dm644 data/kennyde.Xresources $(DESTDIR)$(DATADIR)/Xresources
	sed -i 's|@LIBDIR@|$(LIBDIR)|; s|@DATADIR@|$(DATADIR)|' \
		$(DESTDIR)$(PREFIX)/bin/kennyde-session $(DESTDIR)$(LIBDIR)/kennyde-autostart \
		$(DESTDIR)$(LIBDIR)/kennyde-wallpaper
	sed -i 's|@LIBDIR@|$(LIBDIR)|g; s|@POLKIT_AGENT@|$(POLKIT_AGENT)|g; s|@TRAY_WATCHER@|$(TRAY_WATCHER)|g' \
		$(DESTDIR)$(SYSCONFDIR)/xdg/autostart/kennyde-*.desktop
	rm -f $(DESTDIR)$(DATADIR)/session.conf

uninstall:
	rm -f $(DESTDIR)$(SYSCONFDIR)/xdg/autostart/kennyde-*.desktop $(DESTDIR)$(LIBDIR)/kennyde-xdg-autostart
	rm -f $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde-mimeapps.list
	rm -f $(DESTDIR)$(PREFIX)/share/xdg-desktop-portal/kennyde-portals.conf
	rm -rf $(DESTDIR)$(SYSCONFDIR)/xdg/kennyde $(DESTDIR)$(DATADIR)/cairo-dock $(DESTDIR)$(PREFIX)/share/backgrounds/kennyde
	rm -f $(DESTDIR)$(LIBDIR)/kennyde-wallpaper
	rm -rf $(DESTDIR)$(DATADIR)/autostart-user
	rm -f $(DESTDIR)$(PREFIX)/bin/kennyde-session $(DESTDIR)$(LIBDIR)/kennyde-autostart \
	      $(DESTDIR)$(LIBDIR)/kennyde-compositor $(DESTDIR)$(DATADIR)/session.conf \
	      $(DESTDIR)$(PREFIX)/share/xsessions/kennyde.desktop

.PHONY: all install uninstall

# --- KennyDE logo: app icon in every size + Slick Greeter session badge ---
ICON_SIZES = 16 22 24 32 48 64 128 256 512

install: install-art

install-art:
	for s in $(ICON_SIZES); do \
		install -Dm644 data/icons/hicolor/$${s}x$${s}/apps/kennyde.png \
			"$(DESTDIR)$(PREFIX)/share/icons/hicolor/$${s}x$${s}/apps/kennyde.png"; \
	done
	install -Dm644 data/slick-greeter/badges/kennyde.svg \
		"$(DESTDIR)$(PREFIX)/share/slick-greeter/badges/kennyde.svg"

.PHONY: install-art
