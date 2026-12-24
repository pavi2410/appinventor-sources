#!/usr/bin/env python3
"""Generate App Inventor reference docs: component markdown + Jekyll HTML."""

import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path


def copy_tree(src, dst):
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst)


def overlay_component_md(gen_jar, dest_components):
    dest_components.mkdir(parents=True, exist_ok=True)
    count = 0
    with zipfile.ZipFile(gen_jar) as zf:
        for name in zf.namelist():
            base = os.path.basename(name)
            if not base.endswith(".md") or base == "internal.md":
                continue
            dest_components.joinpath(base).write_bytes(zf.read(name))
            count += 1
    return count


def run_jekyll(markdown_dir, html_dir, gem_home):
    env = os.environ.copy()
    env["BUNDLE_PATH"] = str(Path(gem_home).resolve())
    env["BUNDLE_DISABLE_SHARED_GEMS"] = "1"
    subprocess.check_call(
        ["bundle", "install"],
        cwd = markdown_dir,
        env = env,
    )
    subprocess.check_call(
        ["bundle", "exec", "jekyll", "build", "-d", str(html_dir)],
        cwd = markdown_dir,
        env = env,
    )


def copy_reference(html_dir, out_dir):
    ref = html_dir / "reference"
    if not ref.is_dir():
        raise SystemExit("Jekyll did not produce html/reference")
    copy_tree(ref, out_dir / "reference")
    index = html_dir / "index.html"
    if index.is_file():
        shutil.copy2(index, out_dir / "index.html")


def count_files(path):
    return sum(1 for p in path.rglob("*") if p.is_file())


def main():
    gen_jar, markdown_src, out_dir, gem_home = [Path(p).resolve() for p in sys.argv[1:5]]
    out = out_dir
    work = out / "_work"
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)

    markdown = work / "markdown"
    copy_tree(markdown_src, markdown)
    generated = overlay_component_md(gen_jar, markdown / "reference" / "components")
    print("overlayed component markdown files:", generated)

    html = work / "html"
    run_jekyll(markdown, html, gem_home)
    copy_reference(html, out)
    print("reference files:", count_files(out / "reference"))


if __name__ == "__main__":
    main()
