"""Expose annotation-processor outputs from a java_library."""

load("@rules_java//java:defs.bzl", "JavaInfo")

def _generated_source_jar_impl(ctx):
    jars = [
        output.generated_source_jar
        for output in ctx.attr.lib[JavaInfo].java_outputs
        if output.generated_source_jar
    ]
    return [DefaultInfo(files = depset(jars))]

generated_source_jar = rule(
    implementation = _generated_source_jar_impl,
    attrs = {
        "lib": attr.label(providers = [JavaInfo]),
    },
)

def _robolectric_layout_impl(ctx):
    outs = []
    manifest = ctx.actions.declare_file("tests/AndroidManifest.xml")
    ctx.actions.symlink(output = manifest, target_file = ctx.file.manifest)
    outs.append(manifest)
    for src in ctx.files.res + ctx.files.assets:
        rel = src.path.split("/tests/", 1)[1]
        out = ctx.actions.declare_file("tests/" + rel)
        ctx.actions.symlink(output = out, target_file = src)
        outs.append(out)
    return [DefaultInfo(files = depset(outs), runfiles = ctx.runfiles(files = outs))]

robolectric_layout = rule(
    implementation = _robolectric_layout_impl,
    attrs = {
        "assets": attr.label(allow_files = True),
        "manifest": attr.label(allow_single_file = True),
        "res": attr.label(allow_files = True),
    },
)
