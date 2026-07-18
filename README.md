# bash-utils-v1


#### getMatchedOptions example
```bash
getMatchedOptionsRtrn="$( #
  declare -ra options=("optionA" "optionB" "optionAC"); #
  declare -a matchedOptions=(); #
  declare -rA getMatchedArrElementsArg=( #
    [arr]=options
    [search]="${1:-}"
    [matched]=matchedOptions
  );
  getMatchedArrElements getMatchedArrElementsArg;

  declare -rA processMatchedOptsArg=(
    [options]=options
    [matchedOptions]=matchedOptions
  );
  processMatchedOpts processMatchedOptsArg;
)";
readonly getMatchedOptionsRtrn;

if [[ "$( echo -e "$getMatchedOptionsRtrn" | wc -l )" != "1" ]]; then echo "$getMatchedOptionsRtrn"; exit 0; fi;

echo "$getMatchedOptionsRtrn ready for case...esac";
```
