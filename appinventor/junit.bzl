"""JUnit helpers matching Ant's ai.dojunit JVM flags."""

load("@rules_java//java:defs.bzl", "java_test")

JVM_OPENS = [
    "--add-opens=java.base/java.lang=ALL-UNNAMED",
    "--add-opens=java.base/java.lang.reflect=ALL-UNNAMED",
    "--add-opens=java.base/java.io=ALL-UNNAMED",
    "--add-opens=java.base/java.util=ALL-UNNAMED",
    "--add-opens=java.base/sun.nio.ch=ALL-UNNAMED",
    "--add-opens=java.base/java.net=ALL-UNNAMED",
    "-Djava.awt.headless=true",
]

def test_class_from_src(src):
    path = src
    if "/tests/" in path:
        path = path.split("/tests/", 1)[1]
    elif path.startswith("tests/"):
        path = path[len("tests/"):]
    if path.endswith(".java"):
        path = path[:-5]
    return path.replace("/", ".")

def junit_tests(
        srcs,
        deps,
        data = [],
        size = "medium",
        jvm_flags = [],
        tags = [],
        runtime_deps = [],
        **kwargs):
    for src in srcs:
        java_test(
            name = src.split("/")[-1][:-5],
            srcs = [src],
            test_class = test_class_from_src(src),
            size = size,
            deps = deps,
            data = data,
            jvm_flags = JVM_OPENS + jvm_flags,
            tags = tags,
            runtime_deps = runtime_deps,
            **kwargs
        )
