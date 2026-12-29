#!/usr/bin/env bash
# Reproducible build driver for the extracted IBM OS/2 v2.x Windows 3.1 CD.
#
# Usage:
#   ./run_build.sh /path/to/ibm-os2-v2.x-windows-3.1-source-code-extracted [workdir]
#
# Requirements: python3, GNU timeout, and DOSBox-X (2025.02.01 tested).
# Set DOSBOX_X=/path/to/dosbox-x if it is not in PATH. If using the user-local
# extracted Debian package, also set DOSBOX_LIBDIR to its lib directory.
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC="${1:-}"
WORK="${2:-/tmp/opencode/repro-work}"
if [ -z "$SRC" ]; then
  echo "usage: $0 <extracted-CD-root> [workdir]" >&2
  exit 2
fi

if [ -z "${DOSBOX_X:-}" ]; then
  if command -v dosbox-x >/dev/null 2>&1; then
    DOSBOX_X="$(command -v dosbox-x)"
  elif [ -x /tmp/opencode/deb/root/usr/bin/dosbox-x ]; then
    DOSBOX_X=/tmp/opencode/deb/root/usr/bin/dosbox-x
    DOSBOX_LIBDIR="${DOSBOX_LIBDIR:-/tmp/opencode/deb/root/usr/lib/x86_64-linux-gnu:/tmp/opencode/deb/root/usr/lib}"
  else
    echo "dosbox-x not found; set DOSBOX_X=/path/to/dosbox-x" >&2
    exit 2
  fi
fi
if [ -n "${DOSBOX_LIBDIR:-}" ]; then
  export LD_LIBRARY_PATH="$DOSBOX_LIBDIR:${LD_LIBRARY_PATH:-}"
fi
export SDL_VIDEODRIVER=dummy
export SDL_AUDIODRIVER=dummy
export HOME="${HOME:-/tmp/opencode/dosbox/home}"

mkdir -p "$HOME"
LOGDIR="$WORK/logs"
mkdir -p "$LOGDIR"

echo "== preparing source work tree =="
python3 "$SCRIPT_DIR/prepare_source.py" "$SRC" "$WORK" || exit 1

run_dos() {
  local bat="$1" name="$2" arg="${3:-}" to="${DOS_TIMEOUT:-300}"
  local cdir="$WORK/c/$name"
  rm -rf "$cdir"; mkdir -p "$cdir/tmp"
  local log="$LOGDIR/$name.log"
  local cmd="call d:\\win31\\$bat"
  if [ -n "$arg" ]; then cmd="$cmd $arg"; fi
  timeout -k 5 "$to" "$DOSBOX_X" -fastlaunch -exit -noconfig -noautoexec \
    -set "cpu cycles=max" -set "dos shellhigh=true" \
    -set "dos minimum mcb free=1" -set "dos ver=7.0" \
    -set "dos log console=true" \
    -c "mount c $cdir" -c "mount d $WORK/d" -c "c:" \
    -c "$cmd" -c "exit" > "$log" 2>&1
  local rc=$?
  local errs
  errs=$(grep -a -E 'DOS CON:.*(fatal error|NMAKE : fatal|Stop\.|rror U|cannot|Can.t|Cannot find|not found|error A|error L|error C)' "$log" | tail -1 | sed 's/.*DOS CON: //' | tr -d '\r')
  echo "  [$name] rc=$rc${errs:+ | $errs}"
}

echo "== stage 1: core libraries and SDK support =="
run_dos bclib.bat      clib       ""
run_dos prep_libw.bat  prep_libw  ""
run_dos blibw.bat      libw       ""
run_dos blz.bat        lz         ""
run_dos bcomm.bat      commdlg    ""
run_dos bddeml.bat     ddeml      ""
run_dos bole.bat       ole        ""
run_dos bver.bat       ver        ""
run_dos btool.bat      toolhelp   ""

echo "== stage 2: core =="
run_dos bsys.bat       system     ""
run_dos blang.bat      language   ""
run_dos bdosx.bat      dosx       ""
run_dos bshell.bat     shell      ""
run_dos bfonts.bat     fonts      ""
run_dos bwoa.bat       winoldap   ""
run_dos bgrab.bat      grabbers   ""
run_dos bkrn.bat       kernel     ""
run_dos bkrn286.bat    kernel286  ""
run_dos prep_gdi.bat   gdi_pre    ""
run_dos bgdi.bat       gdi        ""
run_dos buser.bat      user       ""

echo "== stage 3: SDK tools present on the disc =="
run_dos bmsd.bat       msd        ""
run_dos bshlk.bat      sherlock   ""

