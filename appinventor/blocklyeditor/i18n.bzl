"""Blockly translation generation with Ant release cache filenames."""

def _blockly_i18n_impl(ctx):
    release = ctx.attr.release
    dest = ctx.actions.declare_directory(ctx.attr.out_dir)
    i18n = ctx.actions.declare_file(ctx.attr.i18n_out)
    args = ctx.actions.args()
    args.add(ctx.file.ai_dir.dirname)
    args.add(ctx.file.blockly_dir.dirname)
    args.add(dest.path)
    args.add("true" if release else "false")
    ctx.actions.run(
        executable = ctx.executable.generator,
        arguments = [args],
        inputs = ctx.files.ai_json + ctx.files.blockly_json,
        outputs = [dest],
        tools = [ctx.attr.generator[DefaultInfo].files_to_run],
        mnemonic = "BlocklyI18n",
    )
    ctx.actions.run_shell(
        command = "cp '{}/i18n.java' '{}'".format(dest.path, i18n.path),
        inputs = [dest],
        outputs = [i18n],
        mnemonic = "CopyI18nJavaOut",
    )
    return [
        DefaultInfo(files = depset([i18n])),
        OutputGroupInfo(messages = depset([dest])),
    ]

blockly_i18n = rule(
    implementation = _blockly_i18n_impl,
    attrs = {
        "generator": attr.label(executable = True, cfg = "exec", mandatory = True),
        "ai_json": attr.label_list(allow_files = True),
        "blockly_json": attr.label_list(allow_files = True),
        "ai_dir": attr.label(allow_single_file = True, mandatory = True),
        "blockly_dir": attr.label(allow_single_file = True, mandatory = True),
        "out_dir": attr.string(default = "msg-release"),
        "i18n_out": attr.string(default = "i18n.release.java"),
        "release": attr.bool(default = True),
    },
)
