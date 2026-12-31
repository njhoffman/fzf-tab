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
# two groups with descriptions, whose rows zsh aligns apart
_mix() { local -a s=('a:first word' 'bb:second word') l=('a-long-name:third word' 'c:fourth word'); _describe -t short short s; _describe -t long long l }
compdef _mix mix
# a list long enough for preview-plain to look at its rows in the background; every row but the first has more
_many() { compadd -V many -- {1000..2200} }
compdef _many many
_tall() { local expl; _wanted tall expl tall compadd -V tall -- {01..27}row }
compdef _tall tall
but-first() { reply=("${(@)_ftb_compcap:#1000$'\2'*}") }
# (the preview of the group long alone has more)
only-long() { reply=("${(@M)_ftb_compcap:#*$'\0'tag$'\0'long$'\0'*}") }
compdef _twin twin
compdef _tst tst
compdef _sw sw
# the line as it is, printed, and an empty one
show-line() { print -r -- "LINE:$BUFFER:"; BUFFER=; zle reset-prompt }
zle -N show-line
bindkey '^X^L' show-line
# a highlighter's colors on the line's first word, and what is left of them
color-line() { region_highlight=('0 3 fg=red') }
zle -N color-line
bindkey '^X^H' color-line
show-colors() { print -r -- "COLORS:$region_highlight:"; BUFFER=; zle reset-prompt }
zle -N show-colors
bindkey '^X^O' show-colors
print rea''dy
