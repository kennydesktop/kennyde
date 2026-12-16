PREFIX  ?= /usr
LIBDIR  ?= $(PREFIX)/lib/kennyde
DATADIR ?= $(PREFIX)/share/kennyde
SYSCONFDIR ?= /etc
DESTDIR ?=

all:

install:
	install -Dm755 kennyde-session    $(DESTDIR)$(PREFIX)/bin/kennyde-session
	install -Dm755 kennyde-autostart  $(DESTDIR)$(LIBDIR)/kennyde-autostart
	install -Dm755 kennyde-xdg-autostart $(DESTDIR)$(LIBDIR)/kennyde-xdg-autostart
	install -d $(DESTDIR)$(SYSCONFDIR)/xdg/autostart $(DESTDIR)$(DATADIR)/autostart-user
	install -m644 autostart/*.desktop $(DESTDIR)$(SYSCONFDIR)/xdg/autostart/
	install -m644 autostart-user/*.desktop $(DESTDIR)$(DATADIR)/autostart-user/
	install -Dm644 session.conf       $(DESTDIR)$(DATADIR)/session.conf
	install -Dm644 kennyde.desktop    $(DESTDIR)$(PREFIX)/share/xsessions/kennyde.desktop
	sed -i 's|@LIBDIR@|$(LIBDIR)|; s|@DATADIR@|$(DATADIR)|' \
		$(DESTDIR)$(PREFIX)/bin/kennyde-session $(DESTDIR)$(LIBDIR)/kennyde-autostart

uninstall:
	rm -f $(DESTDIR)$(SYSCONFDIR)/xdg/autostart/kennyde-*.desktop $(DESTDIR)$(LIBDIR)/kennyde-xdg-autostart
	rm -rf $(DESTDIR)$(DATADIR)/autostart-user
	rm -f $(DESTDIR)$(PREFIX)/bin/kennyde-session $(DESTDIR)$(LIBDIR)/kennyde-autostart \
	      $(DESTDIR)$(DATADIR)/session.conf $(DESTDIR)$(PREFIX)/share/xsessions/kennyde.desktop

.PHONY: all install uninstall
