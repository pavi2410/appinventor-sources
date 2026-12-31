"""Hermetic Companion keystore, source zip, and Python runner."""

def _python(ctx):
    # Scripts are executable and use a python3 shebang on Unix. Windows CI should
    # invoke via `python` if the shebang is unavailable.
    return ctx.file.script

def _expand(ctx, value):
    for src in ctx.attr.srcs:
        files = src.files.to_list()
        if len(files) == 1:
            f = files[0]
            value = value.replace("$(location %s)" % src.label, f.path)
            value = value.replace("$(location %s)" % str(src.label), f.path)
            # BUILD files often write $(location :Target) for same-package labels.
            value = value.replace("$(location :%s)" % src.label.name, f.path)
            value = value.replace("$(location %s)" % f.short_path, f.path)
    for out in ctx.outputs.outs:
        value = value.replace("$(location %s)" % out.basename, out.path)
        value = value.replace("$@", out.path)
    return value

def _run_py_impl(ctx):
    args = ctx.actions.args()
    for arg in ctx.attr.args:
        args.add(_expand(ctx, arg))
    if ctx.attr.pass_srcs:
        args.add_all(ctx.files.srcs)
    inputs = [ctx.file.script] + ctx.files.srcs
    ctx.actions.run(
        executable = _python(ctx),
        arguments = [args],
        inputs = inputs,
        outputs = ctx.outputs.outs,
        mnemonic = "CompanionPy",
    )
    return [DefaultInfo(files = depset(ctx.outputs.outs))]

run_py = rule(
    implementation = _run_py_impl,
    attrs = {
        "script": attr.label(allow_single_file = True, mandatory = True),
        "srcs": attr.label_list(allow_files = True),
        "args": attr.string_list(),
        "pass_srcs": attr.bool(default = False),
        "outs": attr.output_list(mandatory = True),
    },
)
