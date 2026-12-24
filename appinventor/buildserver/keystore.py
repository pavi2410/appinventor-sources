#!/usr/bin/env python3
"""Create a hermetic Android debug keystore matching Ant MakeKeyStore."""

import os
import subprocess
import sys


def _keytool():
    home = os.environ.get("JAVA_HOME")
    if home:
        candidate = os.path.join(home, "bin", "keytool")
        if os.path.isfile(candidate):
            return candidate
        candidate = candidate + ".exe"
        if os.path.isfile(candidate):
            return candidate
    return "keytool"


def main():
    if len(sys.argv) != 2:
        sys.stderr.write("usage: keystore.py <out.keystore>\n")
        return 2
    out = sys.argv[1]
    parent = os.path.dirname(out)
    if parent:
        os.makedirs(parent, exist_ok=True)
    if os.path.exists(out):
        os.remove(out)
    cmd = [
        _keytool(),
        "-genkey",
        "-noprompt",
        "-alias",
        "androidkey",
        "-dname",
        "CN=Android Debug, O=Android, C=US",
        "-keystore",
        out,
        "-storepass",
        "android",
        "-keypass",
        "android",
        "-keyalg",
        "rsa",
        "-validity",
        "10000",
    ]
    subprocess.check_call(cmd)
    return 0


if __name__ == "__main__":
    sys.exit(main())
