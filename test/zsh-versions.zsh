#!/usr/bin/env zsh
# zsh-versions.zsh VERSION...: the test suite, without and with the C module, on old zsh versions
# (5.3.1 5.4.2 5.5.1 5.6.2 5.7.1 5.8 5.9 5.9.3), two at a time, in docker builds of zsh-versions.Dockerfile. The
# files are the working tree's, those git knows or would add. Logs: /tmp/fzf-tab-zsh-VERSION.log.
emulate -L zsh -o extended_glob
builtin cd -q ${0:A:h:h} || exit 1
(( $# )) || { print -u2 "usage: just test-zsh VERSION..."; exit 1 }
(( $+commands[docker] )) || { print -u2 "docker is needed"; exit 1 }

local ctx=$(mktemp) v
local -i failed=0
{
  git ls-files -z --cached --others --exclude-standard | tar --null --ignore-failed-read -T - -cf $ctx 2>/dev/null
  one() {
    local log=/tmp/fzf-tab-zsh-$1.log
    if docker build --progress=plain -t fzf-tab-zsh:$1 --build-arg ZSH_VERSION=$1 --build-arg RUN_ID=$$ \
        -f test/zsh-versions.Dockerfile - < $ctx >| $log 2>&1; then
      print "ok   zsh $1"
    else
      print "FAIL zsh $1: $log"
      grep -E 'Was testing|Test case|error:' $log | head -5
      return 1
    fi
  }
  while (( $# )); do
    local -a pids=()
    for v in $argv[1,2]; do one $v & pids+=($!); done
    shift $(( $# < 2 ? $# : 2 ))
    for v in $pids; do wait $v || failed=1; done
  done
} always { rm -f -- $ctx }
exit $failed
