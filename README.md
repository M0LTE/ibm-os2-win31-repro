# IBM OS/2 v2.x Windows 3.1 source — reproducible rebuild from archive.org

This repository contains **only tooling** (no Microsoft/IBM source code,
binaries, screenshots, or disk images). Given the public archive.org item

`ibm-os2-v2.x-windows-3.1-source-code`

it will:

1. extract the ISO 9660 filesystem from the raw `Win31.bin` CD dump
2. patch a writable working copy, build every source-present component with
   the original 1992 Microsoft C 6 / MASM / LINK / RC / LIB toolchain inside
   DOSBox-X
3. assemble a flat Windows 3.1 install-source directory
4. run the rebuilt `SETUP.EXE /H:TEST.SHH` in DOSBox-X and verify that
   `C:\WINDOWS\WIN.COM` is installed

The result is an installable media directory (`<work>/install-media`) that
can be mounted in DOSBox-X and installed/booted.

## Requirements

- Linux host with `python3`, `7z`/`7za`/`7zz` (p7zip-full/7zip), GNU `timeout`
- DOSBox-X 2025.02.01 (other recent versions likely work). On Debian/Ubuntu:
  `./install_dosbox_x.sh` extracts a user-local install to
  `~/.local/dosbox-x` without root; or set `DOSBOX_X=/path/to/dosbox-x` (and
  `DOSBOX_LIBDIR` if needed).

## Run

```sh
# Get the archive.org item (the folder containing Win31.bin, Win31.cue, ...)
# (if using install_dosbox_x.sh:)
# export DOSBOX_X=$HOME/.local/dosbox-x/root/usr/bin/dosbox-x
# export DOSBOX_LIBDIR=$HOME/.local/dosbox-x/root/usr/lib/x86_64-linux-gnu:$HOME/.local/dosbox-x/root/usr/lib
./reproduce.sh /path/to/ibm-os2-v2.x-windows-3.1-source-code /tmp/win31-reproduce
```

`reproduce.sh` ends with:

```
<work>/install-media/          flat install-source directory
<work>/install-media.tar.gz    tarball of the above
<work>/install-test-c/WINDOWS  test installation produced by SETUP.EXE
```

The build is split into stages so failures are localized; logs for every
DOSBox-X run are in `<work>/logs/`.

Individual stages:

```sh
python3 extract_cd.py <archive-dir> <work>/extracted
./run_build.sh <work>/extracted <work>      # prepares + builds everything
./install_test.sh <work>                    # assembles media + runs SETUP test
```

## What `run_build.sh` builds

- **Core**: `KRNL386.EXE`, `KRNL286.EXE`, `GDI.EXE`, `USER.EXE`, `DOSX.EXE`,
  `SHELL.DLL`, `PROGMAN`, `WINFILE`, `CONTROL`, `MAIN.CPL`, `PRINTMAN`,
  `TASKMAN`, screensavers, `SYSTEM.DRV`, `HPSYSTEM.DRV`, `TOOLHELP.DLL`,
  language DLLs, LZ compression, WinOldAp + grabbers, fonts, import/runtime
  libraries
- **386 enhanced mode**: `WIN386.EXE` + 29 core VxDs, plus optional display/
  network/power VxDs; debug `win386d` build; `PIFEDIT.EXE`, `CPWIN386.CPL`,
  `WINMEM32.DLL`, `WINOA386.MOD`, WOA/850 fonts, 3GR grabbers
- **Apps**: calc, calendar, cardfile, clipbrd, clock, notepad, packager,
  pbrush, recorder, setup (retail + debug), sysedit, charmap, terminal, write,
  games (sol, winmine), tutor, winver, spart
- **Drivers**: display (1/4/8-plane), keyboard + full keyboard tables, mouse,
  network, COMM/POWER/BAMBI, top-level printer drivers
- **Multimedia**: Sonic stack/MCI drivers/CPLs, MPlayer, SoundRec
- **DOS drivers**: HIMEM.SYS, RAMDRIVE.SYS, EMM386.EXE
- **Help**: WinHelp runtime + 34 HLP files
- **Setup metadata**: `SETUP.INF`, `CONTROL.INF` via `MKINF.EXE`
- **Install test stub**: a minimal Win16 `REGEDIT.EXE` (our own code,
  `regstub/`) because the real source is absent from the CD

## DOSBox-X memory settings

The original Microsoft C 6 compiler occasionally hits C1059/C1060 near/far
heap errors under a resident NMAKE. The harness uses:

```
cpu cycles=max
dos shellhigh=true
dos minimum mcb free=1
dos ver=7.0
```

plus fresh DOSBox-X instances per component and direct `cl` precompiles for a
few large files. See `prepare_source.py` for the small makefile patches
(`-convdll`, stripping `command /c`) and prerequisite header copies.

## Known limits (missing from the source CD itself)

- WinHelp compiler source (`hc`, `forage`, `shed`) is absent.
- Most of `sdk/` is absent; only commdlg, ddeml, msd200, ole, sherlock, ver
  are present.
- `REGEDIT.EXE` and `WIN87EM.DLL` source/binaries are absent. The install
  test uses a minimal Win16 `REGEDIT.EXE` stub and a size-matched zero
  `WIN87EM.DLL` placeholder. DOSBox-X has an emulated FPU, so Windows 3.1
  boots without loading WIN87EM; real 386/486 hardware without a 387 would
  need the real DLL.
- Non-standard printer add-ons (`deskjet`, `entwood`, `xerox`, `plotters`)
  are not built; the main printer drivers are.
- The one-shot original `BUILD.BAT` depends on internal Microsoft tools
  (SLM/ssync, `in`, `out`, `c:\bin\batch\cr.txt`) not on the disc; this
  harness drives the component makefiles directly.

## License

The scripts/docs in this repository are released under the MIT License (see
`LICENSE`). They do not include or license any Microsoft or IBM source code
or binaries; you must obtain the archive.org download separately and comply
with whatever law applies to it in your jurisdiction.
