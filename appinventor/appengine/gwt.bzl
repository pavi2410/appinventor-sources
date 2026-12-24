"""Release GWT compile for YaClient, matching Ant -Drelease=true."""

load("@bazel_skylib//rules:common_settings.bzl", "BuildSettingInfo")

def _ya_client_release_impl(ctx):
    ode = ctx.actions.declare_directory("ode-release")
    war = ctx.actions.declare_directory("ode-release-war")
    extra = ctx.actions.declare_directory("ode-release-extra")

    local_services = ctx.attr._local_services[BuildSettingInfo].value
    locale = ctx.attr._locale[BuildSettingInfo].value
    source_maps = ctx.attr._source_maps[BuildSettingInfo].value
    workers = ctx.attr._workers[BuildSettingInfo].value

    args = ctx.actions.args()
    args.add("-war", war.path)
    args.add("-logLevel", "INFO")
    args.add("-extra", extra.path)
    args.add("-setProperty", "local.services=%s" % ("true" if local_services else "false"))
    if locale:
        args.add("-setProperty", "locale=%s" % locale)
    args.add("-optimize", "9")
    args.add("-localWorkers", workers)
    args.add("com.google.appinventor.YaClient")

    ctx.actions.run(
        executable = ctx.executable.compiler,
        arguments = [args],
        inputs = depset(transitive = [
            ctx.attr.compiler[DefaultInfo].default_runfiles.files,
            depset(ctx.files.srcs),
        ]),
        outputs = [war, extra],
        tools = [ctx.attr.compiler[DefaultInfo].files_to_run],
        mnemonic = "YaClientRelease",
        progress_message = "GWT compile YaClient (release)",
    )

    ctx.actions.run_shell(
        command = """
            set -e
            mkdir -p "{ode}"
            cp -a "{war}/ode/." "{ode}/"
            if [ "{maps}" = "1" ] && [ -d "{war}/WEB-INF/deploy/ode/symbolMaps" ]; then
              cp -a "{war}/WEB-INF/deploy/ode/symbolMaps/." "{ode}/"
            fi
        """.format(ode = ode.path, war = war.path, maps = "1" if source_maps else "0"),
        inputs = [war],
        outputs = [ode],
        mnemonic = "StageReleaseOde",
    )
    return [DefaultInfo(files = depset([ode]))]

ya_client_release = rule(
    implementation = _ya_client_release_impl,
    attrs = {
        "compiler": attr.label(executable = True, cfg = "exec", mandatory = True),
        "srcs": attr.label_list(allow_files = True),
        "_local_services": attr.label(default = "//appinventor:local_services"),
        "_locale": attr.label(default = "//appinventor:locale"),
        "_source_maps": attr.label(default = "//appinventor:source_maps"),
        "_workers": attr.label(default = "//appinventor:gwt_local_workers"),
    },
)
