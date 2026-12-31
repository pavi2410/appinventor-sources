#!/usr/bin/env python3
"""Pack aiplayapp sources plus android.keystore into aiplayapp.zip."""

import os
import sys
import zipfile

_PREFIX = "appinventor/aiplayapp/"
_KEEP = ("src/", "youngandroidproject/", "assets/")


def _arcname(path):
    norm = path.replace("\\", "/")
    idx = norm.find(_PREFIX)
    if idx >= 0:
        return norm[idx + len(_PREFIX):]
    return os.path.basename(norm)


def main():
    if len(sys.argv) < 3:
        sys.stderr.write("usage: playzip.py <out.zip> <keystore> [sources...]\n")
        return 2
    out, keystore = sys.argv[1], sys.argv[2]
    sources = sys.argv[3:]
    with zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for src in sources:
            if not os.path.isfile(src):
                continue
            arc = _arcname(src)
            if not arc.startswith(_KEEP):
                continue
            zf.write(src, arc)
        zf.write(keystore, "android.keystore")
    return 0


if __name__ == "__main__":
    sys.exit(main())
