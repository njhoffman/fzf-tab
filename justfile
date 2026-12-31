# fzf-tab (njhoffman's fork): tests, lint and the C module.

# test-progress (~/.shell) when it is installed: progress events and a live pane under Claude
# Code's Monitor (TEST_PROGRESS_MODE=pane just test); without it the runner's own output.
tp := if path_exists(env_var("HOME") / ".shell/scripts/test-progress") == "true" { env_var("HOME") / ".shell/scripts/test-progress run --" } else { "" }

# List the recipes.
default:
    @just --list --unsorted

# Run the test suite, and the end-to-end tests (real fzf and tmux): without the C module, then with it when it is built.
[working-directory: 'test']
test:
    {{ tp }} zsh -f ./runtests.zsh fzftab.ztst integration.ztst

# Run the same tests in parallel parts, in copies of the tree; with LOCALES (C C.UTF-8), once in each.
test-fast *LOCALES:
    zsh -f test/parallel.zsh {{ LOCALES }}

# Run the suite once, on the pure-zsh path (no C module); with VERSIONS (5.3.1 5.8 ...), on those zsh versions, both passes, in docker.
[working-directory: 'test']
test-zsh *VERSIONS:
    {{ if VERSIONS != "" { "zsh -f ./zsh-versions.zsh " + VERSIONS } else { "FZF_TAB_NO_MODULE=1 " + tp + " zsh -f ./runtests.zsh fzftab.ztst integration.ztst" } }}

# Run the suite once, with the C module (build it first: just build-module).
[working-directory: 'test']
test-module:
    FZF_TAB_NO_MODULE=0 {{ tp }} zsh -f ./runtests.zsh fzftab.ztst integration.ztst

# Check the zsh sources' syntax (zsh -n).
lint:
    #!/usr/bin/env zsh
    set -e -o extended_glob
    for f in fzf-tab.zsh fzf-tab.plugin.zsh lib/ftb-*(.) lib/helpers/^(*.tpl)(.) scripts/*(.) test/{select,select-once,ztst.zsh,runtests.zsh,zsh-versions.zsh,parallel.zsh}; do
      zsh -n $f || { print -u2 "syntax: $f"; exit 1 }
    done
    sh -n test/popup-tmux
    print "zsh -n: ok"

# Build the C module (modules/Src/aloxaf/fzftab.so) for this machine's zsh.
build-module:
    zsh -fc 'source ./fzf-tab.zsh && build-fzf-tab-module'

# The fork's version: VERSION and what git describe reports.
version:
    @echo "VERSION $(cat VERSION), git $(git describe --tags 2>/dev/null || echo unknown)"

# Check the zstyles a new shell sets (scripts/ftb-zstyles; FILE ... checks only those files).
zstyles *ARGS:
    ./scripts/ftb-zstyles {{ ARGS }}

# Write man/fzf-tab.7 from man/fzf-tab.7.in and data/zstyles.tsv.
man:
    zsh -f man/build.zsh > man/fzf-tab.7.new && mv man/fzf-tab.7.new man/fzf-tab.7

# Link the public scripts into ~/.local/bin, with their completions and the man pages.
install:
    #!/usr/bin/env zsh
    set -e
    share=${XDG_DATA_HOME:-$HOME/.local/share} bin=$HOME/.local/bin
    mkdir -p $bin $share/man/man1 $share/zsh/site-functions $share/bash-completion/completions
    for f in ftb-fzf ftb-tmux-popup ftb-zstyles; do
      # only over nothing, or a link to this script
      l=$bin/$f
      if [[ ( -e $l || -L $l ) && ${l:A} != $PWD/scripts/$f ]]; then
        print -u2 "$bin/$f exists and is not this repository's: left alone"; exit 1
      fi
      ln -sfn $PWD/scripts/$f $bin/$f
      print "$bin/$f -> $PWD/scripts/$f"
    done
    mkdir -p $share/man/man7
    ln -sfn $PWD/man/fzf-tab.7 $share/man/man7/fzf-tab.7
    for f in ftb-fzf ftb-tmux-popup; do print '.so man7/fzf-tab.7' > $share/man/man1/$f.1; done
    scripts/ftb-zstyles manpage > $share/man/man1/ftb-zstyles.1
    scripts/ftb-zstyles completion zsh > $share/zsh/site-functions/_ftb-zstyles
    scripts/ftb-zstyles completion bash > $share/bash-completion/completions/ftb-zstyles
    print '#compdef ftb-fzf ftb-tmux-popup\n_fzf "$@"' > $share/zsh/site-functions/_ftb-fzf
    print "completions and man pages: $share"

# Remove what install made.
uninstall:
    #!/usr/bin/env zsh
    set -e
    share=${XDG_DATA_HOME:-$HOME/.local/share} bin=$HOME/.local/bin
    for f in ftb-fzf ftb-tmux-popup ftb-zstyles; do
      l=$bin/$f
      [[ -L $l && ${l:A} == $PWD/scripts/$f ]] && rm -f $l && print "removed $l"
    done
    l=$share/man/man7/fzf-tab.7
    [[ -L $l && ${l:A} == $PWD/man/fzf-tab.7 ]] && rm -f $l
    rm -f $share/man/man1/{ftb-zstyles,ftb-fzf,ftb-tmux-popup}.1 $share/zsh/site-functions/{_ftb-zstyles,_ftb-fzf} $share/bash-completion/completions/ftb-zstyles
