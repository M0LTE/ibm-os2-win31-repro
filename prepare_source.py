#!/usr/bin/env python3
"""Prepare a writable DOSBox D: work tree from the extracted IBM OS/2 Win31 CD.

Layout created:
    WORK/d/win31    <- extracted win31/win31
    WORK/d/dos      <- extracted win31/dos
    WORK/d/sonic    <- extracted win31/sonic
    WORK/d/winhelp  <- extracted win31/winhelp

Applies the small build fixes that were needed for the original 1992 toolchain
under DOSBox-X, and installs the helper batch files into D:\\win31.
"""
import os
import re
import shutil
import sys
from pathlib import Path


def find_ci(base: Path, *parts: str) -> Path:
    cur = base
    for part in parts:
        if not cur.is_dir():
            raise FileNotFoundError(cur)
        found = None
        for entry in cur.iterdir():
            if entry.name.lower() == part.lower():
                found = entry
                break
        if found is None:
            raise FileNotFoundError(f"{cur}/{part}")
        cur = found
    return cur


def copy_ci(src_base: Path, rel_parts, dst_dir: Path):
    src = find_ci(src_base, *rel_parts)
    dst_dir.mkdir(parents=True, exist_ok=True)
    target = dst_dir / src.name
    shutil.copy2(src, target)
    print(f"  copied {src} -> {target}")


def patch_makefiles(root: Path):
    convdll = re.compile(rb"(?im)^([ \t]+)convdll\b")
    command_c = re.compile(rb"(?i)\bcommand(?:\.com)?\s+/c\s+")
    n = 0
    for dp, dn, fn in os.walk(root):
        for f in fn:
            if f.upper() == "MAKEFILE" or f.upper().endswith(".MAK"):
                p = Path(dp) / f
                data = p.read_bytes()
                new = convdll.sub(rb"\1-convdll", data)
                new = command_c.sub(b"", new)
                if new != data:
                    p.write_bytes(new)
                    n += 1
    print(f"  patched {n} makefiles (convdll exit code / command /c)")


def main():
    if len(sys.argv) != 3:
        print("usage: prepare_source.py <extracted-CD-root> <work-dir>", file=sys.stderr)
        return 2
    src = Path(sys.argv[1]).resolve()
    work = Path(sys.argv[2]).resolve()

    # Locate the four source trees inside the extracted CD.
    if (src / "win31" / "win31").is_dir():
        root = src / "win31"
    elif (src / "win31").is_dir() and (src / "dos").is_dir():
        root = src
    else:
        print(f"cannot find win31/win31 under {src}", file=sys.stderr)
        return 2

    d_root = work / "d"
    if d_root.exists():
        shutil.rmtree(d_root)
    d_root.mkdir(parents=True)
    print(f"copying source trees to {d_root} ...")
    for name in ("win31", "dos", "sonic", "winhelp"):
        shutil.copytree(root / name, d_root / name, copy_function=shutil.copy2)
    main_tree = d_root / "win31"  # D:\win31

    print("applying makefile patches ...")
    patch_makefiles(d_root)

    print("copying prerequisite headers into INCLUDE paths ...")
    # Headers expected by the component makefiles (normally copied by the
    # internal MIGRATE step, which is not present on the CD).
    for f in ("WINKERN.INC", "TDB.INC"):
        copy_ci(main_tree / "core" / "kernel", (f,), main_tree / "core" / "inc")
        copy_ci(main_tree / "core" / "kernel", (f,), main_tree / "dev" / "inc")
    for f in ("commdlg.h", "dlgs.h", "cderr.h"):
        copy_ci(main_tree / "sdk" / "commdlg", (f,), main_tree / "core" / "inc")
    copy_ci(main_tree / "sdk" / "ole" / "client", ("ole.h",), main_tree / "dev" / "inc")
    for f in ("toolhelp.h", "toolhelp.inc"):
        copy_ci(main_tree / "core" / "debug" / "toolhelp", (f,), main_tree / "core" / "inc")

    print("applying WinHelp patches ...")
    help3_dir = d_root / "winhelp" / "help3.1"
    mk = help3_dir / "MAKEFILE"
    data = mk.read_bytes()
    for comp in (b"FORAGE", b"HC", b"SHED"):
        pat = re.compile(rb"(?im)^([ \t]*)!INCLUDE \$\(%s\)\\makefile\." % comp)
        data = pat.sub(lambda m: m.group(1) + b"# skipped (missing source): " + m.group(0).lstrip(), data)
    mk.write_bytes(data)

    vernum = find_ci(help3_dir / "inc", "vernum.h")
    vdata = vernum.read_bytes()
    if b"szVerUser" not in vdata:
        if not vdata.endswith(b"\n"):
            vdata += b"\r\n"
        vdata += b'#define szVerUser "1992-03-26"\r\n'
        vernum.write_bytes(vdata)

    (d_root / "winhelp" / "TOOLS.INI").write_bytes(
        b"[nmake]\r\nTHCTOOLS=d:\\winhelp\\thctools\r\nBROWSE=0\r\n"
    )

    # DOSBox-X memory workaround: use the older NMAKE under XMSMAKE for the
    # WinHelp build so the Microsoft C 6 compiler has enough free memory.
    oldnm = help3_dir / "oldnm"
    oldnm.mkdir(parents=True, exist_ok=True)
    for f in ("NMAKE.EXE", "XMSMAKE.EXE"):
        shutil.copy2(find_ci(main_tree / "dev" / "tools", f), oldnm / f)

    print("copying RC preprocessor files for Win386 sub-projects ...")
    w386 = main_tree / "win386r"
    for proj in ("pifedit", "w386cpl", "winmem32", "vmdosapp",
                 "vmdosapp/fonts", "vmdosapp/fonts/select", "vmdosapp/grabber"):
        dst = (w386 / proj).resolve()
        dst.mkdir(parents=True, exist_ok=True)
        for f in ("RCPP.ERR", "RCPP.EXE"):
            srcf = find_ci(w386 / "tools", f)
            shutil.copy2(srcf, dst / srcf.name)

    print("copying REGEDIT stub source/helper ...")
    stub_src = Path(__file__).resolve().parent / "regstub"
    if stub_src.is_dir():
        dst = main_tree / "regstub"
        dst.mkdir(parents=True, exist_ok=True)
        for f in stub_src.iterdir():
            if f.is_file():
                shutil.copy2(f, dst / f.name)

    print("installing DOSBox helper batch files ...")
    bat_dir = Path(__file__).resolve().parent / "dosbat"
    for f in bat_dir.iterdir():
        if f.is_file():
            shutil.copy2(f, main_tree / f.name)

    print("preparation complete.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
