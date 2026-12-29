#!/usr/bin/env bash
# Assemble flat install media from a built work tree and run Windows Setup in
# DOSBox-X batch mode (setup /H:TEST.SHH). Expects run_build.sh to have
# completed (or pass the work dir produced by it).
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WORK="${1:-${TMPDIR:-/tmp}/win31-repro-work}"
MEDIA="${2:-$WORK/install-media}"
TARGET="${3:-$WORK/install-test-c}"
if [ -z "${DOSBOX_X:-}" ]; then
  if command -v dosbox-x >/dev/null 2>&1; then DOSBOX_X="$(command -v dosbox-x)"
  elif [ -x "$HOME/.local/dosbox-x/root/usr/bin/dosbox-x" ]; then
    DOSBOX_X="$HOME/.local/dosbox-x/root/usr/bin/dosbox-x"
    DOSBOX_LIBDIR="${DOSBOX_LIBDIR:-$HOME/.local/dosbox-x/root/usr/lib/x86_64-linux-gnu:$HOME/.local/dosbox-x/root/usr/lib}"
  else echo "dosbox-x not found" >&2; exit 2; fi
fi
if [ -n "${DOSBOX_LIBDIR:-}" ]; then export LD_LIBRARY_PATH="$DOSBOX_LIBDIR:${LD_LIBRARY_PATH:-}"; fi
export SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy HOME="${HOME:-${TMPDIR:-/tmp}}"

python3 "$SCRIPT_DIR/assemble_install.py" "$WORK/d" "$MEDIA" --placeholders
cat > "$MEDIA/TEST.SHH" <<'SHH'
[sysinfo]
showsysinfo=no

[configuration]
machine = ibm_compatible
display = vga
mouse = ps2mouse
network = nonet
keyboard = t4s0enha
language = enu
kblayout = nodll

[windir]
c:\windows

[userinfo]
"Test User"
"Test"

[endinstall]
configfiles = save
endopt = exit
SHH
rm -rf "$TARGET"; mkdir -p "$TARGET"
timeout -k 5 200 "$DOSBOX_X" -fastlaunch -exit -noconfig -noautoexec \
  -set "cpu cycles=max" -set "dos shellhigh=true" -set "dos ver=5.0" \
  -set "dos log console=true" \
  -c "mount c $TARGET" -c "mount d $MEDIA" -c "c:" \
  -c "d:\\setup.exe /H:TEST.SHH" -c "exit" > "$WORK/install-test.log" 2>&1
rc=$?
echo "setup rc=$rc"
if [ -e "$TARGET/WINDOWS/WIN.COM" ]; then
  echo "install OK: $TARGET/WINDOWS/WIN.COM present"
  find "$TARGET/WINDOWS" -type f | wc -l
  exit 0
else
  echo "install failed or incomplete; see $WORK/install-test.log"
  exit 1
fi
