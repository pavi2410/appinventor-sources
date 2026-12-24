"""macOS-only xcodebuild wrappers for Ant iOS targets that still need CocoaPods."""

load("@rules_shell//shell:sh_test.bzl", "sh_test")

_MACOS = ["@platforms//os:macos"]

def xcodebuild_stamp(name, scheme, sdk, action = "build", destination = None, extra_args = None, testonly = False):
    args = [
        "-sdk",
        sdk,
        "-scheme",
        scheme,
        "-workspace",
        "AppInventor.xcworkspace",
    ]
    if destination:
        args += ["-destination", destination]
    if extra_args:
        args += extra_args
    args.append(action)

    native.genrule(
        name = name,
        srcs = [
            "//appinventor:AppInventor.xcworkspace/contents.xcworkspacedata",
            "//appinventor:Podfile",
            "//appinventor:Podfile.lock",
        ],
        outs = [name + ".stamp"],
        cmd = """
set -euo pipefail
ROOT="$$PWD"
# Bazel execroot keeps the workspace layout under the repo root.
cd "$$ROOT/appinventor"
xcodebuild {args}
echo ok > "$$ROOT/$@"
""".format(args = " ".join(['"%s"' % a if " " in a else a for a in args])),
        local = True,
        tags = [
            "manual",
            "no-sandbox",
            "no-remote",
        ],
        target_compatible_with = _MACOS,
        testonly = testonly,
    )

def xcodebuild_test(name, scheme, destination):
    sh_test(
        name = name,
        srcs = ["//appinventor:ios_test.sh"],
        data = [
            "//appinventor:AppInventor.xcworkspace/contents.xcworkspacedata",
            "//appinventor:Podfile",
        ],
        args = [scheme, destination],
        local = True,
        tags = [
            "manual",
            "no-sandbox",
            "no-remote",
        ],
        target_compatible_with = _MACOS,
        timeout = "long",
    )
