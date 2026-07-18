#! /bin/bash

set -euo pipefail;


SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
readonly SCRIPT_DIR;

if [[ "$SCRIPT_DIR" != "$PWD" ]]; then
  echo "script must be invoked from $SCRIPT_DIR";
  exit 1;
fi

# ==================================================================================

readonly BASH_UTILS_COMMIT_HASH="commit_hash";
readonly BASH_UTILS_F_NAME="bash_utils_v1_$BASH_UTILS_COMMIT_HASH.sh";
BASH_UTILS_ABS_PATH="$( realpath "$BASH_UTILS_F_NAME" )"
readonly BASH_UTILS_ABS_PATH;

assertUtilsScriptChecksum() {
  local -r contentsHash="$1";

  local expectedUtilsFileHash;
  expectedUtilsFileHash="$(
    printf "file_contents_hash";
  )";
  readonly expectedUtilsFileHash;

  if [[ "$contentsHash" == "$expectedUtilsFileHash" ]]; then return; fi;

  printf "\n\n\n%s\n\n\n" "<nanoid> | utilsFileHash is incorrect";
  exit 1;
}


_1() {
  if [[ -f "$BASH_UTILS_ABS_PATH" ]]; then return; fi;


  local utilsFileContents;
  utilsFileContents="$(
    curl "https://raw.githubusercontent.com/illiaWebDev/bash-utils-v1/$BASH_UTILS_COMMIT_HASH/utils.sh"
  )";
  readonly utilsFileContents;

  echo "asserting utils script checksum...";
  assertUtilsScriptChecksum "$( echo "$utilsFileContents" | sha512sum | cut -d' ' -f1 )";


  echo "$utilsFileContents" > "$BASH_UTILS_ABS_PATH";
  chmod +x "$BASH_UTILS_ABS_PATH";
} && _1 && unset _1;

assertUtilsScriptChecksum "$( cat "$BASH_UTILS_ABS_PATH" | sha512sum | cut -d' ' -f1 )";

# ==================================================================================

# shellcheck disable=SC1090
source "$BASH_UTILS_ABS_PATH";

# ==================================================================================
