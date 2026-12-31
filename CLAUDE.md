# CLAUDE.md

Guidance for Claude Code in this repository: `njhoffman/fzf-tab`, a fork of
[Aloxaf/fzf-tab](https://github.com/Aloxaf/fzf-tab) (zsh completion through fzf).

## Where it runs

- The checkout is `~/ghq/github.com/njhoffman/fzf-tab`; `~/git/fzf-tab` and zinit's
  `~/.zinit/plugins/njhoffman---fzf-tab` are links to it, so the working tree is what every new
  shell loads. Check the branch before editing (`git status -sb`): zinit loads whatever is checked
  out.
- `~/.shell` loads it in `zsh/plugins/widgets.zsh` (zinit `wait"0c"`, `njhoffman/fzf-tab`), with its
  zstyles in `~/.shell/zsh/plugin-configs/fzf-tab.zsh`. A change to a zstyle's meaning here needs
  the matching change there.
- Try a change in a fresh `zsh -il`; the running shell keeps the old functions.

## Commands

- `just` lists the recipes: `just test` (both passes, through `~/.shell`'s test-progress when it is
  installed: under Monitor, `TEST_PROGRESS_MODE=pane just test`), `just test-zsh` and
  `just test-module` (one pass), `just test-zsh VERSION...` (old zsh versions, in docker), `just test-fast [LOCALE...]` (both passes and the end-to-end tests at once, in copies of the tree; `just test-fast C C.UTF-8` before a push: CI's containers have no locale), `just lint` (`zsh -n`), `just build-module`, `just version`.
- `cd test && zsh -f ./runtests.zsh fzftab.ztst`: the test suite run directly (zpty-driven completion tests;
  fzf is replaced by `test/select`, or `test/select-once` for one round of an expect key; tmux by
  `test/popup-tmux`, which logs `display-popup`'s arguments). With the C module built it runs
  twice, without the module (`FZF_TAB_NO_MODULE=1`) and then with it; setting `FZF_TAB_NO_MODULE`
  picks one pass.
- `test/integration.ztst`: end to end, a real zsh, fzf and tmux (servers of their own, on sockets in
  `/tmp/ftbi.*`), typed into with `send-keys`; `integration.zshrc` is that shell's. What fzf prints or
  strips shows only here.
- `test/parallel.zsh` is `just test-fast`, `test/zsh-versions.zsh` (with its Dockerfile) `just test-zsh VERSION...`.
  A test must pass whatever the machine's load: measure CPU time, not wall-clock time, and do not expect the
  `line:` comptest may print between two rounds.
- `.github/workflows/`: CI, on Linux, macOS and old zsh versions (`linux.yaml`, `macos.yaml`, `zsh.yaml`).
- `zsh -n fzf-tab.zsh lib/helpers/<file>`: syntax check of one file (`just lint` checks them all).

## Layout

- `fzf-tab.zsh`: the widget (`fzf-tab-complete`), completion capture (`-ftb-complete`), apply.
- `lib/helpers/-ftb-fzf`: builds the fzf command line (bindings, `--expect` keys, preview from
  `lib/helpers/-ftb-preview.tpl`); `lib/ftb-switch-group`: group switching
  (`active-group-style`).
- `lib/helpers/-ftb-generate-complist` builds the list from functions that fill its locals (zsh's dynamic
  scope): `-ftb-list-colors`, `-ftb-complist-files`, `-ftb-complist-sort` (with `-ftb-sort-rows`), `-ftb-file-icons`,
  `-ftb-row-displays`, `-ftb-complist-display` and, a row at a time, `-ftb-complist-display-rows`.
  `ftb-tmux-popup` does the same with `-ftb-popup-*`. Open shells load `lib/helpers/` files at their next Tab,
  so a new helper needs an `autoload` where it is called when it is missing.
- `lib/ftb-info`: the pages of `help-key` and `debug-key`, run by the preview (`lib/helpers/-ftb-info-data` writes
  what only the completing shell knows); `lib/ftb-info-key`: what the keys do.
- `data/`: tables, not code: `zstyles.tsv`, `compstyles.tsv`. `lib/zstyles.tsv` is a link for fzx.
- `scripts/`: the public commands, which `just install` links into `~/.local/bin`: `ftb-fzf` (the
  fork's fzf wrapper), `ftb-tmux-popup` (the tmux popup), both also autoloaded functions, and
  `ftb-zstyles` (the zstyle checker: `data/zstyles.tsv` and, for `:completion:`, `data/compstyles.tsv`).
- `man/`: `fzf-tab.7` is written by `just man` from `fzf-tab.7.in` and `data/zstyles.tsv`. A new zstyle
  needs a `@NAME` line in the `.in`; a test fails when the page is out of date. After a change to `ftb-zstyles`'
  switches, `just install` again: its man page and completions are copies, not links.
- `modules/`: the optional C module (`build-fzf-tab-module`: file colors, list sorting); `modules/patches/VERSION/`: what a zsh source needs
  to build. `lib/helpers/-ftb-module-rebuild` builds it in the background when `fzftab.c` is newer or zsh
  changed: after an edit to `fzftab.c`, the next new shell does it.
- `README` (not tracked, `.gitignore`): the man page zinit's z-a-man annex generates from
  `README.md`. The fork's zstyles are documented in README.md's "Fork additions".
- In fzf-tab's own code, call `ftb-fzf` and `ftb-tmux-popup` by name, never by path, or
  they run as a separate zsh without the completing shell's zstyles.

## Upstream

- Remotes: `origin` (this fork), `upstream` (Aloxaf). `master` is the fork's branch; the local
  `upstream` branch tracks `upstream/master`.
- `gh` without `-R` picks the parent repository (Aloxaf) in a fresh clone: run
  `gh repo set-default njhoffman/fzf-tab` once, and still pass `-R` on writes (`gh release create`).
- Check upstream now and then for new issues, PRs and commits (the recurring item in TODO.md has
  the last date and the commands), and read only: never comment, open PRs or file issues there.
- Keep upstream's files as upstream has them where the fork changes no behavior: no reformatting
  (8a8d275 reflowed `modules/Src/fzftab.c` and had to be undone), so merges stay clean.
- Sync by merging `upstream/master` into `master` (never rebase: `origin/master` is published).
  Resolve conflicts keeping the fork's features and upstream's fixes, and list each resolution in
  the merge commit.

## Versioning

- `VERSION` is upstream's release plus a fork counter as semver build metadata: `1.3.0+nj.N`.
  Every finished change bumps N, with an annotated tag `vX.Y.Z+nj.N` (upstream's `vX.Y.Z` tags are
  in the repository too; `lib/helpers/-ftb-version` reports `git describe --tags`). Merging a new upstream
  release moves the base and restarts N at 1.
- `CHANGELOG.md` (Keep a Changelog) records the fork's changes, not upstream's; `TODO.md` holds
  the fork's open work.
- Commit each finished change with its bump and tag; push only when asked.
