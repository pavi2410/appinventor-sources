#!/usr/bin/env python3
"""Pack Ant-style standalone.zip."""

import os
import sys
import zipfile


def add_tree(zf, src_dir, dest_prefix):
    for root, _, files in os.walk(src_dir):
        for name in files:
            path = os.path.join(root, name)
            rel = os.path.relpath(path, src_dir)
            dest = os.path.join(dest_prefix, rel) if dest_prefix else rel
            zf.write(path, dest)


def war_root(war):
    nested = os.path.join(war, "war")
    return nested if os.path.isdir(nested) else war


def main():
    out, war, starter, readme, tpl, ini, server = sys.argv[1:8]
    war_zip = out + ".war"
    with zipfile.ZipFile(war_zip, "w", zipfile.ZIP_DEFLATED) as zf:
        add_tree(zf, war_root(war), "")
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.write(war_zip, "appinventor.war")
        zf.write(starter, "starter.jar")
        zf.write(readme, "README.txt")
        zf.write(tpl, "appinventor.tpl")
        zf.write(ini, "appinventor.ini.sample")
        zf.write(server, "buildserver/" + os.path.basename(server))
    os.remove(war_zip)


if __name__ == "__main__":
    main()
