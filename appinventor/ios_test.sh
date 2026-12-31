#!/bin/bash
set -euo pipefail
SCHEME="$1"
shift
DEST="$*"

find_appinventor() {
  local cand real
  for cand in \
    "${BUILD_WORKSPACE_DIRECTORY:-}/appinventor/AppInventor.xcworkspace/contents.xcworkspacedata" \
    "${TEST_SRCDIR:-}/_main/appinventor/AppInventor.xcworkspace/contents.xcworkspacedata" \
    "${TEST_SRCDIR:-}/appinventor/AppInventor.xcworkspace/contents.xcworkspacedata" \
    "$PWD/appinventor/AppInventor.xcworkspace/contents.xcworkspacedata" \
    "$PWD/AppInventor.xcworkspace/contents.xcworkspacedata"
  do
    if [[ -f "$cand" ]]; then
      real="$(python3 -c "import os,sys; print(os.path.realpath(sys.argv[1]))" "$cand")"
      echo "$(dirname "$(dirname "$real")")"
      return 0
    fi
  done
  echo "Unable to locate AppInventor.xcworkspace" >&2
  return 1
}

APPINV="$(find_appinventor)"
cd "$APPINV"
xcodebuild -sdk iphonesimulator -scheme "$SCHEME" -workspace AppInventor.xcworkspace \
  -destination "$DEST" test
