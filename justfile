# fzf-tab (njhoffman's fork): tests, lint and the C module.

# test-progress (~/.shell) when it is installed: progress events and a live pane under Claude
# Code's Monitor (TEST_PROGRESS_MODE=pane just test); without it the runner's own output.
tp := if path_exists(env_var("HOME") / ".shell/scripts/test-progress") == "true" { env_var("HOME") / ".shell/scripts/test-progress run --" } else { "" }

# List the recipes.
default:
    @just --list --unsorted

# Run the test suite: without the C module, then with it when it is built.
[working-directory: 'test']
test:
    {{ tp }} zsh -f ./runtests.zsh fzftab.ztst

# Run the suite once, on the pure-zsh path (no C module).
[working-directory: 'test']
test-zsh:
    FZF_TAB_NO_MODULE=1 {{ tp }} zsh -f ./runtests.zsh fzftab.ztst

# Run the suite once, with the C module (build it first: just build-module).
[working-directory: 'test']
test-module:
    FZF_TAB_NO_MODULE=0 {{ tp }} zsh -f ./runtests.zsh fzftab.ztst

# Check the zsh sources' syntax (zsh -n).
lint:
    #!/usr/bin/env zsh
    set -e -o extended_glob
    for f in fzf-tab.zsh fzf-tab.plugin.zsh lib/^(*.tpl|*.tsv)(.) test/{select,select-once,ztst.zsh,runtests.zsh}; do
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
