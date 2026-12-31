"""Ant package / standalone.zip layout."""

def _standalone_impl(ctx):
    out = ctx.outputs.out
    war_dir = ctx.files.war[0]
    args = ctx.actions.args()
    args.add(out.path)
    args.add(war_dir.path)
    args.add(ctx.file.starter.path)
    args.add(ctx.file.readme.path)
    args.add(ctx.file.tpl.path)
    args.add(ctx.file.ini.path)
    args.add(ctx.file.server.path)
    ctx.actions.run_shell(
        command = "python3 '{py}' '{out}' '{war}' '{starter}' '{readme}' '{tpl}' '{ini}' '{server}'".format(
            py = ctx.file._zip.path,
            out = out.path,
            war = war_dir.path,
            starter = ctx.file.starter.path,
            readme = ctx.file.readme.path,
            tpl = ctx.file.tpl.path,
            ini = ctx.file.ini.path,
            server = ctx.file.server.path,
        ),
        inputs = ctx.files.war + [
            ctx.file._zip,
            ctx.file.starter,
            ctx.file.readme,
            ctx.file.tpl,
            ctx.file.ini,
            ctx.file.server,
        ],
        outputs = [out],
        mnemonic = "StandaloneZip",
    )
    return [DefaultInfo(files = depset([out]))]

standalone_zip = rule(
    implementation = _standalone_impl,
    attrs = {
        "war": attr.label(mandatory = True),
        "starter": attr.label(allow_single_file = True, mandatory = True),
        "readme": attr.label(allow_single_file = True, mandatory = True),
        "tpl": attr.label(allow_single_file = True, mandatory = True),
        "ini": attr.label(allow_single_file = True, mandatory = True),
        "server": attr.label(allow_single_file = True, mandatory = True),
        "out": attr.output(mandatory = True),
        "_zip": attr.label(
            default = "//appinventor:standalone_zip.py",
            allow_single_file = True,
        ),
    },
)
