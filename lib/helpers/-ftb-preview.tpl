zmodload zsh/mapfile
# {f} is $1 of the sourced file (-ftb-fzf). In a function with zsh's own options, whatever the user's ~/.zshenv
# sets. Without a row that fzf-tab wrote (an empty list, a line of the user's own reload) it ends the preview or
# binding here: the rest would run without its variables (upstream #617). /dev/null: the pages of ftb-info, for
# which the list may be empty
typeset -gA ctxt=()
typeset -ga _ftb_compcap _ftb_groups
() {
  emulate -L zsh
  local file=$1 compcap_file=__FTB_COMPCAP__ groups_file=__FTB_GROUPS__ rowmap_file=__FTB_ROWMAP__
  local bs=$'\2' nul=$'\0' gid= cap= row= rest
  _ftb_compcap=("${(@ps:\36:)mapfile[$compcap_file]}")
  _ftb_groups=("${(@f)mapfile[$groups_file]}")
  [[ -r $file ]] && row="$(<$file)"
  [[ $row == *$nul*$nul* || $file == /dev/null ]] || exit 0
  # the description
  typeset -gx desc=${${row%$nul*}#*$nul}
  # a row group-row-source showed differently: its own text, from the shown one
  if [[ -r $rowmap_file ]]; then
    local -A row_map=("${(@0)mapfile[$rowmap_file]}")
    (( $+row_map[$desc] )) && desc=$row_map[$desc]
  fi
  # the completion's entry: the one of this row's group (its id leads the row, a \b after each digit), since a
  # description can be in several groups (an alias and a command of the same name; upstream #263), else the
  # first with the description
  rest=$row
  while [[ $rest == [0-9]$'\b'* ]]; do
    gid+=$rest[1] rest=$rest[3,-1]
  done
  (( 10#0$gid )) && gid=$(( 10#$gid ))
  [[ -n $gid ]] && cap=${_ftb_compcap[(r)${(b)desc}$bs(|*$nul)group$nul$gid(|$nul*)]}
  [[ -n $cap ]] || cap=${_ftb_compcap[(r)${(b)desc}$bs*]}
  [[ -n $cap || $file == /dev/null ]] || exit 0
  # (the number of a row that shows the same as another, -ftb-mark-same, is not part of it)
  desc=${${desc//$'\xe2\x80\x8c'}//$'\xe2\x81\xa0'}
  [[ -n $cap ]] && ctxt=("${(@0)${cap#*$bs}}")
  # (empty for a row without one, not unset: NO_UNSET)
  typeset -gx group=
  (( $+ctxt[group] )) && group=$_ftb_groups[$ctxt[group]]
  # the completion context of the row (complete:-command-:, complete:git:options, ...)
  typeset -gx ftb_context=${ctxt[context]-}
  # the zsh tag the row's match was added under (commands, options, ...)
  typeset -gx ftb_tag=${ctxt[tag]-}
  # the real path, if it is a file
  (( $+ctxt[realdir] )) && typeset -gx realpath=${ctxt[realdir]}${(Q)ctxt[word]}
  # the word as completion inserts it (quoted); realpath uses it unquoted
  typeset -gx word=${ctxt[word]-}
} "${1-}"
__FTB_WORDS_DUMP__

