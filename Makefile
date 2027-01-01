PREFIX ?= /usr
DESTDIR ?=
APP := mmx200-battery-tray
LIBDIR := $(DESTDIR)$(PREFIX)/lib/$(APP)
BINDIR := $(DESTDIR)$(PREFIX)/bin
UNITDIR := $(DESTDIR)$(PREFIX)/lib/systemd/user
APPDIR := $(DESTDIR)$(PREFIX)/share/applications
AUTODIR := $(DESTDIR)/etc/xdg/autostart
UDEVDIR := $(DESTDIR)$(PREFIX)/lib/udev/rules.d
DOCDIR := $(DESTDIR)$(PREFIX)/share/doc/$(APP)
LICENSEDIR := $(DESTDIR)$(PREFIX)/share/licenses/$(APP)

.PHONY: install
install:
	install -d "$(LIBDIR)" "$(BINDIR)" "$(UNITDIR)" "$(APPDIR)" "$(AUTODIR)" "$(UDEVDIR)" "$(DOCDIR)" "$(LICENSEDIR)"
	install -m 0644 src/backend.py src/combined_tray.py "$(LIBDIR)/"
	install -m 0755 src/tray.py src/status.py "$(LIBDIR)/"
	printf '%s\n' '#!/bin/sh' 'exec /usr/bin/python3 $(PREFIX)/lib/$(APP)/tray.py "$$@"' > "$(BINDIR)/$(APP)"
	printf '%s\n' '#!/bin/sh' 'exec /usr/bin/python3 $(PREFIX)/lib/$(APP)/status.py "$$@"' > "$(BINDIR)/mmx200-battery-status"
	chmod 0755 "$(BINDIR)/$(APP)" "$(BINDIR)/mmx200-battery-status"
	install -m 0644 packaging/$(APP).system.service "$(UNITDIR)/$(APP).service"
	install -m 0644 packaging/$(APP).desktop "$(APPDIR)/$(APP).desktop"
	install -m 0644 packaging/$(APP).desktop "$(AUTODIR)/$(APP).desktop"
	install -m 0644 packaging/71-mmx200-hidraw.rules "$(UDEVDIR)/71-mmx200-hidraw.rules"
	install -m 0644 README.md CHANGELOG.md "$(DOCDIR)/"
	install -m 0644 LICENSE "$(LICENSEDIR)/LICENSE"
