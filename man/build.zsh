#!/usr/bin/env zsh

# man/build.zsh: writes fzf-tab(7) to stdout, from fzf-tab.7.in and data/zstyles.tsv (`just man`).
#
# The .in file is the page's own man source, with these lines:
#   @NAME        zstyle NAME's entry (kind, values, default and summary from zstyles.tsv); the text
#                after it, up to the next entry, adds to it
#   @@CODE ... @@  an example, as it is
# In its text `...` is bold, as names are. It fails when a style has no entry, or more than one.

emulate -L zsh -o extended_glob -o no_unset
local dir=${0:A:h} line name kind values default summary origin REPLY
local -A row
local -a seen=() col

esc() { REPLY=${${1//\\/\\e}//-/\\-}; [[ $REPLY == [.\']* ]] && REPLY="\\&$REPLY"; return 0 }
text() { # text LINE: escaped, `...` in bold
  local s=$1 out= part tick='`'
  local -i bold=0
  for part in "${(@ps:$tick:)s}"; do
    esc "$part"
    (( bold )) && out+="\\fB${REPLY}\\fR" || out+=$REPLY
    bold=$(( ! bold ))
  done
  REPLY=$out
}

while IFS= read -r line; do
  [[ $line == \#* ]] && continue
  row[${line%%$'\t'*}]=$line
done < $dir/../data/zstyles.tsv

local -i code=0
print -r -- ".\\\" Written by man/build.zsh from man/fzf-tab.7.in and data/zstyles.tsv: edit those, then run just man"
while IFS= read -r line; do
  if (( code )); then
    [[ $line == @@ ]] && { code=0; print -r -- $'.EE\n.RE'; continue }
    esc "$line"; print -r -- $REPLY
  elif [[ $line == @@CODE ]]; then
    code=1; print -r -- $'.PP\n.RS 4\n.EX'
  elif [[ $line == @[a-z]* ]]; then
    name=${line#@}
    (( ${+row[$name]} )) || { print -ru2 -- "man/build.zsh: $name is not in zstyles.tsv"; exit 1 }
    (( ${seen[(Ie)$name]} )) && { print -ru2 -- "man/build.zsh: $name has two entries"; exit 1 }
    seen+=($name)
    col=("${(@ps:\t:)row[$name]}")
    kind=$col[2] values=$col[3] default=$col[4] summary=$col[5] origin=$col[6]
    case $kind in
      one)     kind="one of ${values// /, }" ;;
      any)     kind="any of ${values// /, }" ;;
      bool)    kind="yes or no" ;;
      numbers) kind="$values numbers" ;;
      number)  kind="a number" ;;
      key)     kind="a key" ;;
      keys)    kind="keys" ;;
      style)   kind="a style" ;;
      styles)  kind="styles, one per group" ;;
      map)     kind="pairs" ;;
      list)    kind="words" ;;
      command) kind="shell code" ;;
      path)    kind="a file" ;;
    esac
    [[ $default == - ]] || kind+="; default: $default"
    [[ $origin == fork ]] && kind+="; fork"
    esc $kind; kind=$REPLY; esc $name
    print -r -- ".TP"$'\n'"\\fB$REPLY\\fR \\fR($kind)"
    # (a sentence, but fzf keeps its small letter)
    [[ $summary == fzf* ]] || summary=${(U)summary[1]}${summary[2,-1]}
    esc "$summary."; print -r -- $REPLY
  elif [[ $line == .* || -z $line ]]; then
    # (a blank line in man source is a stray paragraph)
    [[ -n $line ]] && { text "${line#.}"; print -r -- .$REPLY }
  else
    text "$line"; print -r -- $REPLY
  fi
done < $dir/fzf-tab.7.in

local -a missing=(${${(ok)row}:|seen})
(( $#missing )) && { print -ru2 -- "man/build.zsh: no entry in fzf-tab.7.in: $missing"; exit 1 }
exit 0
