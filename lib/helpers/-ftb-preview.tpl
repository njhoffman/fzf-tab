zmodload zsh/mapfile
local -a _ftb_compcap=("${(@f)mapfile[__FTB_COMPCAP__]}")
local -a _ftb_groups=("${(@f)mapfile[__FTB_GROUPS__]}")
local bs=$'\2'

# get description
# NOTE: keep {f} unquoted here so -ftb-fzf can rewrite it to $1 for {_FTB_INIT_}.
# Quoting it (e.g. '{f}') would turn rewritten '$1' into a literal string.
local _ftb_cur_file={f}
local _ftb_row="$(<$_ftb_cur_file)"
export desc=${${_ftb_row%$'\0'*}#*$'\0'}
# a row group-row-source showed differently: its own text, from the shown one
if [[ -r __FTB_ROWMAP__ ]]; then
  local -A _ftb_row_map=("${(@0)mapfile[__FTB_ROWMAP__]}")
  (( $+_ftb_row_map[$desc] )) && desc=$_ftb_row_map[$desc]
fi
# get ctxt for current completion: the entry of this row's group (its id leads
# the row, a \b after each digit), since a description can be in several groups (an alias and a
# command of the same name; upstream #263), else the first with the description
# (a NUL in a subscript pattern only matches through a parameter, not as $'\0')
local _ftb_gid= _ftb_cap= _ftb_nul=$'\0' _ftb_rest=$_ftb_row
while [[ $_ftb_rest == [0-9]$'\b'* ]]; do
  _ftb_gid+=$_ftb_rest[1] _ftb_rest=$_ftb_rest[3,-1]
done
(( 10#0$_ftb_gid )) && _ftb_gid=$(( 10#$_ftb_gid ))
[[ -n $_ftb_gid ]] &&
  _ftb_cap=${_ftb_compcap[(r)${(b)desc}$bs(|*$_ftb_nul)group$_ftb_nul$_ftb_gid(|$_ftb_nul*)]}
[[ -n $_ftb_cap ]] || _ftb_cap=${_ftb_compcap[(r)${(b)desc}$bs*]}
# (the number of a row that shows the same as another, -ftb-mark-same, is not part of it)
desc=${${desc//$'\xe2\x80\x8c'}//$'\xe2\x81\xa0'}
# none (a row fzf-tab did not write) leaves ctxt empty, not an odd list
# (upstream #336's "bad set of key/value pairs")
local -A ctxt=()
[[ -n $_ftb_cap ]] && ctxt=("${(@0)${_ftb_cap#*$bs}}")
# get group
if (( $+ctxt[group] )); then
  export group=$_ftb_groups[$ctxt[group]]
fi
# the completion context of the row (complete:-command-:, complete:git:options, ...)
export ftb_context=$ctxt[context]
# the zsh tag the row's match was added under (commands, options, ...)
export ftb_tag=${ctxt[tag]-}
# get original word
export word=${(Q)ctxt[word]}
# get real path if it is file
if (( $+ctxt[realdir] )); then
  export realpath=${ctxt[realdir]}$word
fi
# the word as completion inserts it (quoted); realpath above uses it unquoted
export word=$ctxt[word]
__FTB_WORDS_DUMP__

