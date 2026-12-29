#!/usr/bin/env python3
"""Assemble a flat Windows 3.1 install-source directory from the rebuilt tree.

Reads SETUP.INF from the build tree, resolves every referenced source file
against the built/present files, and copies them (flat, uppercase 8.3 names)
into the output directory alongside SETUP.EXE / SETUP.INF / CONTROL.INF.

Usage: assemble_install.py <build-root> <out-dir> [--placeholders]
<build-root> is the DOSBox D: tree containing win31/, dos/, sonic/, winhelp/.
"""
import os, re, shutil, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent

def ci(p: Path):
    if p.exists():
        return p
    if p.parent.exists():
        for e in p.parent.iterdir():
            if e.name.lower() == p.name.lower():
                return e
    return p


def main():
    if len(sys.argv) < 3:
        print(__doc__); return 2
    broot = Path(sys.argv[1]).resolve()
    out = Path(sys.argv[2]).resolve()
    placeholders = '--placeholders' in sys.argv[3:]
    main_tree = broot / 'win31'
    setup_dir = main_tree / 'apps' / 'setup'
    inf = (setup_dir / 'SETUP.INF').read_text(errors='replace').replace('\r', '')

    # Gather references from SETUP.INF.
    skip_secs = {'DelFiles', 'RenFiles', 'compatibility', 'incompTSR1',
                 'incompTSR2', 'block_devices', 'ini.upd.patches', 'ini.upd.31',
                 'translate', 'setup', 'run', 'dialog', 'data', 'user',
                 'new.groups', 'progman.groups', 'group1', 'group2', 'group3',
                 'group4', 'group5', 'group6', 'group7'}
    refs = set()
    section = ''
    for line in inf.splitlines():
        m = re.match(r'^\s*\[([^\]]+)\]', line)
        if m:
            section = m.group(1); continue
        if section in skip_secs:
            continue
        s = line.strip()
        if not s or s.startswith(';') or s.startswith('#'):
            continue
        # any disk:filename reference anywhere on the line
        for m in re.finditer(r'(?:^|[\s,])(\d+):([A-Za-z0-9_.~\-\\/]+)', s):
            refs.add(m.group(2).lower())
        # leading file-list entry (filename, optional disk prefix)
        if '=' in s and not re.match(r'^\s*\d+:', s):
            continue
        m = re.match(r'^(?:(\d+):)?([A-Za-z0-9_~.$+\-\\/]+)\s*,', s)
        if m:
            n = m.group(2).lower()
            if '.' in n or n in ('winver', 'prtupd', 'setup'):
                refs.add(n)

    # Build an index of available files, preferring built/retail outputs.
    files = []
    for base in (broot / 'win31', broot / 'dos', broot / 'sonic', broot / 'winhelp'):
        if not base.exists(): continue
        for dp, dn, fn in os.walk(base):
            for f in fn:
                p = Path(dp) / f
                files.append(p)
    by_name = {}
    for p in files:
        by_name.setdefault(p.name.lower(), []).append(p)

    explicit = {
        'setup.exe': setup_dir / 'retail' / 'SETUP.EXE',
        'setup.inf': setup_dir / 'SETUP.INF',
        'control.inf': setup_dir / 'CONTROL.INF',
        'apps.inf': setup_dir / 'APPS.INF',
        'prtupd.inf': setup_dir / 'PRTUPD.INF',
        'prtupd': setup_dir / 'PRTUPD.INF',
        'winver': setup_dir / 'winver' / 'WINVER.EXE',
        'winver.exe': setup_dir / 'winver' / 'WINVER.EXE',
        'keyboard.drv': main_tree / 'drivers' / 'keyboard' / 'kbd.drv',
        'v7vga.drv': main_tree / 'drivers' / 'display' / '8plane' / 'v7vga' / 'mak' / 'V731VGA.drv',
        'winoa386.mod': main_tree / 'win386r' / 'vmdosapp' / 'WINOA386.MOD',
        'win386.exe': main_tree / 'win386r' / 'win386.exe',
        'winhelp.exe': broot / 'winhelp' / 'help3.1' / 'nbin' / 'WINHELP.EXE',
        'win.cnf': main_tree / 'core' / 'winoldap' / 'setup' / 'WIN.CNF',
        'win.com': main_tree / 'core' / 'winoldap' / 'setup' / 'win.com',
        'krnl386.exe': main_tree / 'core' / 'kernel' / 'retail3' / 'krnl386.exe',
        'krnl286.exe': main_tree / 'core' / 'kernel' / 'retail2' / 'krnl286.exe',
        'gdi.exe': main_tree / 'core' / 'gdi' / 'retail' / 'GDI.EXE',
        'user.exe': main_tree / 'core' / 'user' / 'retail' / 'USER.EXE',
        'progman.exe': main_tree / 'core' / 'shell' / 'progman' / 'PROGMAN.EXE',
        'winfile.exe': main_tree / 'core' / 'shell' / 'winfile' / 'lfn' / 'WINFILE.EXE',
        'control.exe': main_tree / 'core' / 'shell' / 'cpl' / 'CONTROL.EXE',
        'main.cpl': main_tree / 'core' / 'shell' / 'control' / 'MAIN.CPL',
        'cpwin386.cpl': main_tree / 'win386r' / 'w386cpl' / 'CPWIN386.CPL',
        'pifedit.exe': main_tree / 'win386r' / 'pifedit' / 'PIFEDIT.EXE',
        'printman.exe': main_tree / 'core' / 'shell' / 'printman' / 'PRINTMAN.EXE',
        'taskman.exe': main_tree / 'core' / 'shell' / 'taskman' / 'TASKMAN.EXE',
        'shell.dll': main_tree / 'core' / 'shell' / 'library' / 'SHELL.DLL',
        'winoldap.mod': main_tree / 'core' / 'winoldap' / 'woa286rm' / 'WINOLDAP.MOD',
        'dswap.exe': main_tree / 'core' / 'winoldap' / 'swapper' / 'DSWAP.EXE',
        'wswap.exe': main_tree / 'core' / 'winoldap' / 'swapper' / 'WSWAP.EXE',
        'system.drv': main_tree / 'core' / 'system' / 'SYSTEM.DRV',
        'hpsystem.drv': main_tree / 'core' / 'system' / 'HPSYSTEM.DRV',
        'comm.drv': main_tree / 'drivers' / 'comm' / 'COMM.DRV',
        'msd.exe': main_tree / 'sdk' / 'msd200' / 'MSD.EXE',
        'himem.sys': broot / 'dos' / 'dev' / 'himem' / 'HIMEM.SYS',
        'ramdrive.sys': broot / 'dos' / 'dev' / 'ramdrive' / 'RAMDRIVE.SYS',
        'emm386.exe': broot / 'dos' / 'dev' / 'emm386' / 'emm386.exe',
        'win386.ps2': main_tree / 'win386r' / 'WIN386.PS2',
        'vddtiga.386': main_tree / 'win386r' / 'VDDTIGA.386',
        'v7vdd.386': main_tree / 'win386r' / 'V7VDD.386',
        'vddxga.386': main_tree / 'win386r' / 'VDDXGA.386',
        'moricons.dll': main_tree / 'build' / 'nodebug' / 'MORICONS.DLL',
        'dosapp.fon': main_tree / 'win386r' / 'vmdosapp' / 'fonts' / 'select' / 'DOSAPP.FON',
        'app850.fon': main_tree / 'win386r' / 'vmdosapp' / 'fonts' / 'select' / 'APP850.FON',
    }

    def rank(p: Path):
        s = str(p).lower()
        score = 0
        if 'debug' in s: score -= 100
        if 'retail' in s or 'lfn' in s or 'nodebug' in s: score += 30
        if s.startswith(str((main_tree / 'build' / 'nodebug').resolve()).lower()): score += 20
        try:
            score += min(10, (p.stat().st_mtime - 1600000000) / 1e7)
        except OSError:
            pass
        return score

    missing = []
    chosen = {}
    for name in sorted(refs):
        if name in ('win.ini', 'system.ini'):
            continue
        if name in explicit:
            ex = ci(explicit[name])
            if not ex.exists():
                # fallbacks for outputs that Win386 leaves in a subdir
                if name == 'vddtiga.386':
                    ex = ci(main_tree / 'win386r' / 'vxd' / 'vddtiga' / 'VDDVGA.386')
                elif name == 'v7vdd.386':
                    ex = ci(main_tree / 'win386r' / 'vxd' / 'v7vdd' / 'v7vdd.386')
                elif name == 'winoa386.mod':
                    ex = ci(main_tree / 'win386r' / 'vmdosapp' / 'WINOA386.MOD')
            if ex.exists():
                chosen[name] = ex
                continue
        cands = by_name.get(name, [])
        if not cands and name == 'winver':
            cands = by_name.get('winver.exe', [])
        if cands:
            chosen[name] = sorted(cands, key=rank, reverse=True)[0]
        else:
            missing.append(name)

    # known optional / non-installed references
    optional_missing = {'foo.txt', '1vmd.386', 'ega.sys', 'pmspl20.dll',
                        'winpopup.exe', 'winpopup.hlp'}
    unresolved = [m for m in missing if m not in optional_missing]
    print(f'references={len(refs)} resolved={len(chosen)} missing={len(missing)}')
    if unresolved:
        print('UNRESOLVED:', ', '.join(unresolved))
    print('optional/unbuilt refs:', ', '.join(sorted(optional_missing.intersection(missing))))

    if out.exists():
        shutil.rmtree(out)
    out.mkdir(parents=True)
    # copy chosen files with uppercase target names
    for name, src in sorted(chosen.items()):
        target_name = name.upper()
        if target_name == 'WINVER':
            # SETUP.INF refers to disk-5 file literally named WINVER
            # (no extension); also provide WINVER.EXE for convenience.
            shutil.copy2(src, out / 'WINVER')
            shutil.copy2(src, out / 'WINVER.EXE')
            continue
        elif target_name == 'PRTUPD':
            target_name = 'PRTUPD.INF'
        shutil.copy2(src, out / target_name)
    # explicit extra files needed by setup / answer file
    for src_name, dst_name in [
        (ci(setup_dir / 'retail' / 'SETUP.EXE'), 'SETUP.EXE'),
        (ci(setup_dir / 'SETUP.INF'), 'SETUP.INF'),
        (ci(setup_dir / 'CONTROL.INF'), 'CONTROL.INF'),
        (ci(setup_dir / 'APPS.INF'), 'APPS.INF'),
        (ci(setup_dir / 'PRTUPD.INF'), 'PRTUPD.INF'),
        (ci(setup_dir / 'SETUP.SHH'), 'SETUP.SHH'),
    ]:
        if src_name.exists():
            shutil.copy2(src_name, out / dst_name)
    # Files whose source is genuinely absent from this CD:
    # - REGEDIT.EXE: use minimal Win16 stub if available (or placeholder).
    # - WIN87EM.DLL: no source/binary on CD; use size-matched placeholder.
    stub = ci(broot / 'win31' / 'regstub' / 'REGEDIT.EXE')
    if not stub.exists():
        stub = HERE / 'stub' / 'REGEDIT.EXE'
    if not (out / 'REGEDIT.EXE').exists():
        if stub.exists():
            shutil.copy2(stub, out / 'REGEDIT.EXE')
            print('using minimal REGEDIT.EXE stub:', stub)
        elif placeholders:
            (out / 'REGEDIT.EXE').write_bytes(b'\0' * 32336)
            print('using zero REGEDIT.EXE placeholder')
        else:
            unresolved.append('regedit.exe')
    if not (out / 'WIN87EM.DLL').exists():
        if placeholders:
            (out / 'WIN87EM.DLL').write_bytes(b'\0' * 12800)
            print('using zero WIN87EM.DLL placeholder (source absent from CD)')
        else:
            unresolved.append('win87em.dll')
    print(f'copied {len(list(out.iterdir()))} files to {out}')
    if unresolved:
        print('Still unresolved (expected absent-from-CD files):', ', '.join(unresolved))
        if not placeholders:
            return 1
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
