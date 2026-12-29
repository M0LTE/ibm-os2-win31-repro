#!/usr/bin/env bash
# One-command reproduction:
#   archive.org download folder (+ this repo) -> built tree -> install media
#   -> DOSBox-X SETUP.EXE install smoke test.
#
# Usage:
#   ./reproduce.sh /path/to/ibm-os2-v2.x-windows-3.1-source-code [workdir]
#
# The archive.org folder is the one containing Win31.bin / Win31.cue (or an
# already-extracted copy containing win31/win31, win31/dos, ...).
# Requirements: python3, 7z/7za/7zz, GNU timeout, DOSBox-X (2025.02.01 tested;
# see install_dosbox_x.sh).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ARCHIVE="${1:-}"
WORK="${2:-${TMPDIR:-/tmp}/win31-reproduce}"
if [ -z "$ARCHIVE" ]; then
  echo "usage: $0 <archive.org-download-folder> [workdir]" >&2
  exit 2
fi
mkdir -p "$WORK"

if [ -d "$ARCHIVE/win31/win31" ] && [ -d "$ARCHIVE/win31/dos" ]; then
  SRC="$ARCHIVE"
  echo "using already-extracted source tree: $SRC"
else
  echo "== extracting raw CD image from $ARCHIVE =="
  python3 "$SCRIPT_DIR/extract_cd.py" "$ARCHIVE" "$WORK/extracted"
  SRC="$WORK/extracted"
fi

echo "== building from source (this takes ~20-30 minutes) =="
"$SCRIPT_DIR/run_build.sh" "$SRC" "$WORK"

echo "== assembling install media and running SETUP smoke test =="
"$SCRIPT_DIR/install_test.sh" "$WORK" "$WORK/install-media" "$WORK/install-test-c"

tar -czf "$WORK/install-media.tar.gz" -C "$WORK" install-media
echo "== done =="
echo "install media: $WORK/install-media"
echo "media tarball: $WORK/install-media.tar.gz"
echo "installed test tree: $WORK/install-test-c/WINDOWS"
