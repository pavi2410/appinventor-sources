"""Cross-platform Blockly Closure compile."""

_SKIP_JS = (
    "blockly_compressed.js",
    "block-lexical-variables",
    "typeblocking-",
    "field-multilineinput",
    "base.js",
)

def _skip(path):
    for token in _SKIP_JS:
        if token in path:
            return True
    return False

def _blockly_compile_impl(ctx):
    out = ctx.outputs.out
    args = ctx.actions.args()
    args.add("--compilation_level", "BUNDLE")
    args.add("--language_in", "ECMASCRIPT_NEXT")
    args.add("--language_out", "ECMASCRIPT_NEXT")
    args.add("--js_output_file", out)
    args.add_all(ctx.files.libs, before_each = "--js")

    srcs = [f for f in ctx.files.srcs if f.basename.endswith(".js") and not _skip(f.path)]
    args.add_all(sorted(srcs), before_each = "--js")
    args.add("--js", ctx.file.base)
    args.add("--entry_point=goog:AI.Blockly.BlocklyEditor")
    args.add("--charset", "UTF-8")
    args.add("--dependency_mode=PRUNE_LEGACY")

    inputs = depset(ctx.files.srcs + ctx.files.libs + [ctx.file.base])
    ctx.actions.run(
        executable = ctx.executable.compiler,
        arguments = [args],
        inputs = inputs,
        outputs = [out],
        tools = [ctx.attr.compiler[DefaultInfo].files_to_run],
        mnemonic = "BlocklyCompile",
        progress_message = "Compiling Blockly editor",
    )
    return [DefaultInfo(files = depset([out]))]

blockly_compile = rule(
    implementation = _blockly_compile_impl,
    attrs = {
        "srcs": attr.label_list(allow_files = [".js"]),
        "libs": attr.label_list(allow_files = True),
        "base": attr.label(allow_single_file = True),
        "compiler": attr.label(executable = True, cfg = "exec", mandatory = True),
        "out": attr.output(mandatory = True),
    },
)
