#! /bin/bash

set -euo pipefail;


readonly BASH_COLOR_NC='\033[0m';
readonly BASH_COLOR_RED='\033[0;31m';
readonly BASH_COLOR_GREEN='\033[0;32m';
readonly BAHS_COLOR_YELLOW='\033[1;33m';

function log() {
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  local -r color="${1:?$FUNCNAME requires first string parameter for color}";
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  local -r msg="${2:?$FUNCNAME requires second string parameter for message}";
  echo -e "${color}${msg}${BASH_COLOR_NC}";
}

function logErr() {
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  log "$BASH_COLOR_RED" "Error: ${1:?$FUNCNAME requires one string parameter}" >&2;
}

function logErrAndExit() {
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  logErr "${1:?$FUNCNAME requires one string parameter}";
  exit 1;
}

function logGreen() {
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  log "$BASH_COLOR_GREEN" "${1:?$FUNCNAME requires one string parameter}";
}

function logYellow() {
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  log "$BAHS_COLOR_YELLOW" "${1:?$FUNCNAME requires one string parameter}";
}

# ==================================================================================

function readEnvFileIntoString() {
  local -r prop="envFileAbsPath";
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  local -r errPrefix="function $FUNCNAME |";

  local -n __arg=${1:?$errPrefix exactly one associative array argument is expected};
  local -r envFileAbsPath="${__arg[$prop]:?$errPrefix arg.$prop is required}";

  if [[ ! -f "$envFileAbsPath" ]]; then
    logErrAndExit "bash-utils-v1:pLvbgoHovm | env file $envFileAbsPath does not exist";
  fi

  # read only lines that don't start with hashtags with any number of leading whitespaces
  local -r envFileContents=$(cat "$envFileAbsPath" | grep -v "^\s*#");
  readarray -t __lines <<<"$envFileContents";

  # concat all env var lines into a single string
  local rtrn="";
  local line="";
  for line in "${__lines[@]}"
  do
    rtrn+="$line ";
  done

  readonly rtrn;

  # remove last character (trailing space)
  echo "${rtrn::-1}";
}

# ==================================================================================

function printArrayAsUl() {
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  local -n __arrInPrintArrayAsUl="${1:?function $FUNCNAME expects exactly one \"indexed array of strings\" argument}";

  for el in "${__arrInPrintArrayAsUl[@]}"; do
    echo "- $el";
  done
}

function printPossibleOptions() {
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  local -n __arrInPrintPossibleOptions="${1:?function $FUNCNAME expects exactly one \"indexed array of strings\" argument}";

  echo "Possible options:";
  printArrayAsUl __arrInPrintPossibleOptions;
}

# ==================================================================================

function getMatchedArrElements() {
  local -r arrProp="arr";
  local -r searchProp="search";
  local -r matchedProp="matched";
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  local -r errPrefix="function $FUNCNAME |";

  local -nr __argInGetMatchedArrEls="${1:?$errPrefix expects exactly one associative array arg}";
  local -nr __optionsInGetMatchedArrEls="${__argInGetMatchedArrEls[$arrProp]:?$errPrefix arg.$arrProp must be an indexed array}";


  local -r searchRaw="${__argInGetMatchedArrEls[$searchProp]}";
  if [[ "$searchRaw" == "" ]]; then return; fi;

  local -r search="${searchRaw:?$errPrefix arg.$searchProp must be a string}";
  local -n __matched="${__argInGetMatchedArrEls[$matchedProp]:?$errPrefix arg.$matchedProp must be a mutable indexed array}";

  # ==================================================================================

  local option="";
  for option in "${__optionsInGetMatchedArrEls[@]}"; do
    if [[ "$( echo "$option" | grep -i "$search" )" != "" ]]; then
      __matched+=("$option");
    fi
  done
}

function processMatchedOpts() {
  local -r optionsProp="options";
  local -r matchedOptionsProp="matchedOptions";
  # shellcheck disable=SC2128 # false-positive, FUNCNAME is not an array
  local -r errPrefix="function $FUNCNAME |";

  local -nr __argInProcMatchOpts="${1:?$errPrefix expects exactly one associative array arg}";
  # shellcheck disable=SC1007
  local -nr __optionsInProcMatchOpts="${__argInProcMatchOpts[$optionsProp]:?$errPrefix arg.$optionsProp must be an indexed array}";
  local -nr __matchedOptionsInProcMatchOpts="${__argInProcMatchOpts[$matchedOptionsProp]:?$errPrefix arg.$matchedOptionsProp must be an indexed array}";

  local -r matchedOptionsLength="${#__matchedOptionsInProcMatchOpts[@]}";

  if [[ "$matchedOptionsLength" == "0" ]]; then printPossibleOptions __optionsInProcMatchOpts; return; fi;
  if [[ "$matchedOptionsLength" != "1" ]]; then printPossibleOptions __matchedOptionsInProcMatchOpts; return; fi;

  echo "${__matchedOptionsInProcMatchOpts[0]}";
}

# ==================================================================================
