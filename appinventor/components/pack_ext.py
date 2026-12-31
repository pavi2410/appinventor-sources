#!/usr/bin/env python3
"""Pack App Inventor .aix archives using the Ant extensions pipeline."""

import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path


def unzip(src, dest):
    dest.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(src) as zf:
        zf.extractall(dest)


def extract_named(jar, names, dest):
    dest.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(jar) as zf:
        for name in names:
            data = zf.read(name)
            (dest / name).write_bytes(data)


def jar_classes(class_dir, out_jar):
    with zipfile.ZipFile(out_jar, "w", zipfile.ZIP_DEFLATED) as zf:
        for path in class_dir.rglob("*.class"):
            zf.write(path, path.relative_to(class_dir).as_posix())


def unjar_libs(class_dir):
    for jar in list(class_dir.rglob("*.jar")):
        unzip(jar, jar.parent)
        jar.unlink()


def run(cmd):
    subprocess.check_call(cmd)


def proguard(in_jar, out_jar, cfg, android_runtime, lib_jars, mapping):
    args = [
        "java", "-jar", str(PROGUARD),
        "-include", str(cfg),
        "-injars", str(in_jar),
        "-outjars", str(out_jar),
        "-libraryjars", str(android_runtime),
        "-printmapping", str(mapping),
        "-overloadaggressively",
    ]
    for jar in lib_jars:
        args.extend(["-libraryjars", str(jar)])
    run(args)


def d8(in_jar, out_dir, android_jar, runtime_jar):
    out_dir.mkdir(parents=True, exist_ok=True)
    run([
        "java", "-cp", str(D8), "com.android.tools.r8.D8",
        "--lib", str(android_jar),
        "--classpath", str(runtime_jar),
        "--min-api", "8",
        "--output", str(out_dir),
        str(in_jar),
    ])
    classes_dex = out_dir / "classes.dex"
    classes_jar = out_dir / "classes.jar"
    if classes_dex.exists():
        with zipfile.ZipFile(classes_jar, "w") as zf:
            zf.write(classes_dex, "classes.dex")
        classes_dex.unlink()


def zip_dir(src_dir, dest_aix, arc_root):
    dest_aix.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(dest_aix, "w", zipfile.ZIP_DEFLATED) as zf:
        for path in src_dir.rglob("*"):
            if path.is_file():
                zf.write(path, (Path(arc_root) / path.relative_to(src_dir)).as_posix())


def main():
    global PROGUARD, D8
    (
        runtime_jar,
        runtime_gen,
        ext_jar,
        ext_gen,
        generator,
        json_jar,
        android_jar,
        d8_jar,
        proguard_jar,
        proguard_cfg,
        fqcn,
        use_proguard,
        out_dir,
    ) = sys.argv[1:14]
    PROGUARD = Path(proguard_jar)
    D8 = Path(d8_jar)

    work = Path(out_dir) / "_work"
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)

    json_dir = work / "json"
    extract_named(runtime_gen, ["simple_components.json", "simple_components_build_info.json"], json_dir)
    if Path(ext_gen).is_file():
        extract_named(ext_gen, ["simple_components.json", "simple_components_build_info.json"], work / "extjson")
        # Prefer the extension compile descriptors when present.
        for name in ["simple_components.json", "simple_components_build_info.json"]:
            src = work / "extjson" / name
            if src.exists():
                shutil.copy2(src, json_dir / name)

    runtime_classes = work / "runtime-classes"
    unzip(runtime_jar, runtime_classes)
    ext_classes = work / "ext-classes"
    unzip(ext_jar, ext_classes)

    components = work / "externalComponents"
    temp = work / "externalComponents-class"
    components.mkdir()
    temp.mkdir()

    gen_cp = generator if generator.endswith(".jar") else generator
    run([
        "java", "-cp", os.pathsep.join([gen_cp, json_jar]),
        "com.google.appinventor.components.scripts.ExternalComponentGenerator",
        str(json_dir / "simple_components.json"),
        str(json_dir / "simple_components_build_info.json"),
        str(components),
        str(ext_classes),
        str(work / "deps"),
        str(temp),
        fqcn,
    ])

    (work / "deps").mkdir(exist_ok=True)
    aix_dir = Path(out_dir)
    packed = []
    for folder in sorted(p for p in temp.iterdir() if p.is_dir()):
        unjar_libs(folder)
        ext_jar_path = temp / (folder.name + ".jar")
        jar_classes(folder, ext_jar_path)
        if use_proguard == "1":
            pg_out = temp / (folder.name + "_p.jar")
            proguard(ext_jar_path, pg_out, Path(proguard_cfg), Path(runtime_jar), [], work / "proguard.map")
            ext_jar_path.unlink()
            pg_out.rename(ext_jar_path)
        dest = components / folder.name
        files = dest / "files"
        files.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ext_jar_path, files / "AndroidRuntime.jar")
        d8(ext_jar_path, dest, Path(android_jar), Path(runtime_jar))
        aix = aix_dir / (folder.name + ".aix")
        zip_dir(dest, aix, folder.name)
        packed.append(aix.name)

    shutil.rmtree(work, ignore_errors = True)
    print("packed", packed)


if __name__ == "__main__":
    main()
