"""Release Blockly filename hashing and index.jsp filtering."""

def _stage_release_aiblockly_impl(ctx):
    js = ctx.file.src
    out_dir = ctx.actions.declare_directory("ode-release-assets")
    stamp = ctx.actions.declare_file("aiblockly.stamp")
    ctx.actions.run_shell(
        command = """
            set -e
            mkdir -p "{dir}"
            hash=$(sha256sum "{src}" | awk '{{print $1}}')
            cp "{src}" "{dir}/aiblockly-${{hash}}.cache.js"
            printf '%s.cache' "$hash" > "{stamp}"
        """.format(dir = out_dir.path, src = js.path, stamp = stamp.path),
        inputs = [js],
        outputs = [out_dir, stamp],
        mnemonic = "StageReleaseAiBlockly",
    )
    return [DefaultInfo(files = depset([out_dir])), OutputGroupInfo(stamp = depset([stamp]))]

stage_release_aiblockly = rule(
    implementation = _stage_release_aiblockly_impl,
    attrs = {
        "src": attr.label(allow_single_file = True, mandatory = True),
    },
)

def _filter_release_index_impl(ctx):
    out = ctx.actions.declare_file("filtered-release/index.jsp")
    ctx.actions.run_shell(
        command = """
            set -e
            checksum=$(cat "{stamp}")
            sed -e "s/@blocklyeditor_BlocklyChecksum@/${{checksum}}/g" \
                -e "s/@blocklyeditor_isRelease@/true/g" \
                "{tpl}" > "{out}"
        """.format(
            stamp = ctx.file.stamp.path,
            tpl = ctx.file.template.path,
            out = out.path,
        ),
        inputs = [ctx.file.template, ctx.file.stamp],
        outputs = [out],
        mnemonic = "FilterReleaseIndexJsp",
    )
    return [DefaultInfo(files = depset([out]))]

filter_release_index_jsp = rule(
    implementation = _filter_release_index_impl,
    attrs = {
        "template": attr.label(allow_single_file = True, mandatory = True),
        "stamp": attr.label(allow_single_file = True, mandatory = True),
    },
)
