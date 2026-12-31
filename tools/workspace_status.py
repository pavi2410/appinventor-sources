#!/usr/bin/env python3
"""Emit Bazel workspace status keys for GitBuildId stamping."""

import subprocess
import sys
from datetime import datetime

_MONTHS = (
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
)


def _git(args):
    try:
        out = subprocess.check_output(
            ["git"] + args,
            stderr=subprocess.DEVNULL,
        )
    except (OSError, subprocess.CalledProcessError):
        return ""
    return out.decode("utf-8").strip()


def _version():
    raw = _git(["describe", "--dirty"])
    if not raw:
        return "unknown"
    # GitBuildId.getVersion() rejects any string that contains a space.
    value = "".join(raw.split())
    return value or "unknown"


def _fingerprint():
    raw = _git(["rev-parse", "HEAD"])
    return raw or "unknown"


def _build_date():
    # Ant <tstamp/> TODAY uses local time and SimpleDateFormat("MMMM d yyyy", Locale.US).
    now = datetime.now()
    return "%s %d %d" % (_MONTHS[now.month - 1], now.day, now.year)


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", newline="\n")
    sys.stdout.write("STABLE_GIT_BUILD_VERSION %s\n" % _version())
    sys.stdout.write("STABLE_GIT_BUILD_FINGERPRINT %s\n" % _fingerprint())
    sys.stdout.write("BUILD_DATE %s\n" % _build_date())


if __name__ == "__main__":
    main()
