#!/usr/bin/env bash
# Build a .deb. Uses dpkg-buildpackage when it is installed, otherwise assembles
# the archive with ar and tar so the package can be built on Arch/CachyOS too.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NAME=mmx200-battery-tray
VERSION=1.4.0-1
OUT="$ROOT/dist"
mkdir -p "$OUT"

if command -v dpkg-buildpackage >/dev/null; then
  (cd "$ROOT" && dpkg-buildpackage -us -uc -b)
  mv "$ROOT/../${NAME}_${VERSION}_all.deb" "$OUT/"
  echo "$OUT/${NAME}_${VERSION}_all.deb"
  exit 0
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
make -C "$ROOT" install PREFIX=/usr DESTDIR="$STAGE/data"
mkdir -p "$STAGE/control"
cat > "$STAGE/control/control" <<EOF
Package: $NAME
Version: $VERSION
Architecture: all
Maintainer: MoridaDE <MoridaDE@users.noreply.github.com>
Depends: python3, python3-pyqt6, python3-dbus
Recommends: bluez
Section: utils
Priority: optional
Homepage: https://github.com/MoridaDE/mmx200-battery-tray
Description: Battery tray for the Beyerdynamic MMX 200 wireless
 StatusNotifier tray for the MMX 200 over the LL USB dongle, the USB-C cable,
 and Bluetooth. Live battery percentage is available over Bluetooth GATT.
EOF
install -m 0755 "$ROOT/debian/postinst" "$STAGE/control/postinst"
(cd "$STAGE/data" && find . -type f -printf '%P\n' | sort | xargs md5sum) > "$STAGE/control/md5sums"
tar -C "$STAGE/data" -czf "$STAGE/data.tar.gz" .
tar -C "$STAGE/control" -czf "$STAGE/control.tar.gz" .
printf '2.0\n' > "$STAGE/debian-binary"
DEB="$OUT/${NAME}_${VERSION}_all.deb"
rm -f "$DEB"
(cd "$STAGE" && ar rcs "$DEB" debian-binary control.tar.gz data.tar.gz)
echo "$DEB"
