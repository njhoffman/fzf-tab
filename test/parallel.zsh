#!/usr/bin/env zsh
# parallel.zsh [LOCALE ...]: the test suite in five parts at once, each in a copy of the working tree (the files
# git knows or would add): fzftab.ztst cut in two at its `#-- part` line, without and with the C module, and
# integration.ztst. With LOCALEs, once in each (LC_ALL). Prints each part's counts and, of a part with a failure,
# the failed tests and where its log is.
emulate -L zsh -o extended_glob
builtin cd -q ${0:A:h:h} || exit 1
local tmp=$(mktemp -d) loc part
local -a mod=(modules/Src/aloxaf/fzftab.(so|bundle)(N))
local -a parts=(one-zsh two-zsh end-to-end) pids
(( $#mod )) && parts+=(one-module two-module) || print "The C module is not built: its passes are left out."
local -i failed=0

mkdir $tmp/tree
git ls-files -z --cached --others --exclude-standard | tar --null --ignore-failed-read -T - -cf - 2>/dev/null | tar xf - -C $tmp/tree
(( $#mod )) && mkdir -p $tmp/tree/modules/Src/aloxaf && {
  # (with its zsh-version, and newer than its source: else a shell in a copy starts to build it)
  cp $mod modules/Src/aloxaf/zsh-version $tmp/tree/modules/Src/aloxaf/
  touch $tmp/tree/modules/Src/aloxaf/*(.)
}
() {
  local -a lines=("${(@f)$(<$1/fzftab.ztst)}")
  local -i test=${lines[(ie)%test]} cut=${lines[(i)\#-- part*]} clean=${lines[(Ie)%clean]}
  print -rl -- "${(@)lines[1,cut-1]}" '' "${(@)lines[clean,-1]}" > $1/one.ztst
  print -rl -- "${(@)lines[1,test-1]}" '  fpath=($ZTST_srcdir/../lib/helpers $fpath)' '' %test '' "${(@)lines[cut+1,-1]}" > $1/two.ztst
} $tmp/tree/test

run() { # run PART LOCALE
  local dir=$tmp/$1${2:+-$2} file=${1%-(zsh|module)}.ztst ok bad
  [[ $1 == end-to-end ]] && file=integration.ztst
  cp -Rp $tmp/tree $dir
  (
    builtin cd -q $dir/test
    [[ -n $2 ]] && export LC_ALL=$2
    [[ $1 == *-zsh ]] && export FZF_TAB_NO_MODULE=1 || export FZF_TAB_NO_MODULE=0
    ZTST_verbose=1 zsh -f ./runtests.zsh $file
  ) >| $dir.log 2>&1 </dev/null
  local -i status_=$?
  ok=$(grep -c '^Test successful' $dir.log) bad=$(grep -c '^Was testing' $dir.log)
  print -r -- "${2:+$2 }$1: $ok ok, $bad failed, ${SECONDS}s${${status_:#0}:+  $dir.log}"
  grep '^Was testing' $dir.log | sed 's/^Was testing:/ /'
  command rm -rf -- $dir
  return $status_
}

(( $# )) || set -- ''
for loc in "$@"; do
  pids=()
  for part in $parts; do run $part "$loc" & pids+=($!); done
  for part in $pids; do wait $part || failed=1; done
done
command rm -rf -- $tmp/tree
(( failed )) || command rm -rf -- $tmp
exit $failed
