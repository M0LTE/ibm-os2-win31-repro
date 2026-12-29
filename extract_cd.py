#!/usr/bin/env python3
"""Extract the raw MODE1/2352 CD image from the archive.org download.

Usage: extract_cd.py <archive-dir> <output-dir>

<archive-dir> must contain the archive.org files (Win31.bin / Win31.cue or
another .bin MODE1/2352 image). The 16-byte sync/header from each 2352-byte
raw sector is stripped to create a plain 2048-byte/sector ISO 9660 image,
which is then unpacked with 7-Zip into <output-dir>.

Requires: python3 and 7z (p7zip-full / 7zip).
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    archive = Path(sys.argv[1]).resolve()
    outdir = Path(sys.argv[2]).resolve()
    if not archive.is_dir():
        print(f"not a directory: {archive}", file=sys.stderr)
        return 2

    # Prefer the named image, otherwise any .bin file in the archive folder.
    binpath = None
    for name in ('Win31.bin', 'win31.bin'):
        p = archive / name
        if p.exists():
            binpath = p
            break
    if binpath is None:
        bins = sorted(p for p in archive.iterdir() if p.suffix.lower() == '.bin')
        if len(bins) == 1:
            binpath = bins[0]
    if binpath is None:
        print(f"cannot find Win31.bin (or a single .bin) in {archive}", file=sys.stderr)
        return 2

    try:
        seven = shutil.which('7z') or shutil.which('7za') or shutil.which('7zz')
        if not seven:
            raise FileNotFoundError
    except FileNotFoundError:
        print("7z/7za/7zz not found; install p7zip-full (or 7zip) first", file=sys.stderr)
        return 2

    size = binpath.stat().st_size
    if size % 2352 != 0:
        print(f"{binpath}: size {size} is not a multiple of 2352", file=sys.stderr)
        return 2
    sectors = size // 2352
    print(f"stripping 16-byte headers from {sectors} raw sectors ...")
    iso = outdir.parent / 'Win31.iso'
    os.makedirs(outdir.parent, exist_ok=True)
    with open(binpath, 'rb') as src, open(iso, 'wb') as dst:
        remaining = sectors
        while remaining:
            chunk = src.read(2352 * min(remaining, 4096))
            if not chunk:
                break
            n = len(chunk) // 2352
            buf = bytearray(2048 * n)
            for i in range(n):
                off = i * 2352 + 16
                buf[i * 2048:(i + 1) * 2048] = chunk[off:off + 2048]
            dst.write(buf)
            remaining -= n
    print(f"wrote {iso} ({iso.stat().st_size} bytes)")

    if outdir.exists():
        shutil.rmtree(outdir)
    outdir.mkdir(parents=True)
    print(f"extracting ISO to {outdir} ...")
    r = subprocess.run([seven, 'x', '-y', f'-o{outdir}', str(iso)],
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if r.returncode != 0:
        print(r.stdout, file=sys.stderr)
        return r.returncode
    # Verify expected layout
    for p in ('win31/win31', 'win31/dos', 'win31/sonic', 'win31/winhelp'):
        if not (outdir / p).is_dir():
            print(f"extracted tree missing {p}", file=sys.stderr)
            return 1
    print(f"extraction complete: {outdir}")
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
