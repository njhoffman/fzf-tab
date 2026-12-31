# The shell integration.ztst types into: INT_TMP (its temporary files) and INT_WORK (the directory it
# completes in) are set before this is sourced.
PS1='> ' TMPPREFIX=$INT_TMP/z FZF_DEFAULT_OPTS= FZF_DEFAULT_OPTS_FILE=
autoload -Uz compinit; compinit -u -d $INT_TMP/dump
source ${${(%):-%x}:A:h:h}/fzf-tab.plugin.zsh
cd $INT_WORK
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' menu no
_tst() {
  local expl
  _wanted a expl fruit compadd -S= apple apricot blackberry
  _wanted b expl color compadd -S: blackberry blue
}
_sw() { _arguments '(-h --help)'{-h,--help}'[show help]' '-z[zap]' }
_twin() { local -a d=(both both); compadd -d d -- one two }
_wide() { local expl g; for g in 'first group' 'second group' 'third group' 'fourth group'; do _wanted ${g%% *} expl $g compadd ${g%% *}-{a,b}; done }
compdef _wide wide
compdef _twin twin
compdef _tst tst
compdef _sw sw
# the line as it is, printed, and an empty one
show-line() { print -r -- "LINE:$BUFFER:"; BUFFER=; zle reset-prompt }
zle -N show-line
bindkey '^X^L' show-line
print rea''dy