echo "== stage 4: applications =="
run_dos bcommon.bat    apps_common ""
run_dos prep_pack.bat  prep_pack   ""
run_dos prep_pbrush.bat prep_pbrush ""
run_dos prep_write.bat prep_write  ""
run_dos prep_wsu.bat   prep_wsu    ""
for app in calc calendar cardfile clipbrd clock notepad packager pbrush recorder sysedit charmap terminal write games tutor; do
  run_dos bapp.bat "app_$app" "$app"
done
run_dos bsetup.bat     setup_retail ""
run_dos bswcdebug.bat  setup_debug  ""
run_dos bswv.bat       setup_extra  ""

echo "== stage 5: drivers =="
run_dos bdisp.bat      display     ""
run_dos bdrv.bat       kbd_mouse   ""
run_dos bnet.bat       network     ""
run_dos bdrextra.bat   drv_extra   ""
for pr in generic pstt ppdfiles raster tty finstall hppcl5a; do
  run_dos bprint.bat "printer_$pr" "$pr"
done

echo "== stage 6: Sonic multimedia =="
run_dos bsonic.bat     sonic       "" 450
run_dos bmpl.bat       mplayer     ""

echo "== stage 7: DOS drivers =="
run_dos bdos.bat       dosdrivers  ""

echo "== stage 8: Win386 retail + sub-projects =="
for t in biosxlat dosmgr dosnet ebios vkd vddvga pageswap parity reboot wshell vcd combuff vdmad vfd blockdev vmcpd vmd vmpoll vnetbios vpicd vsd vtd v86mmgr cdpscsi int13 wdctrl pagefile qemmfix; do
  run_dos bvxdt.bat "vxdr_$t" "$t" 150
done
for t in baninst decnb decnet hpebios lanman10 mscvmd v7vdd vdd8514 vddcga vddctvga vddega vddherc vddtiga vddvga30 vddxga vpowerd; do
  run_dos bvxdt.bat "vxdopt_$t" "$t" 150
done
run_dos bvmm2.bat      vmm_retail  ""
run_dos bw386extra.bat win386_extra ""
run_dos bvmd.bat       winoa386    ""
run_dos bvfonts.bat    woa_fonts   ""
run_dos bgrab3.bat     grb3        ""
run_dos bregstub.bat   regedit_stub ""

echo "== stage 9: Win386 debug =="
for t in biosxlat dosmgr dosnet ebios vkd vddvga pageswap parity reboot wshell vcd combuff vdmad vfd blockdev vmcpd vmd vmpoll vnetbios vpicd vsd vtd v86mmgr cdpscsi int13 wdctrl pagefile qemmfix; do
  run_dos bvxdd.bat "vxdd_$t" "$t" 150
done
run_dos bvmmd.bat      vmm_debug   ""

echo "== stage 10: WinHelp runtime =="
run_dos bhelp.bat      help_first  ""
run_dos prep_winhelp_objs.bat help_objs ""
run_dos bhelp.bat      help_second ""
run_dos prep_winhelp_res.bat help_res ""
run_dos bhelp.bat      help_final  ""
run_dos bhelpall.bat   helpall     ""
run_dos bmkinf.bat     mkinf       ""

echo "== key output check =="
D="$WORK/d"
missing=0
check_ci() {
  local f="$1"
  local dir base
  dir="$(dirname "$f")"; base="$(basename "$f")"
  [ -d "$dir" ] && find "$dir" -maxdepth 1 -iname "$base" -print -quit | grep -q . 
}
for f in \
  "$D/win31/core/kernel/retail3/krnl386.exe" \
  "$D/win31/core/gdi/retail/GDI.EXE" \
  "$D/win31/core/user/retail/USER.EXE" \
  "$D/win31/core/dosx/retail/DOSX.EXE" \
  "$D/win31/win386r/win386.exe" \
  "$D/win31/win386d/win386.exe" \
  "$D/win31/apps/setup/retail/setup.exe" \
  "$D/win31/apps/setup/debug/setup.exe" \
  "$D/win31/apps/write/WRITE.EXE" \
  "$D/sonic/mmsystem/MMSYSTEM.DLL" \
  "$D/sonic/bin/mplayer.exe" \
  "$D/winhelp/help3.1/nbin/WINHELP.EXE" \
  "$D/dos/dev/himem/HIMEM.SYS" \
  "$D/dos/dev/ramdrive/RAMDRIVE.SYS" \
  "$D/dos/dev/emm386/EMM386.EXE"
do
  if ! check_ci "$f"; then echo "  MISSING $f"; missing=1; fi
done
if [ $missing -eq 0 ]; then echo "  all key outputs present"; fi
echo "logs: $LOGDIR"
