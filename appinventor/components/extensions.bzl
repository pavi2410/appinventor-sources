"""Pack .aix archives with Ant extensions.packagefqcn and proguard flags."""

load("@bazel_skylib//rules:common_settings.bzl", "BuildSettingInfo")

def _one(target):
    files = target[DefaultInfo].files.to_list()
    jars = [f for f in files if f.extension == "jar"]
    if jars:
        return jars[0]
    if len(files) != 1:
        fail("expected one file from %s, got %s" % (target.label, files))
    return files[0]

def _extensions_impl(ctx):
    out_dir = ctx.actions.declare_directory("extensions")
    fqcn = "true" if ctx.attr._fqcn[BuildSettingInfo].value else "false"
    proguard = "1" if ctx.attr._proguard[BuildSettingInfo].value else "0"
    args = [
        "python3",
        ctx.file.packer.path,
        _one(ctx.attr.runtime_jar).path,
        _one(ctx.attr.runtime_gen).path,
        _one(ctx.attr.ext_lib).path,
        _one(ctx.attr.ext_gen).path,
        _one(ctx.attr.generator).path,
        ctx.file.json.path,
        ctx.file.android_jar.path,
        ctx.file.d8.path,
        ctx.file.proguard_jar.path,
        ctx.file.proguard_cfg.path,
        fqcn,
        proguard,
        out_dir.path,
    ]
    ctx.actions.run_shell(
        command = "mkdir -p '%s' && %s" % (out_dir.path, " ".join(["'%s'" % a for a in args])),
        inputs = ctx.files.runtime_jar + ctx.files.runtime_gen + ctx.files.ext_lib +
                 ctx.files.ext_gen + ctx.files.generator + [
                     ctx.file.packer,
                     ctx.file.json,
                     ctx.file.android_jar,
                     ctx.file.d8,
                     ctx.file.proguard_jar,
                     ctx.file.proguard_cfg,
                 ],
        outputs = [out_dir],
        mnemonic = "PackExtensions",
    )
    return [DefaultInfo(files = depset([out_dir]))]

pack_extensions = rule(
    implementation = _extensions_impl,
    attrs = {
        "runtime_jar": attr.label(mandatory = True),
        "runtime_gen": attr.label(mandatory = True),
        "ext_lib": attr.label(mandatory = True),
        "ext_gen": attr.label(mandatory = True),
        "generator": attr.label(mandatory = True),
        "json": attr.label(allow_single_file = True, mandatory = True),
        "android_jar": attr.label(allow_single_file = True, mandatory = True),
        "d8": attr.label(allow_single_file = True, mandatory = True),
        "proguard_jar": attr.label(allow_single_file = True, mandatory = True),
        "proguard_cfg": attr.label(allow_single_file = True, mandatory = True),
        "packer": attr.label(allow_single_file = True, mandatory = True),
        "_fqcn": attr.label(default = "//appinventor/components:extensions_package_fqcn"),
        "_proguard": attr.label(default = "//appinventor/components:proguard"),
    },
)
