"""Assemble Ant-compatible BuildServer /files and /tools resources."""

load("@rules_java//java:defs.bzl", "JavaInfo")

def _class_jar(target):
    if JavaInfo in target:
        for output in target[JavaInfo].java_outputs:
            return output.class_jar
    jars = [f for f in target[DefaultInfo].files.to_list() if f.extension == "jar"]
    if len(jars) != 1:
        fail("expected one jar from %s, got %s" % (target.label, jars))
    return jars[0]

def _merge_runtime_jar_impl(ctx):
    jars = [_class_jar(dep) for dep in ctx.attr.libs]
    args = ctx.actions.args()
    args.add("--output", ctx.outputs.out)
    args.add("--sources")
    args.add_all(jars)
    ctx.actions.run(
        executable = ctx.executable._singlejar,
        arguments = [args],
        inputs = jars,
        outputs = [ctx.outputs.out],
        mnemonic = "MergeAndroidRuntime",
    )
    return [DefaultInfo(files = depset([ctx.outputs.out]))]

merge_runtime_jar = rule(
    implementation = _merge_runtime_jar_impl,
    attrs = {
        "libs": attr.label_list(providers = [JavaInfo]),
        "out": attr.output(mandatory = True),
        "_singlejar": attr.label(
            default = Label("@rules_java//toolchains:singlejar"),
            executable = True,
            cfg = "exec",
            allow_single_file = True,
        ),
    },
)

def _support_dest(name):
    if name.endswith(".txt"):
        return "files/" + name
    ext = None
    if name.endswith(".aar"):
        ext = ".aar"
    elif name.endswith(".jar"):
        ext = ".jar"
    if ext == None:
        return None
    stem = name[:-len(ext)]
    idx = stem.rfind("-")
    if idx > 0:
        version = stem[idx + 1:]
        if version and version.replace(".", "").isdigit():
            return "files/" + stem[:idx] + ext
    return "files/" + name

def _one_file(target):
    if JavaInfo in target:
        return _class_jar(target)
    files = target[DefaultInfo].files.to_list()
    if len(files) != 1:
        fail("%s must provide exactly one file, got %s" % (target.label, files))
    return files[0]

def _place(ctx, src, dest, outs):
    out = ctx.actions.declare_file("runtime/" + dest)
    ctx.actions.symlink(output = out, target_file = src)
    outs.append(out)

def _runtime_layout_impl(ctx):
    outs = []
    for target, dest in ctx.attr.files.items():
        _place(ctx, _one_file(target), dest, outs)

    for src in ctx.files.support:
        dest = _support_dest(src.basename)
        if dest:
            _place(ctx, src, dest, outs)

    for src in ctx.files.natives:
        parts = src.path.split("/")
        _place(ctx, src, "files/" + parts[-2] + "/" + parts[-1], outs)

    for src in ctx.files.flatten:
        _place(ctx, src, "files/" + src.basename, outs)

    for target, dest in ctx.attr.tools.items():
        _place(ctx, _one_file(target), dest, outs)

    return [DefaultInfo(files = depset(outs))]

runtime_layout = rule(
    implementation = _runtime_layout_impl,
    attrs = {
        "files": attr.label_keyed_string_dict(allow_files = True),
        "support": attr.label_list(allow_files = True),
        "natives": attr.label_list(allow_files = True),
        "flatten": attr.label_list(allow_files = True),
        "tools": attr.label_keyed_string_dict(allow_files = True),
    },
)
