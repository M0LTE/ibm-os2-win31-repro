#!/usr/bin/env bash
# User-local DOSBox-X install without root (Debian/Ubuntu, apt repositories).
# Tested with Debian trixie packages:
#   dosbox-x 2025.02.01+dfsg-3, dosbox-x-data, libsdl2-net-2.0-0,
#   libopusfile0, libphysfs1
set -euo pipefail
DEST="${1:-$HOME/.local/dosbox-x}"
mkdir -p "$DEST/root" "$DEST/deb"
cd "$DEST/deb"
apt-get download dosbox-x dosbox-x-data libsdl2-net-2.0-0 libopusfile0 libphysfs1
for f in *.deb; do dpkg-deb -x "$f" "$DEST/root"; done
cat <<MSG
Installed DOSBox-X under $DEST/root.
Run with:
  export DOSBOX_X=$DEST/root/usr/bin/dosbox-x
  export DOSBOX_LIBDIR=$DEST/root/usr/lib/x86_64-linux-gnu:$DEST/root/usr/lib
MSG
