# temporarily change options
'builtin' 'local' '-a' '_ftb_opts'
[[ ! -o 'aliases'         ]] || _ftb_opts+=('aliases')
[[ ! -o 'sh_glob'         ]] || _ftb_opts+=('sh_glob')
[[ ! -o 'no_brace_expand' ]] || _ftb_opts+=('no_brace_expand')
'builtin' 'setopt' 'no_aliases' 'no_sh_glob' 'brace_expand'

# disable aliases
typeset _ftb_aliases="$(builtin alias -Lm '[^+]*')"
builtin unalias -m '[^+]*'

# thanks Valodim/zsh-capture-completion
-ftb-compadd() {
  # (with the user's options otherwise: with posix_strings $'\0' would be empty)
  setopt localoptions no_posix_strings
  # parse all options
  local -A apre hpre dscrs _oad _mesg
  local -a isfile _opts __ expl _order _unsorted fpre
  zparseopts -a _opts P:=apre p:=hpre d:=dscrs X+:=expl O:=_oad A:=_oad D:=_oad f=isfile \
             i: S: s: I: x:=_mesg r: R: W+:=fpre F: M+: E: q e Q n U C \
             J:=__ V:=_unsorted a=__ l=__ k=__ o::=_order 1=__ 2=__

  # store $curcontext for further usage
  _ftb_curcontext=${curcontext#:}

  # just delegate and leave if any of -O, -A or -D are given or fzf-tab is not enabled
  # or fzf-tab is disabled in the current context
  if (( $#_oad != 0 || ! IN_FZF_TAB )); then
    builtin compadd "$@"
    return
  fi
  if { -ftb-zstyle -m disabled-on "any" } \
    || { -ftb-zstyle -m disabled-on "files" && [[ -n $isfile ]] }; then
    # prefix-mode word: zsh is to insert these itself, and needs the whole word for that. Nothing is added,
    # and -ftb-complete completes again without the mode
    (( ${word_mode:-0} )) && { word_mode=-1; return 1 }
    builtin compadd "$@"
    return
  fi

  # store matches in $__hits and descriptions in $__dscr
  local -a __hits __dscr
  if (( $#dscrs == 1 )); then
    __dscr=( "${(@P)${(v)dscrs}}" )
  fi
  # Inside a word that is a command line of its own (compset -q: sh -c "ls fi") the words as they are: -A would
  # quote them for every level around it, and _fzf-tab-apply lets zsh do that (upstream PR #615)
  local _ftb_capture=-A
  (( ${#compstate[all_quotes]} > 1 )) && _ftb_capture=-O
  builtin compadd $_ftb_capture __hits -D __dscr "$@"
  local ret=$?
  if (( $#__hits == 0 )); then
    if is-at-least 5.9 && (( $#_mesg != 0 )); then
      # _mesg is associative (zparseopts x:=_mesg): the message is its -x
      # value, quoted, or a message with spaces adds its words as matches
      builtin compadd -x "${_mesg[-x]}"
    fi
    return $ret
  fi

  # only store the fist `-X`
  # (one line: the header and the preview's list of groups are read by lines)
  expl=${expl[2]//$'\n'/ }

  # keep order of group description
  [[ -n $expl ]] && _ftb_groups+=$expl
  # and the order it is to be listed in: -V and -o nosort keep the completer's, -o match,numeric,reverse say how to
  # sort (_description's -o has the sort style for the tag). (A blank for no group: no key is empty)
  (( $#_unsorted )) && _order=(-onosort)
  # (files, with setopt numericglobsort: as numbers, as zsh lists them)
  [[ -n $isfile && $options[numericglobsort] == on && ${(j::)_order} != *(nosort|numeric)* ]] && _order+=(-onumeric)
  (( $#_order )) && _ftb_group_order+=("${expl:- }" "${${(j::)_order}#-o}")

  # store these values in _ftb_compcap
  local -a _ftb_compcap_keys=(apre hpre PREFIX SUFFIX IPREFIX ISUFFIX)
  local key expanded __tmp_value=$'<\0>' # placeholder
  
  # Shadow PREFIX locally so we can modify it for fzf-tab capture
  # without permanently affecting the shell state for the final compadd.
  local PREFIX="$PREFIX"
  local PREFIX_ORIG="$PREFIX"

  # Sanitize PREFIX locally before capture.
  # We restrict this to approximate/correct contexts to avoid false positives.
  # _approximate injects internal glob flags like (#a1) into PREFIX.
  # Check "14.8.5 Approximate Matching" in Zsh docs (https://zsh.sourceforge.io/Doc/Release/Expansion.html).
  if [[ $_ftb_curcontext == (*approximate*|*correct*) ]]; then
    # 1. Strip (#a1) from start
    PREFIX=${PREFIX/#\(\#a[0-9]##\)/}
    # 2. Strip (#a1) after leading tilde (e.g. ~(#a1)/foo -> ~/foo)
    PREFIX=${PREFIX/#\~\(\#a[0-9]##\)/~}

    # If the prefix changed, we know this was a fuzzy match for which we stripped the glob.
    if [[ $PREFIX_ORIG != $PREFIX ]]; then
      # The sanitized prefix (e.g. "docn") won't strictly match the result (e.g. "docker"). 
      # We must force -U (Unmatched) into fzf-tab's capture options so that *later*,
      # when fzf-tab tries to insert the result, it uses -U to bypass checks.
      # This aligns with standard Zsh behavior for complex completers (and how _approximate
      # itself handles the 'original' group) to bypass strict prefix validation.
      if [[ ${_opts[(I)-U]} -eq 0 ]]; then
        _opts+=(-U)
      fi
    fi
  fi

  # _match, or glob_complete: the typed word is a pattern (*tab), which the match does not start with (upstream #155)
  if [[ -n $compstate[pattern_match] && $PREFIX$SUFFIX == *[\*\?\[\(\<]* ]] && (( ! ${_opts[(I)-U]} )); then
    _opts+=(-U)
  fi

  for key in $_ftb_compcap_keys; do
    # (P)key fetches the value of the variable named by $key.
    # Since we declared 'local PREFIX' above, this fetches the sanitized version of PREFIX.
    expanded=${(P)key}
    if [[ -n $expanded ]]; then
      __tmp_value+=$'\0'$key$'\0'$expanded
    fi
  done

  # Restore original fuzzy prefix so the `builtin compadd` below succeeds.
  # (Standard compadd needs the fuzzy glob to validate the candidates).
  PREFIX="$PREFIX_ORIG"

  # the command line around such a word, once for all its matches: they hold its number
  if [[ $_ftb_capture == -O ]]; then
    local _ftb_split=$compstate[all_quotes]$'\0'$QIPREFIX$'\0'$QISUFFIX
    _ftb_splits+=$_ftb_split
    __tmp_value+=$'\0split\0'$_ftb_splits[(ie)$_ftb_split]
  fi

  # the zsh tag they were added under ($ftb_tag: commands, options, files, values, ...), which
  # tells a subcommand from a switch or a value without reading the group's name.
  # (before the group: a tag named group would else be taken for its key)
  [[ -n ${curtag-} ]] && __tmp_value+=$'\0tag\0'$curtag
  if [[ -n $expl ]]; then
    # store group index
    __tmp_value+=$'\0group\0'$_ftb_groups[(ie)$expl]
  fi
  # the completion context these matches were added in, for the preview
  # ($ftb_context): complete:-command-: at the command word, complete:git:argument-1,
  # complete:git:options, ...
  __tmp_value+=$'\0context\0'$_ftb_curcontext
  if [[ -n $isfile ]]; then
    # where compadd looks for the files: under the first -W (empty too), else under -p. Not IPREFIX, which can
    # hold more than a path (dd's if=; upstream PR #619)
    local _ftb_dir=${fpre[2]-${(Q)hpre[-p]-}}
    # (a ~ or ~user in front, by a completer that gives no -W)
    [[ $_ftb_dir == \~* ]] && _ftb_dir=${~${_ftb_dir%%/*}}${_ftb_dir#${_ftb_dir%%/*}}
    __tmp_value+=$'\0realdir\0'$_ftb_dir
  fi
  (( $#fpre )) && _opts+=("${(@)fpre[1,2]}")
  _opts+=("${(@kv)apre}" "${(@kv)hpre}" $isfile)
  __tmp_value+=$'\0args\0'${(pj:\1:)_opts}

  # Strip carapace double-backslash quoting when original compadd used -Q
  # (upstream PR #584), before either path below stores the words: the C
  # module's fzf-tab-compcap-generate never runs the zsh loop. Not file words
  # (-f): _path_files adds them already quoted (-Qf), a\\b for a file a\b
  (( ${_opts[(I)-Q]} )) && [[ -z $isfile ]] && __hits=("${(@)__hits//\\\\/\\}")
  # an empty description shows the word and a description's newlines go, as the zsh loop below
  # makes them; done here so the C module (upstream's, which keeps both) builds the same rows
  # (vectorized: a loop over the indices is quadratic on a list of thousands)
  # and its color codes and control characters: fzf prints a picked row without them, which then is not found, and
  # \2 and \0 part an entry's fields (a tab stays). A word shown as it is, not quoted, can have some too
  () {
    # (joined, and by bytes: a row at a time was several times slower)
    setopt localoptions extendedglob no_ksh_arrays no_multibyte
    local ctl=$'\x01-\x08\x0b-\x1f\x7f\0' all
    (( $#__dscr )) && all=${(j::)__dscr} || all=${(j::)__hits}
    [[ $all == [^${~ctl}]# ]] && return 0
    (( $#__dscr )) || __dscr=("${(@)__hits}")
    __dscr=("${(@)__dscr//$'\e'\[[0-9;:]#m}")
    __dscr=("${(@)__dscr//[${~ctl}]}")
  }
  if (( $#__dscr )); then
    __dscr=("${(@)__dscr//$'\n'}")
    if (( $#__dscr < $#__hits || ${__dscr[(I)]} )); then
      local -i k n=$#__hits
      local -a filled=()
      for (( k = 1; k <= n; k++ )); do filled+=("${__dscr[k]:-$__hits[k]}"); done
      __dscr=("${filled[@]}")
    fi
  fi
  if (( $+builtins[fzf-tab-compcap-generate] )); then
    fzf-tab-compcap-generate __hits __dscr __tmp_value
  else
    # dscr - the string to show to users
    # word - the string to be inserted
    local dscr word i
    for i in {1..$#__hits}; do
      word=$__hits[i] dscr=$__dscr[i]
      if [[ -n $dscr ]]; then
        dscr=${dscr//$'\n'}
      elif [[ -n $word ]]; then
        dscr=$word
      fi
      _ftb_compcap+=$dscr$'\2'$__tmp_value$'\0word\0'$word
    done
  fi

  # tell zsh that the match is successful
  builtin compadd "$@"
}

# -ftb-insertion ENTRY: what an entry of _ftb_compcap puts in the line, in REPLY: its word with what compadd was
# given to go around it. Two entries with the same one are the same pick (upstream PR #624)
-ftb-insertion() {
  setopt localoptions no_ksh_arrays
  local -A v=("${(@0)${1#*$'\2'}}")
  local -a args=("${(@ps:\1:)v[args]-}")
  local -A affix=()
  set -- "${args[@]}"
  zparseopts -A affix -E i: I: s: S: P: p: U Q q e f n C r: R: W: F: M+:
  REPLY="${v[IPREFIX]-}"$'\0'"${affix[-i]-}${affix[-P]-}${affix[-p]-}"$'\0'"${v[word]-}"
  REPLY+=$'\0'"${affix[-s]-}"$'\0'"${+affix[-S]}${affix[-S]-}${affix[-I]-}"$'\0'"${v[ISUFFIX]-}"
}

-ftb-zstyle() {
  zstyle $1 ":fzf-tab:$_ftb_curcontext" ${@:2}
}

# -ftb-unambiguous-safe: whether zsh's compstate[unambiguous] can be inserted
# without showing the picker. Zsh computes it over matcher alignments, so with
# the matchers people use it is not always a string any candidate starts with.
# Upstream's PRs #597, #576 and #600 each guard one case in the fast path; they
# are combined here (they patch the same lines):
# - #597: the typed word is already longer than the common string (inserting
#   it would delete typed characters, `dir/` -> `dir`), or the string starts
#   no candidate's insertion form (`forgejo-actions` -> `fforgejo-actions`;
#   also carapace's doubly quoted words, `my\\ ` for `my\ file.json`);
# - #576: subsequence matchers produce a string that is not in every
#   candidate (its last path segment is checked);
# - #600: case-insensitive matchers with candidates that differ only by case
#   (`xaaa`, `Xaaa`) would insert one of them.
-ftb-unambiguous-safe() {
  emulate -L zsh -o extended_glob
  local unamb=$compstate[unambiguous] typed="$compstate[quote]$IPREFIX$PREFIX"
  # inside quotes unambiguous starts with the opening quote, which no word has
  local bare=${unamb#$compstate[quote]} tail=
  # with the cursor inside the word, what comes after it is the end of the common string, not of what the
  # matches have in one piece (it<cursor>x: item and x, for item1x; upstream PR #611)
  local -i at=${compstate[unambiguous_cursor]:-0}
  if [[ -n $SUFFIX ]] && (( at > 1 && at <= $#unamb )); then
    tail=${unamb[at,-1]} unamb=${unamb[1,at-1]}
    bare=${unamb#$compstate[quote]}
  fi
  local seg=${bare##*/} entry word full bs=$'\2'
  local -i i starts=0
  local -a kv
  [[ $typed != "$unamb"* ]] || return 1
  # (a pattern, *tab: what its matches have in common can be less than it says)
  [[ $PREFIX$SUFFIX == *((#s)|[^\\])[\*\?\[]* && -n ${_ftb_compcap[(r)*$'\0'args$'\0'(|*$'\1')-U($'\1'|$'\0')*]} ]] && return 1
  for entry in "${_ftb_compcap[@]}"; do
    # entry: dscr \2 < \0 > \0 key \0 value ... word \0 WORD: the keys are
    # at the odd indices from 3, the word is the last pair
    kv=("${(@0)${entry#*$bs}}")
    [[ ${kv[-2]} == word ]] || continue
    word=${kv[-1]}
    [[ -z $seg || $word == *"$seg"* ]] || return 1
    [[ -z $tail || $word$ISUFFIX == *"$tail" ]] || return 1
    [[ ${(L)word} == ${(L)bare} && $word != "$bare" ]] && return 1
    if (( ! starts )); then
      full=$compstate[quote]
      for (( i = 3; i < $#kv - 1; i += 2 )); do
        [[ ${kv[i]} == (IPREFIX|hpre) ]] && full+=${kv[i+1]}
      done
      [[ $full$word == "$unamb"* ]] && starts=1
    fi
  done
  (( starts ))
}

# -ftb-orig-widget: run the completion widget Tab had before fzf-tab (a copy), or, for fzf's
# fzf-completion and a word that does not end in its trigger, the builtin widget it would run
# (_ftb_direct_widget, made by enable-fzf-tab)
-ftb-orig-widget() {
  if (( $+_ftb_direct_widget )) && [[ $LBUFFER != *"${FZF_COMPLETION_TRIGGER-**}" ]]; then
    zle $_ftb_direct_widget
  else
    zle .fzf-tab-orig-$_ftb_orig_widget
  fi
}

# -ftb-query-hits QUERY: whether a row has QUERY's characters in order, as fzf finds them (in any case, unless one
# is upper case)
-ftb-query-hits() {
  emulate -L zsh -o extended_glob
  local pat
  local -a chars=("${(@s::)1}")
  pat="*${(j:*:)${(@b)chars}}*"
  [[ $1 == *[[:upper:]]* ]] || pat="(#i)$pat"
  local -a texts=("${(@)_ftb_compcap%%$'\2'*}")
  [[ -n ${texts[(r)${~pat}]} ]]
}

-ftb-complete() {
  setopt localoptions no_posix_strings # (for $'\0')
  local -Ua _ftb_groups
  # the groups the header leaves out (show-group brief or none), by index
  local -a _ftb_hidden_groups
  # each group's order, by its header, where compadd was given one (-ftb-complist-sort)
  local -A _ftb_group_order
  local choice choices _ftb_curcontext print_query accept_line prefix_mode_key bs=$'\2' nul=$'\0'
  local -a _ftb_complist
  local -a continuous_triggers back_triggers
  local ret=0

  # list-cache FUNCTION: `FUNCTION get` can load a list saved before (-ftb-list-load) and return 0, and
  # nothing is completed; else, once the list is built, `FUNCTION put` can save it (-ftb-list-save)
  local _ftb_list_cache
  local -i _ftb_list_cached=0
  zstyle -s ':fzf-tab:' list-cache _ftb_list_cache
  [[ -n $_ftb_list_cache ]] && (( ! $+functions[$_ftb_list_cache] )) && _ftb_list_cache=
  # (not for a widget that is not fzf-tab's, list-choices and the like: zsh's own completion)
  (( IN_FZF_TAB )) && [[ -z $_ftb_mode ]] || _ftb_list_cache=
  [[ -n $_ftb_list_cache ]] && $_ftb_list_cache get && _ftb_list_cached=1

  # prefix-mode word: the word being typed is the query, and the line without it is completed. Looked up before the
  # completers run, so with the command alone (:fzf-tab:complete:git:); not for a command's name (all of them)
  # (PREFIX and words are set here: zsh puts them back when a function that changed them returns)
  local prefix_mode= saved_prefix=$PREFIX saved_word=${words[CURRENT]-}
  local saved_insert=${compstate[insert]-} saved_list=${compstate[list]-}
  local -i word_mode=0 line_parts=0
  # (a cached list has its own)
  (( _ftb_list_cached )) || { [[ $compstate[context] == command ]] && _ftb_curcontext="complete:${words[1]:t}:" || _ftb_curcontext="complete:-$compstate[context]-:" }
  if (( IN_FZF_TAB )); then
    (( $+functions[-ftb-line-parts] )) || autoload -Uz -- -ftb-line-parts
    # (disabled-on for one argument only shows in compadd, see there)
    -ftb-zstyle -m disabled-on any || -ftb-zstyle -s prefix-mode prefix_mode
    [[ -n $_ftb_mode ]] && prefix_mode=$_ftb_mode
    [[ $prefix_mode == word || -n $_ftb_edit ]] && line_parts=1 && -ftb-line-parts
  fi
  if [[ $prefix_mode == word && -n $_ftb_line_rest && -z $SUFFIX && $PREFIX != "$_ftb_line_keep" ]] &&
     [[ $compstate[context] != command || $CURRENT -gt 1 ]] && (( ! _ftb_list_cached )); then
    word_mode=1
    [[ $saved_word == *"$PREFIX" ]] && words[CURRENT]=${saved_word[1,$#saved_word-$#PREFIX]}$_ftb_line_keep
    PREFIX=$_ftb_line_keep
  fi
  # (the command as the completers saw it)
  (( IN_FZF_TAB )) && _ftb_line_from=$_ftb_line_cmd
  (( word_mode )) && _ftb_line_from=${_ftb_line_cmd[1,$#_ftb_line_cmd-$#saved_prefix]}$_ftb_line_keep

  if (( ! _ftb_list_cached )); then
  # must run with user options; don't move `emulate -L zsh` above this line
  (( $+builtins[fzf-tab-compcap-generate] )) && fzf-tab-compcap-generate -i
  # Work around zsh's non-reentrant static pattern buffer.  SIGCHLD can refresh
  # ZLE while a completer is matching a parameter pattern; prompt expansion
  # during that refresh can overwrite the active pattern.
  () {
    setopt localoptions no_monitor no_notify
    COLUMNS=500 _ftb__main_complete "$@"
  } "$@" || ret=$?
  (( $+builtins[fzf-tab-compcap-generate] )) && fzf-tab-compcap-generate -o
  # word mode where disabled-on was met, or no match has what was typed (stacked switches, tar -xz: what may
  # follow them is offered for the whole word only): the whole word after all
  local -i again=0 first_ret=$ret
  local -a first_compcap first_groups first_splits
  local -A first_order
  if (( word_mode < 0 )); then
    again=1
  elif (( word_mode )) && [[ -z $_ftb_mode ]] && ! -ftb-query-hits "${(Q)_ftb_line_rest}"; then
    again=2 first_compcap=("${(@)_ftb_compcap}") first_groups=("${(@)_ftb_groups}") first_splits=("${(@)_ftb_splits}")
    first_order=("${(@kv)_ftb_group_order}")
  fi
  if (( again )); then
    word_mode=0 ret=0 PREFIX=$saved_prefix words[CURRENT]=$saved_word _ftb_line_from=$_ftb_line_cmd
    _ftb_compcap=() _ftb_groups=() _ftb_group_order=() _ftb_splits=()
    # (a round without matches leaves these set for its warning, the warnings tag's format)
    compstate[insert]=$saved_insert compstate[list]=$saved_list
    (( $+builtins[fzf-tab-compcap-generate] )) && fzf-tab-compcap-generate -i
    () {
      setopt localoptions no_monitor no_notify
      COLUMNS=500 _ftb__main_complete "$@"
    } "$@" || ret=$?
    (( $+builtins[fzf-tab-compcap-generate] )) && fzf-tab-compcap-generate -o
    # (nothing either: the first list, for its query to be changed)
    if (( again == 2 && ! $#_ftb_compcap && $#first_compcap )); then
      word_mode=1 ret=$first_ret
      _ftb_compcap=("${(@)first_compcap}") _ftb_groups=("${(@)first_groups}") _ftb_splits=("${(@)first_splits}")
      _ftb_group_order=("${(@kv)first_order}")
      _ftb_line_from=${_ftb_line_cmd[1,$#_ftb_line_cmd-$#saved_prefix]}$_ftb_line_keep
    fi
  fi
  fi

  emulate -L zsh -o extended_glob

  if (( word_mode )); then
    PREFIX=$saved_prefix words[CURRENT]=$saved_word
    # one match that starts with the word: inserted, as when only its matches are completed
    local -a lone=("${(@M)_ftb_compcap:#*${nul}word${nul}(${(b)_ftb_line_rest}|${(b)${(Q)_ftb_line_rest}})[^$nul]#}")
    lone=("${(@u)lone}")
    (( $#lone == 1 )) && [[ -z $_ftb_edit$_ftb_mode ]] && _ftb_compcap=("$lone[1]") word_mode=2
  fi

  local _ftb_query _ftb_headers=() command opts
  (( _ftb_list_cached )) || _ftb_complist=()

  # An unambiguous prefix longer than what was typed: zsh inserts it and fzf does not open. Checked
  # before the list is built (upstream PR #606), which would be wasted work then: on more than one
  # match inserting more than one word, as the list's "same word" collapse leaves one row otherwise.
  # Check for 'force' in compstate[list]:
  # _approximate sets compstate[list] to "force" when showing corrections.
  # If we don't check for this, fzf-tab sees an "unambiguous" prefix and exits early,
  # which falls back to the standard Zsh menu.
  if (( ! _ftb_list_cached && ! _ftb_continue_last && ! word_mode && $#_ftb_compcap > 1 )) \
    && [[ $compstate[insert] == *"unambiguous" ]] \
    && [[ -n $compstate[unambiguous] ]] \
    && [[ "$compstate[unambiguous]" != "$QIPREFIX$IPREFIX$PREFIX$SUFFIX$ISUFFIX$QISUFFIX" ]] \
    && [[ $compstate[list] != *"force"* ]] \
    && (( ${#${(@u)${(@)_ftb_compcap##*${nul}word$nul}}} > 1 )) \
    && -ftb-unambiguous-safe; then
    compstate[list]=
    compstate[insert]=unambiguous
    _ftb_finish=1
    # show-after-unambiguous (upstream #596): then complete again, which lists the matches of the
    # longer prefix (_ftb_continue_last skips this path); Esc keeps the prefix, as zsh's own does
    if -ftb-zstyle -t show-after-unambiguous; then
      typeset -gi _ftb_continue=1 _ftb_continue_last=1
      typeset -g _ftb_continue_key=unambiguous
    fi
    return 0
  fi

  # min-candidates N: fewer matches than that are zsh's to list, and the next Tab opens fzf. Not in a round that goes
  # on from another list
  local min_candidates
  if (( ! _ftb_list_cached && ! _ftb_continue_last && ! word_mode && ! _ftb_listed_here && $#_ftb_compcap > 1 )) &&
     -ftb-zstyle -s min-candidates min_candidates && [[ $min_candidates == <-> ]] && (( $#_ftb_compcap < min_candidates )) &&
     (( ${#${(@u)${(@)_ftb_compcap##*${nul}word$nul}}} > 1 )); then
    compstate[insert]=
    compstate[list]='list force'
    _ftb_finish=1 _ftb_zsh_lists=1
    return 0
  fi

  if (( ! _ftb_list_cached )); then
  -ftb-split-switches    # split-switches: a group's switches apart from its other words
  -ftb-combine-switches  # combine-switches: `-h` and `--help` in one row
  -ftb-order-groups      # group-order: commands, options, the rest, files
  # (a shell from before this was split off does not have it yet)
  (( $+functions[-ftb-align-descriptions] )) || autoload -Uz -- -ftb-mark-same -ftb-align-descriptions
  -ftb-align-descriptions # align-descriptions: every group's descriptions in one column
  -ftb-mark-same         # words of a group with the same text: a row each
  -ftb-generate-complist # sets `_ftb_complist`
  # group-log FILE: the group names met, for a color editor (-ftb-log-groups)
  local group_log
  -ftb-zstyle -s group-log group_log && -ftb-log-groups ${~group_log}
  # desc-log FILE: the groups with rows that have no description, per command (-ftb-log-descs)
  local desc_log
  -ftb-zstyle -s desc-log desc_log && -ftb-log-descs ${~desc_log}
  [[ -n $_ftb_list_cache ]] && $_ftb_list_cache put
  fi

  # One key or several: any of them accepts the selection and completes again.
  # A space continues with the next argument (see fzf-tab-complete).
  -ftb-zstyle -a continuous-trigger continuous_triggers || continuous_triggers=(/)
  # back-trigger: keys that close the list, take the command line back one word and complete there
  -ftb-zstyle -a back-trigger back_triggers || back_triggers=()

  # a prefix that was edited: its list opens with one row too, or with none, to edit it again. And with
  # prefix-mode word a lone row the word does not start is not what was typed
  local -i rows=$#_ftb_complist
  [[ -n $_ftb_edit$_ftb_mode ]] && rows=2
  (( word_mode == 1 && rows == 1 )) && rows=2
  # show-single-after-trigger: a lone match is listed too in a round a continuous-trigger started, so a / does not go
  # through several directories at once (upstream #304). (After a space it is left alone, see below)
  local -i lone_shown=0
  if (( rows == 1 && _ftb_continue_last )) && [[ $_ftb_continue_key != (' '|back|prefix|unambiguous) ]] &&
     -ftb-zstyle -t show-single-after-trigger; then
    rows=2 lone_shown=1
  fi
  case $rows in
    0)
      # No candidates: keep the original widget's list, which holds the
      # explanations from _message and compadd -x; _fzf-tab-apply would clear
      # it when the widget returned 0 anyway (upstream #604)
      _ftb_finish=1
      return 1
      ;;
    1)
      # After a space, a lone next argument is left for the user to pick:
      # completion stops with the cursor after the space (inserting it would
      # add an argument nobody chose, and continuing could loop on commands
      # that always offer one word).
      if (( _ftb_continue_last )) && [[ $_ftb_continue_key == ' ' || $_ftb_continue_key == back ]]; then
        compstate[list]=
        compstate[insert]=
        _ftb_finish=1
        return 0
      fi
      choices=("EXPECT_KEY" "${_ftb_compcap[1]%$bs*}")
      # continue through a lone candidate, such as a directory's only entry
      if (( _ftb_continue_last )); then
        choices[1]=${_ftb_continue_key:-$continuous_triggers[1]}
      fi
      ;;
    *)
      # (prefix-edit's parts of the line: only for a list that opens with it)
      if (( ! line_parts && $+functions[-ftb-line-parts] )) && -ftb-zstyle -t prefix-edit; then
        -ftb-line-parts
        _ftb_line_from=$_ftb_line_cmd
      fi
      if [[ -n $_ftb_mode ]]; then
        _ftb_query=$_ftb_mode_query
      elif (( lone_shown )); then
        _ftb_query=
      elif (( word_mode )); then
        _ftb_query=${(Q)_ftb_line_rest}
      elif (( $#_ftb_compcap )); then
        -ftb-generate-query      # sets `_ftb_query`
      else
        _ftb_query=${(Q)_ftb_line_rest}
      fi
      -ftb-generate-header     # sets `_ftb_headers`
      -ftb-zstyle -s print-query print_query || print_query=alt-enter
      -ftb-zstyle -s accept-line accept_line
      -ftb-zstyle -s prefix-mode-key prefix_mode_key

      # fzf's version and the temporary directory are found here, in this shell, not in the $(...)
      # below, a subshell: the version stays cached for the next lists (no `fzf --version` each
      # time) and the directory's notice prints once per shell. Without a directory, the error
      # prints once and the list does not open (as -ftb-fzf failing in the subshell left it)
      -ftb-fzf-version 0
      if () { local REPLY; -ftb-tmp-dir }; then
        choices=("${(@f)"$({ (( $#_ftb_headers + $#_ftb_complist )) && builtin print -rl -- $_ftb_headers $_ftb_complist; } | -ftb-fzf)"}")
        ret=$?
      else
        choices=('') ret=1
      fi
      # choices=(query_string expect_key returned_word)

      # the prefix was edited (prefix-edit): fzf-tab-complete puts it in the line and completes again, and the list
      # opens still editing it (after prefix-edit-delay) or filtering (after enter)
      if [[ $choices[2] == ftb-prefix:(edit|filter) ]]; then
        typeset -gi _ftb_continue=1 _ftb_continue_last=1
        typeset -g _ftb_continue_key=prefix _ftb_edit=${choices[2]#*:} _ftb_edit_text=$choices[1]
        _ftb_choices=()
        compstate[list]=
        compstate[insert]=
        return 0
      fi
      # print-query's key while the prefix is edited: the edited one stays, and the list is closed
      if [[ $choices[2] == ftb-prefix:keep ]]; then
        _ftb_keep=1 _ftb_edit_text=$choices[1] _ftb_choices=()
        compstate[list]=
        compstate[insert]=
        _ftb_finish=1
        return 0
      fi
      # prefix-mode-key: the list again in the other mode, with its query
      if [[ -n $prefix_mode_key && $choices[2] == "$prefix_mode_key" ]]; then
        typeset -gi _ftb_continue=1 _ftb_continue_last=1
        typeset -g _ftb_continue_key=mode _ftb_mode_query=$choices[1]
        [[ $prefix_mode == word ]] && _ftb_mode=default || _ftb_mode=word
        _ftb_choices=()
        compstate[list]=
        compstate[insert]=
        return 0
      fi
      # (nothing to pick and no word to put a query in place of)
      if (( ! $#_ftb_compcap )) && [[ -z $choices[2] || ${back_triggers[(Ie)$choices[2]]} -eq 0 ]]; then
        compstate[list]=
        compstate[insert]=
        _ftb_finish=1
        return 1
      fi

      # Handle the "print-query" action (e.g., Alt-Enter)
      # or what the user manually typed in the fzf search bar, for which there is no match
      # among the available options
      #
      # The next block allows the user to insert the raw text typed into the fzf prompt
      # instead of selecting a generated match from the list.
      #
      # Logic:
      # 1. Restore the original completion context (PREFIX, IPREFIX, etc.) from _ftb_compcap
      #    so Zsh knows exactly which part of the command line to replace.
      # 2. Use `builtin compadd` to insert the raw query string ($choices[1]) as the match.
      # A query and a key with no selection: fzf with the key in --expect (accept-line's enter
      # among them) prints the key after a query nothing matches. The query is inserted for it too,
      # and the accept key then runs the line; a back key goes back without it, as it does
      local -i query_only=0
      # (print-query '': no such key, not Enter's empty line)
      if [[ -n $print_query && $choices[2] == $print_query ]] || [[ -n $choices[1] && $#choices == 1 ]]; then
        query_only=1
      elif [[ -n $choices[1] && -n $choices[2] && $#choices == 2 ]] &&
           (( ! ${back_triggers[(Ie)$choices[2]]} )); then
        query_only=1
        [[ -n $accept_line && $choices[2] == $accept_line ]] && typeset -gi _ftb_accept=1
      fi
      if (( query_only )); then
        local -A v=("${(@0)${_ftb_compcap[1]}}")
        # in a command line inside a word: _fzf-tab-apply puts it back around the query
        if [[ -n $v[split] && -n $choices[1] ]]; then
          _ftb_choices=("${_ftb_compcap[1]%%$bs*}") _ftb_choice_groups=() _ftb_print_query=$choices[1]
          compstate[list]=
          compstate[insert]=
          return $ret
        fi
        local -a args=("${(@ps:\1:)v[args]}")
        [[ -z $args[1] ]] && args=()  # don't pass an empty string
        IPREFIX=$v[IPREFIX] PREFIX=$v[PREFIX] SUFFIX=$v[SUFFIX] ISUFFIX=$v[ISUFFIX]
        # NOTE: should I use `-U` here?, ../f\tabcd -> ../abcd
        # The completer's words are matches already (-ftb-compadd adds them for zsh): the query
        # goes in a group of its own, the last, and is inserted by its number, not as match 1,
        # which was whichever word sorted first (alpha for a query zzz). A query zsh does not
        # take (it does not fit the word's prefix) inserts nothing
        local -i before=$compstate[nmatches]
        builtin compadd "${args[@]:--Q}" -Q -J -ftb-query- -- $choices[1]

        compstate[list]=
        compstate[insert]=
        if (( $#choices[1] > 0 && compstate[nmatches] > before )); then
            compstate[insert]=$compstate[nmatches]
            [[ $RBUFFER == ' '* ]] || ! -ftb-zstyle -T accept-suffix || compstate[insert]+=' '
        fi
        _ftb_finish=1
        return $ret
      fi
      choices[1]=()

      # (a text two groups have ends in its group's number, for _fzf-tab-apply: -ftb-mark-groups)
      local zw=$'\xe2\x80\x8b' row
      for row in "${(@)choices[2,-1]}"; do
        row=${(M)${row##*$nul}%%$zw##}
        _ftb_choice_groups+=("${${(M)${#row}:#<1->}:-}")
      done
      choices=("${(@)${(@)choices%$nul*}#*$nul}")

      unset CTXT
      ;;
  esac

  # a back key: nothing is inserted; fzf-tab-complete takes the line back a word and completes again
  if [[ -n $choices[1] ]] && (( ${back_triggers[(Ie)$choices[1]]} )); then
    typeset -gi _ftb_continue=1 _ftb_continue_last=1
    typeset -g _ftb_continue_key=back
    _ftb_choices=()
    compstate[list]=
    compstate[insert]=
    return $ret
  fi

  if [[ -n $choices[1] ]] && (( ${continuous_triggers[(Ie)$choices[1]]} )); then
    typeset -gi _ftb_continue=1
    typeset -gi _ftb_continue_last=1
    typeset -g _ftb_continue_key=$choices[1]
  fi

  if [[ -n $choices[1] && $choices[1] == $accept_line ]]; then
    typeset -gi _ftb_accept=1
  fi
  choices[1]=()

  _ftb_choices=("${(@)choices}")
  # accept-suffix no: no space after the match (what a completer adds, a / or a =, stays), unless a space picked it
  if [[ $_ftb_continue_key != ' ' ]] || (( ! _ftb_continue )); then
    -ftb-zstyle -T accept-suffix || _ftb_no_space=1
  fi

  compstate[list]=
  compstate[insert]=

  return $ret
}

_fzf-tab-apply() {
  # the user's array, splitting and string options would break the lookups below (not a full emulate,
  # which would also reset options compadd honors, AUTO_PARAM_SLASH and the like)
  setopt localoptions no_ksh_arrays no_sh_word_split no_posix_strings
  local choice bs=$'\2' nul=$'\0' entry dkey g
  local -i n=0
  local -a matches=()
  # many picks: each row by its text once, not a scan of the list per pick (the first row of a text
  # wins, as the scan's (r) found it)
  local -A by_dscr=()
  if (( $#_ftb_choices > 20 )); then
    for entry in "${_ftb_compcap[@]}"; do
      dkey=${entry%%$bs*}
      (( $+by_dscr[$dkey] )) || by_dscr[$dkey]=$entry
      # (GROUP\2TEXT: the row of one group, for a text two groups have)
      [[ $entry == *${nul}group${nul}<->${nul}* ]] || continue
      dkey=${${entry##*${nul}group${nul}}%%${nul}*}$bs$dkey
      (( $+by_dscr[$dkey] )) || by_dscr[$dkey]=$entry
    done
  fi
  for choice in "$_ftb_choices[@]"; do
    # a row group-row-source showed differently: back to its own text
    (( $+_ftb_row_map[$choice] )) && choice=$_ftb_row_map[$choice]
    local match= qchoice=${(q)choice}
    g=${_ftb_choice_groups[++n]-}
    if (( $#by_dscr )); then
      [[ -n $g ]] && match=${by_dscr[$g$bs$choice]-}
      [[ -z $match ]] && match=${by_dscr[$choice]-}
      [[ -z $match ]] && match=${by_dscr[$qchoice]-}
    else
      [[ -n $g ]] && match=${_ftb_compcap[(r)${(b)choice}$bs*${nul}group${nul}$g${nul}*]}
      [[ -z $match ]] && match=${_ftb_compcap[(r)${(b)choice}$bs*]}
      [[ -z $match ]] && match=${_ftb_compcap[(r)${(b)qchoice}$bs*]}
    fi
    [[ -n $match ]] && matches+=("${match#*$bs}")
  done

  local split= joined outer_suffix
  local -a sep=()
  local -i i
  for (( i = 1; i <= $#matches; i++ )); do
    local -A v=("${(@0)matches[i]}")
    local -a args=("${(@ps:\1:)v[args]}")
    [[ -z $args[1] ]] && args=()  # don't pass an empty string
    # matches inside a word that is a command line of its own (upstream PR #615): split again here, as the
    # completer did with compset -q, or the match would replace all of that command line
    if (( i == 1 )) && [[ -n ${v[split]-} ]]; then
      split=$v[split]
      local -a context=("${(@0)_ftb_splits[$split]}")
      # each compset -q adds a level to all_quotes. On the word as typed, and what was cut off before the split
      # (an alias's name=) goes in front
      repeat $(( $#context[1] - 1 )) compset -q || return 1
      joined=${context[2]#"$QIPREFIX"}
      outer_suffix=${context[3]%"$QISUFFIX"}
      if (( $#matches > 1 )); then
        PREFIX= SUFFIX=
        builtin compadd -A sep -Q -- "${compstate[quote]#\$} $compstate[quote]"
      fi
    elif [[ $split != "${v[split]-}" ]]; then
      # matches of different command lines do not replace the same word
      compstate[insert]=
      return 1
    fi
    if [[ -n $split ]]; then
      local -A affix=()
      set -- "${args[@]}"
      zparseopts -A affix -E i: I: s: S: U Q p: P: r: R: W: F: M+:
      local pre=${affix[-i]-} suf=${affix[-I]-}
      if (( ! $+affix[-U] )); then
        pre=${v[IPREFIX]-}$pre
        suf+=${v[ISUFFIX]-}
      fi
      PREFIX=${v[PREFIX]-} SUFFIX=${v[SUFFIX]-}
      # 'all' would repeat the command line around the words: the earlier ones go in front of the last,
      # each with its inner quotes closed and opened again
      if (( i < $#matches )); then
        local -a parts=() word=()
        builtin compadd -A word "${args[@]}" -- "$v[word]"
        # (of the affixes only the path's, -p and -s, are quoted as the word is)
        PREFIX= SUFFIX=
        builtin compadd -A parts ${affix[-Q]+-Q} -- "${v[hpre]-}" "${affix[-s]-}"
        local tail=${affix[-S]-}
        if (( $+v[realdir] && ! $+affix[-S] )) && [[ -d $v[realdir]${(Q)v[word]} ]]; then
          tail=/
        fi
        joined+="$pre${v[apre]-}$parts[1]$word$parts[2]$tail$suf$sep"
        continue
      fi
      if [[ -n $_ftb_print_query ]]; then
        PREFIX= SUFFIX=
        v[word]=$_ftb_print_query
      fi
      builtin compadd -i "$joined$pre" -I "$suf$outer_suffix" "${args[@]}" -- "$v[word]"
      compstate[list]=
      compstate[insert]=1
      return
    fi
    IPREFIX=${v[IPREFIX]-} PREFIX=${v[PREFIX]-} SUFFIX=${v[SUFFIX]-} ISUFFIX=${v[ISUFFIX]-}
    builtin compadd "${args[@]:--Q}" -Q -- "$v[word]"
  done

  compstate[list]=
  if (( $#_ftb_choices == 1 )); then
    compstate[insert]='1'
    [[ $RBUFFER == ' '* ]] || (( _ftb_no_space )) || compstate[insert]+=' '
  elif (( $#_ftb_choices > 1 )); then
    compstate[insert]='all'
  fi
}

# fzf-tab-debug: a completion with its trace in a log. With a numeric argument (Esc 1, then its key) every
# -ftb- function is traced too, which makes the log of a long list many megabytes
fzf-tab-debug() {
  (( $+_ftb_debug_cnt )) || typeset -gi _ftb_debug_cnt
  # per user, next to -ftb-fzf's completion files
  local REPLY
  -ftb-tmp-dir || return 1
  local debuglog="$REPLY/debug-$$-$(( ++_ftb_debug_cnt )).log"

  local -i debug_fd=-1 IN_FZF_TAB=1
  local -a traced=(-ftb-complete _fzf-tab-apply fzf-tab-complete)
  (( ${+NUMERIC} )) && traced+=(${(k)functions[(I)-ftb-*]})
  {
    exec {debug_fd}>&2 2>| $debuglog
    local -a debug_indent; debug_indent=( '%'{3..20}'(e. .)' )
    local PROMPT4 PS4="${(j::)debug_indent}+%N:%i> "
    functions -t -- $traced
    {
      echo $ZSH_NAME $ZSH_VERSION
      echo fzf-tab: $(-ftb-version)
      typeset -p FZF_DEFAULT_OPTS
      echo $commands[fzf] $(fzf --version)
    } >&2
    zle fzf-tab-complete
    if (( debug_fd != -1 )); then
      zle -M "fzf-tab-debug: Trace output left in $debuglog"
    fi
  } always {
    functions +t -- $traced
    (( debug_fd != -1 )) && exec 2>&$debug_fd {debug_fd}>&-
  }
}

fzf-tab-complete() {
  setopt localoptions no_ksh_arrays no_sh_word_split no_posix_strings
  # this name must be ugly to avoid clashes
  local -i _ftb_continue=1 _ftb_continue_last=0 _ftb_accept=0 ret=0
  local _ftb_continue_key=
  # prefix-mode, prefix-edit: the command being typed in parts (-ftb-line-parts), what the completers saw of it, and
  # once the prefix was edited how the next list opens (edit, filter), the new text and the line as it was
  local _ftb_line_cmd= _ftb_line_rest= _ftb_line_keep= _ftb_line_from= _ftb_edit= _ftb_edit_text=
  local -i _ftb_edited=0 _ftb_first_cursor=0
  # prefix-mode-key: the mode for the next list (word, default) and its query. min-candidates: whether zsh is to list
  # the matches (1), or the last Tab did and this one opens fzf
  local _ftb_mode= _ftb_mode_query=
  local -i _ftb_zsh_lists=0 _ftb_listed_here=0
  # (right after it: the same text typed again is a new line)
  [[ ${LASTWIDGET-} == "$WIDGET" && ${_ftb_listed_line-} == "$HISTNO:$CURSOR:$BUFFER" ]] && _ftb_listed_here=1
  unset _ftb_listed_line
  local _ftb_first_line=
  local -a _ftb_first_highlight=()
  # Without fzf, Tab is zsh's own completion menu, with a notice once per
  # shell: when fzf-command is fzf or ftb-tmux-popup (as set for every
  # completion, ':fzf-tab:*'), and no debug-command stands in for fzf
  local _ftb_command
  zstyle -s ':fzf-tab:' fzf-command _ftb_command || _ftb_command=fzf
  if (( ! $+commands[fzf] )) && [[ $_ftb_command == (fzf|ftb-tmux-popup) ]] \
       && ! zstyle -m ':fzf-tab:' debug-command '*'; then
    if (( ! $+_ftb_no_fzf_notice )); then
      typeset -g _ftb_no_fzf_notice=1
      zle -I
      print -ru2 -- "[fzf-tab] fzf not found on PATH: Tab uses zsh's completion menu"
    fi
    -ftb-orig-widget
    return
  fi

  # hide the cursor until finishing completion, so that users won't see cursor up and down
  # NOTE: MacOS Terminal doesn't support civis & cnorm
  echoti civis >/dev/tty 2>/dev/null
  # focus-reporting restore: the terminal's focus reporting goes off here, not when fzf starts, and on
  # again once the widget is done. A pane switch while a list is being built (the first, or the next
  # after a continuous-trigger) would leave its \e[I or \e[O for fzf to read, an I or O in its query
  local _ftb_focus=
  local -i _ftb_focus_held=0
  zstyle -s ':fzf-tab:' focus-reporting _ftb_focus
  [[ $_ftb_focus == restore ]] && _ftb_focus_held=1
  (( _ftb_focus_held )) && { print -n -- '\e[?1004l' >/dev/tty } 2>/dev/null
  {
  while (( _ftb_continue )); do
    local _ftb_choices=() _ftb_choice_groups=() _ftb_compcap=() _ftb_finish=0 _ftb_print_query= _ftb_no_space=0 _ftb_keep=0
    # the command lines matches are in, inside a word (compset -q)
    local -Ua _ftb_splits=()
    # group-row-source: a row's shown text (without colors) -> the row's own text
    local -A _ftb_row_map=()
    # the line and its colors as they are now, for a list closed with nothing picked
    local _ftb_line=$BUFFER _ftb_lbuffer=$LBUFFER
    local -a _ftb_highlight=("${(@)region_highlight}")
    _ftb_continue=0
    local IN_FZF_TAB=1
    {
      -ftb-orig-widget || ret=$?
      # The original completion widget (expand-or-complete or its wrappers) can return non-zero with choices, and
      # zero with none: then an apply would clear zsh's own messages and list (upstream PR #613)
      if (( ! _ftb_finish && $#_ftb_choices )); then
        zle _fzf-tab-apply || ret=$?
        # (accept-suffix no: several matches are inserted with a space after each)
        (( _ftb_no_space && $#_ftb_choices > 1 )) && [[ $LBUFFER == *[^\\]' ' ]] && LBUFFER=${LBUFFER% }
      fi
    } always {
      IN_FZF_TAB=0
    }
    # zsh takes the word out and puts it back, which leaves its region_highlight entries empty; a syntax
    # highlighter sees the line it colored last and does not do it again
    [[ $BUFFER == "$_ftb_line" ]] && region_highlight=("${(@)_ftb_highlight}")
    (( _ftb_zsh_lists )) && typeset -g _ftb_listed_line="$HISTNO:$CURSOR:$BUFFER"
    # closed by print-query's key while the prefix was edited: the line keeps it
    if (( _ftb_keep )); then
      LBUFFER=${LBUFFER[1,$#LBUFFER-$#_ftb_line_cmd]}$_ftb_edit_text
    # closed with nothing picked after the prefix was edited: the line as it was before
    elif (( _ftb_edited && ! _ftb_continue && ! _ftb_accept && ! $#_ftb_choices )) && [[ $BUFFER == "$_ftb_line" ]]; then
      BUFFER=$_ftb_first_line CURSOR=$_ftb_first_cursor
      region_highlight=("${(@)_ftb_first_highlight}")
    fi
    if (( _ftb_continue )); then
      if [[ $_ftb_continue_key == prefix ]]; then
        if (( ! _ftb_edited )); then
          _ftb_edited=1 _ftb_first_line=$BUFFER _ftb_first_cursor=$CURSOR
          _ftb_first_highlight=("${(@)region_highlight}")
        fi
        LBUFFER=${LBUFFER[1,$#LBUFFER-$#_ftb_line_cmd]}$_ftb_edit_text
      elif [[ $_ftb_continue_key == mode ]]; then
        _ftb_edit=
      else
        _ftb_edit= _ftb_edited=0 _ftb_mode=
      fi
      # A space accepts the selection as an argument: after a directory (which
      # zsh leaves as `dir/` to go on into), move on to the next argument.
      # Other suffixes stay zsh's: a space after a word, none after `--opt=`.
      [[ $_ftb_continue_key == ' ' && $LBUFFER == */ ]] && LBUFFER+=' '
      # the back key: drop the word being completed and the word before it (`cmd sub arg` ->
      # `cmd `); in a path, its last two segments (`a/b/c` -> `a/`). Words are the shell's own, so
      # a quoted word goes whole (`-m "fix the bug" --am` -> `-m `). Never past the command word,
      # the first after a `;`, `&&`, `|` and the like: there the line stays, and lists again
      # (the user's options are in force here: extended_glob and no ksh_arrays for this only)
      [[ $_ftb_continue_key == back ]] && () {
        setopt localoptions extended_glob no_ksh_arrays
        # the word being completed: the last of the line's words, an unclosed quote included (the
        # x after it makes an empty one after a space)
        local -a toks=("${(@z):-${LBUFFER}x}")
        local cur=${toks[-1]%x} base=${LBUFFER[1,$#LBUFFER-$#toks[-1]+1]}
        if [[ $cur == */* ]]; then
          cur=${${cur%/*}%/}
          [[ $cur == */* ]] && cur=${cur%/*}/ || cur=
          LBUFFER=$base$cur
          return
        fi
        local trimmed=${base%%[[:space:]]##}
        toks=("${(@z)trimmed}")
        (( $#toks >= 2 )) || return
        local -a seps=(';' '&&' '||' '|' '|&' '&' '&!' '&|' '(' ')' '{' '}' ';;' ';&' ';|' $'\n'
          '!' 'then' 'do' 'else' 'elif' 'if' 'while' 'until' 'time' 'nocorrect' 'noglob')
        local -i j at=0
        for (( j = $#toks; j >= 1; j-- )); do
          (( ${seps[(Ie)$toks[j]]} )) && { at=j; break }
        done
        # the word to drop must come after the command word
        (( $#toks > at + 1 )) || return
        LBUFFER=${trimmed[1,$#trimmed-$#toks[-1]]}
      }
      zle .split-undo
      zle .reset-prompt
      zle -R
      zle fzf-tab-dummy
    fi
  done
  } always {
    (( _ftb_focus_held )) && { print -n -- '\e[?1004h' >/dev/tty } 2>/dev/null
  }
  echoti cnorm >/dev/tty 2>/dev/null
  zle .redisplay
  (( _ftb_accept )) && zle .accept-line
  return $ret
}

# this function does nothing, it is used to be wrapped by other plugins like f-sy-h.
# this make it possible to call the wrapper function without causing any other side effects.
fzf-tab-dummy() { }

zle -N fzf-tab-debug
zle -N fzf-tab-complete
zle -N fzf-tab-dummy
# this is registered as a completion widget
# so that we can have a clean completion list to only insert the results user selected
zle -C _fzf-tab-apply complete-word _fzf-tab-apply

disable-fzf-tab() {
  emulate -L zsh -o extended_glob
  (( $+_ftb_orig_widget )) || return 0

  # Each keymap's key back to what enable-fzf-tab found there (unbound when it
  # was), unless it was rebound to something else since
  local km_key orig
  for km_key orig in "${(@kv)_ftb_orig_binds}"; do
    [[ $(builtin bindkey -M ${km_key%% *} -- ${km_key#* }) == *' 'fzf-tab-(complete|debug) ]] || continue
    if [[ -z $orig || $orig == undefined-key ]]; then
      builtin bindkey -M ${km_key%% *} -r -- ${km_key#* }
    else
      builtin bindkey -M ${km_key%% *} -- ${km_key#* } $orig
    fi
  done
  case $_ftb_orig_list_grouped in
    0) zstyle ':completion:*' list-grouped false ;;
    1) zstyle ':completion:*' list-grouped true ;;
    2) zstyle -d ':completion:*' list-grouped ;;
  esac
  unset _ftb_orig_widget _ftb_orig_list_grouped _ftb_orig_binds _ftb_direct_widget

  # unhook compadd so that _approximate can work properply
  unfunction compadd 2>/dev/null

  functions[_main_complete]=$functions[_ftb__main_complete]
  functions[_approximate]=$functions[_ftb_approximate_orig]

  # Don't remove .fzf-tab-orig-$_ftb_orig_widget as we won't be able to reliably
  # create it if enable-fzf-tab is called again.
}

enable-fzf-tab() {
  emulate -L zsh -o extended_glob
  (( ! $+_ftb_orig_widget )) || disable-fzf-tab

  typeset -g _ftb_orig_widget="${${$(builtin bindkey '^I')##* }:-expand-or-complete}"
  # Widgets that get replaced by compinit.
  local compinit_widgets=(
    complete-word
    delete-char-or-list
    expand-or-complete
    expand-or-complete-prefix
    list-choices
    menu-complete
    menu-expand-or-complete
    reverse-menu-complete
  )
  if (( ! $+widgets[.fzf-tab-orig-$_ftb_orig_widget] )); then
    # Note: We prefix the name of the widget with '.' so that it doesn't get wrapped.
    if [[ $widgets[$_ftb_orig_widget] == builtin &&
            $compinit_widgets[(Ie)$_ftb_orig_widget] != 0 ]]; then
      # We are initializing before compinit and being asked to fall back to a completion
      # widget that isn't defined yet. Create our own copy of the widget ahead of time.
      zle -C .fzf-tab-orig-$_ftb_orig_widget .$_ftb_orig_widget _main_complete
    else
      # Copy the widget before it's wrapped by zsh-autosuggestions and zsh-syntax-highlighting.
      zle -A $_ftb_orig_widget .fzf-tab-orig-$_ftb_orig_widget
    fi
  fi
  # fzf's key bindings put fzf-completion on Tab: a word ending in its trigger (** by default)
  # opens fzf's own finder, any other runs the completion widget Tab had before
  # (fzf_default_completion). For those, fzf-tab runs that widget's builtin itself, past
  # fzf-completion and the plugins that wrap it (6-17 ms a completion round); see -ftb-orig-widget.
  # Not with an empty trigger, which sends every word to fzf, nor any other widget of the user's
  unset _ftb_direct_widget
  local direct=${fzf_default_completion:-expand-or-complete}
  if [[ $_ftb_orig_widget == fzf-completion && -n ${FZF_COMPLETION_TRIGGER-'**'} ]] &&
     (( $compinit_widgets[(Ie)$direct] )); then
    (( $+widgets[.fzf-tab-direct-$direct] )) || zle -C .fzf-tab-direct-$direct .$direct _main_complete
    typeset -g _ftb_direct_widget=.fzf-tab-direct-$direct
  fi

  zstyle -t ':completion:*' list-grouped false
  typeset -g _ftb_orig_list_grouped=$?

  zstyle ':completion:*' list-grouped false
  # what disable-fzf-tab puts back, per keymap ("keymap key" -> widget)
  typeset -gA _ftb_orig_binds=()
  local km key
  for km in emacs viins; do
    for key in '^I' '^X.'; do
      _ftb_orig_binds+=("$km $key" "${$(builtin bindkey -M $km -- $key)##* }")
    done
  done
  bindkey -M emacs '^I'  fzf-tab-complete
  bindkey -M viins '^I'  fzf-tab-complete
  bindkey -M emacs '^X.' fzf-tab-debug
  bindkey -M viins '^X.' fzf-tab-debug

  # make sure we can copy them
  autoload +X -Uz _main_complete _approximate

  # hook compadd
  functions[compadd]=$functions[-ftb-compadd]

  # hook _main_complete to trigger fzf-tab
  functions[_ftb__main_complete]=$functions[_main_complete]
  function _main_complete() { -ftb-complete "$@" }

  # -----------------------------------------------------------------------
  # DYNAMIC PATCH FOR _approximate
  # -----------------------------------------------------------------------
  
  # 1. Save original for disable-fzf-tab
  functions[_ftb_approximate_orig]=$functions[_approximate]

  # 2. Force load _approximate so we can see its source
  autoload +X -Uz _approximate

  # 3. Create the patched function
  #    We read the source code of _approximate and replace 'builtin compadd'
  #    with '-ftb-compadd'. The [[:space:]]## handles potential tabs/spaces.
  functions[_ftb_approximate_patched]="${functions[_approximate]//builtin[[:space:]]##compadd/-ftb-compadd}"

  # 4. Define the wrapper
  function _approximate() {
    # Temporarily remove fzf-tab's global compadd hook so that _approximate
    # can function correctly. Here is why this is needed:
    #
    # _approximate contains a safeguard: `if (( ! $+functions[compadd] ))`.
    # In normal zsh usage, compadd is a builtin with no user-defined function
    # shadowing it, so this check is always true and _approximate proceeds to
    # define its own local compadd wrapper — one that injects the fuzzy glob
    # flag (#a1) into PREFIX before calling builtin compadd. This is the core
    # mechanism that makes approximate matching work.
    #
    # The safeguard is meant to skip this step if the user has already defined
    # a compadd function. fzf-tab is precisely such a case: it redefines compadd
    # globally as -ftb-compadd. This causes the check to be false, preventing
    # _approximate from defining its local wrapper and breaking approximate
    # matching entirely.
    #
    # The cleanest solution is to temporarily unfunction compadd before calling
    # _approximate, making the safeguard evaluate to true again. The hook is
    # then restored in the always block below. Note that _approximate itself
    # uses the same mechanics internally: it tracks whether it defined the local
    # compadd wrapper and removes it in its own always block when done.
    unfunction compadd

    {
      if (( IN_FZF_TAB )); then
        # fzf-tab is active: call the patched version where
        # builtin compadd → -ftb-compadd, so fzf-tab can capture corrections.
        _ftb_approximate_patched "$@"
      else
        # Normal completion (fzf-tab not triggered): use the original
        # _approximate so that curcontext and zstyle rules are fully preserved.
        _ftb_approximate_orig "$@"
      fi
    } always {
      # Restore fzf-tab's global hook.
      functions[compadd]=$functions[-ftb-compadd]
    }
  }
}

toggle-fzf-tab() {
  emulate -L zsh -o extended_glob
  if (( $+_ftb_orig_widget )); then
    disable-fzf-tab
  else
    enable-fzf-tab
  fi
}

build-fzf-tab-module() {
  {
    pushd -q $FZF_TAB_HOME/modules
    if -ftb-build-module $@; then
      print -P "%F{green}%BThe module has been built successfully. Please restart zsh to apply it.%f%b"
    else
      print -P -u2 "%F{red}%BThe module building has failed. See the output above for details.%f%b"
      return 1
    fi
  } always {
    popd -q
  }
}

zmodload zsh/mapfile
zmodload zsh/zutil
zmodload -F zsh/stat b:zstat

0="${${ZERO:-${0:#$ZSH_ARGZERO}}:-${(%):-%N}}"
0="${${(M)0:#/*}:-$PWD/$0}"
FZF_TAB_HOME="${0:A:h}"

typeset -ga _ftb_group_colors=(
  $'\x1b[94m' $'\x1b[32m' $'\x1b[33m' $'\x1b[35m' $'\x1b[31m' $'\x1b[38;5;27m' $'\x1b[36m'
  $'\x1b[38;5;100m' $'\x1b[38;5;98m' $'\x1b[91m' $'\x1b[38;5;80m' $'\x1b[92m'
  $'\x1b[38;5;214m' $'\x1b[38;5;165m' $'\x1b[38;5;124m' $'\x1b[38;5;120m'
)

# init
() {
  emulate -L zsh -o extended_glob
  # Ensure we don't keep a stale value around.
  # If the module is loaded, the variable is valid; unsetting would lose it
  # since zmodload won't reload an already-loaded module.
  if ! zmodload -e aloxaf/fzftab; then
    unset FZF_TAB_MODULE_VERSION 2>/dev/null
  fi

  if (( ! $fpath[(I)$FZF_TAB_HOME/lib/helpers] )); then
    # Prepend so autoloaded helpers (-ftb-*) always come from this plugin copy.
    # Appending can pick stale helpers from another fpath entry when multiple
    # fzf-tab copies exist (e.g. plugin manager leftovers), causing mismatched
    # runtime behavior.
    fpath=($FZF_TAB_HOME/lib/helpers $fpath)
  fi
  # scripts/: the commands that also run on their own; these two are functions here too
  (( $fpath[(I)$FZF_TAB_HOME/scripts] )) || fpath=($FZF_TAB_HOME/scripts $fpath)

  autoload -Uz -- is-at-least $FZF_TAB_HOME/lib/helpers/-ftb-^(*.tpl)(:t) ftb-fzf ftb-tmux-popup

  if (( $+FZF_TAB_COMMAND || $+FZF_TAB_OPTS || $+FZF_TAB_QUERY || $+FZF_TAB_SINGLE_GROUP || $+fzf_tab_preview_init )) \
       || zstyle -m ":fzf-tab:*" command '*' \
       || zstyle -m ":fzf-tab:*" extra-opts '*'; then
    print -P "%F{red}%B[fzf-tab] Sorry, your configuration is not supported anymore\n" \
          "See https://github.com/Aloxaf/fzf-tab/pull/132 for more information%f%b"
  fi

  # FZF_TAB_NO_MODULE=1: the pure-zsh path even with the module built (the
  # test runner runs both; also for comparing the two)
  # A module built for another zsh is not even tried: zsh does not check, and could crash on it. One
  # older than its source still works, its version being the one needed. Out of date either way, it is
  # rebuilt (-ftb-module-rebuild); meanwhile the pure-zsh code does the work of one not loaded
  typeset -g _ftb_module_version=0.2.4
  local -a module=($FZF_TAB_HOME/modules/Src/aloxaf/fzftab.(so|bundle)(N))
  if [[ ${FZF_TAB_NO_MODULE:-0} != 1 ]] && (( $#module )); then
    local built=
    [[ -r $module[1]:h/zsh-version ]] && built=$(<$module[1]:h/zsh-version)
    if [[ -z $built || $built == $ZSH_VERSION ]]; then
      (( $module_path[(Ie)$FZF_TAB_HOME/modules/Src] )) || module_path+=("$FZF_TAB_HOME/modules/Src")
      zmodload aloxaf/fzftab 2>/dev/null
      if [[ ${FZF_TAB_MODULE_VERSION-} != $_ftb_module_version ]]; then
        zmodload -u aloxaf/fzftab &>/dev/null
        -ftb-module-rebuild
      elif [[ $FZF_TAB_HOME/modules/Src/fzftab.c -nt $module[1] ]]; then
        -ftb-module-rebuild
      fi
    else
      -ftb-module-rebuild
    fi
  fi
}

enable-fzf-tab
zle -N toggle-fzf-tab

# restore aliases
eval "$_ftb_aliases"
builtin unset _ftb_aliases

# restore options
(( ${#_ftb_opts} )) && setopt ${_ftb_opts[@]}
'builtin' 'unset' '_ftb_opts'
