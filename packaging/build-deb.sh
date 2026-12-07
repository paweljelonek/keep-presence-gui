#!/bin/sh
# Builds an architecture-independent .deb package into dist/
set -eu
umask 022

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NAME="keep-presence-gui"
VERSION="$(cd "$ROOT/src" && python3 -c 'import info; print(info.VERSION)')"
MAINTAINER="Pawel Jelonek <dev@jazzcat.pl>"

case "$VERSION" in
    [0-9]*) ;;
    *) echo "error: VERSION in src/info.py must start with a digit, got '$VERSION'" >&2; exit 1 ;;
esac

CHANGELOG_VERSION="$(sed -n '1s/^[^(]*(\([^)]*\)).*/\1/p' "$ROOT/packaging/changelog")"
if [ "$CHANGELOG_VERSION" != "$VERSION" ]; then
    echo "error: packaging/changelog starts with '$CHANGELOG_VERSION', expected '$VERSION' - add an entry for this version" >&2
    exit 1
fi

PKG="$ROOT/build/${NAME}_${VERSION}_all"
APP="$PKG/usr/share/$NAME"

rm -rf "$PKG"
mkdir -p "$PKG/DEBIAN" "$APP/src" "$PKG/usr/bin" \
         "$PKG/usr/share/applications" "$PKG/usr/share/pixmaps" "$PKG/usr/share/doc/$NAME"

# Application code
install -m 755 "$ROOT/main.py" "$APP/main.py"
install -m 644 "$ROOT"/src/*.py "$APP/src/"

# Icons at the location tray.py expects (ROOT/icon.png, ROOT/icon-paused.png)
install -m 644 "$ROOT/icon.png" "$APP/icon.png"
install -m 644 "$ROOT/icon-paused.png" "$APP/icon-paused.png"

# Menu icon referenced by the .desktop file
install -m 644 "$ROOT/icon.png" "$PKG/usr/share/pixmaps/$NAME.png"

# Launcher, menu entry, copyright, changelog
cat > "$PKG/usr/bin/$NAME" <<LAUNCHER
#!/bin/sh
exec /usr/bin/python3 /usr/share/$NAME/main.py "\$@"
LAUNCHER
chmod 755 "$PKG/usr/bin/$NAME"
install -m 644 "$ROOT/packaging/$NAME.desktop" "$PKG/usr/share/applications/$NAME.desktop"
install -m 644 "$ROOT/LICENSE" "$APP/LICENSE"
install -m 644 "$ROOT/LICENSE" "$PKG/usr/share/doc/$NAME/copyright"
gzip -9n -c "$ROOT/packaging/changelog" > "$PKG/usr/share/doc/$NAME/changelog.gz"
chmod 644 "$PKG/usr/share/doc/$NAME/changelog.gz"

cat > "$PKG/DEBIAN/control" <<CONTROL
Package: $NAME
Version: $VERSION
Section: utils
Priority: optional
Architecture: all
Depends: python3 (>= 3.8), python3-gi, python3-pynput, gir1.2-gtk-3.0, gir1.2-notify-0.7, gir1.2-xapp-1.0 | gir1.2-ayatanaappindicator3-0.1 | gir1.2-appindicator3-0.1
Installed-Size: $(du -sk "$PKG/usr" | cut -f1)
Maintainer: $MAINTAINER
Homepage: https://github.com/paweljelonek/keep-presence-gui
Description: GTK3 tray app that keeps your computer awake
 System tray application that simulates mouse or keyboard activity
 after a configurable idle interval, so communicators like Teams or
 Slack keep showing you as available. GTK3 interface, optional
 desktop notifications and system autostart. Requires an X11 session.
CONTROL

mkdir -p "$ROOT/dist"
# xz instead of the zstd default on newer Ubuntu/Mint - readable by every dpkg version
dpkg-deb -Zxz --build --root-owner-group "$PKG" "$ROOT/dist/${NAME}_${VERSION}_all.deb"
(cd "$ROOT/dist" && sha256sum "${NAME}_${VERSION}_all.deb" > "${NAME}_${VERSION}_all.deb.sha256")
echo "Built: dist/${NAME}_${VERSION}_all.deb"
