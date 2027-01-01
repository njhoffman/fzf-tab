# Changelog

Changes in the `njhoffman/fzf-tab` fork; upstream's are in
[Aloxaf/fzf-tab](https://github.com/Aloxaf/fzf-tab/commits/master). Format:
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions are upstream's release plus a
fork counter (`1.3.0+nj.N`, see CLAUDE.md).

## [Unreleased]

## [1.3.0+nj.128] - 2027-01-01

### Fixed

- With the C module, Tab no longer crashes zsh when an entry contains `$(NAME ...)` and NAME is an alias (`polybar-msg`'s example with `pgrep`).

## [1.3.0+nj.127] - 2026-12-31

### Added

- `min-candidates N`: zsh lists fewer matches than N itself, and the next Tab opens fzf-tab's list (upstream #96).
- `accept-suffix no`: no space after a picked match, for one command or all (upstream #521).
- `preview-disabled-tags`: no preview when every match has one of these completion tags.
- `show-single-after-trigger yes`: a `/` stops at every directory, also at one with a single entry (upstream #304).
- `prefix-mode-key`: lists again in the other `prefix-mode`, with the query kept.
- `print-query`'s key (Alt-Enter) while the prefix is edited closes the list and keeps the edited prefix.

### Fixed

- `--select-1` in `fzf-flags` no longer picks a lone match that fzf-tab lists on purpose.

## [1.3.0+nj.126] - 2026-12-31

### Added

- `ftb-zstyles` reports values that would do nothing: `prefix-edit-delay`, `align-descriptions` and `fzf-max-height` with a wrong value, `preview-plain` and `list-cache` with a function that is not there, `list-colors` as one string or without a color.

### Changed

- The C module sorts the list (`fzf-tab-sort-rows`): 10,000 rows in 70 ms where it took over a second. It is rebuilt by itself, for the next shell.
- `ftb-zstyles FILE` no longer runs the programs FILE calls by name, and stops after `--wait` seconds.
- With `prefix-mode word`, a word that no match has is completed whole: stacked switches (`tar -xz`) list what may follow them.
- Lines of thousands of words (`rm *` expanded) no longer slow every Tab; thousands of rows with one text no longer take seconds.

### Fixed

- The `_match` completer (`*tab`) inserts its match (upstream #155).
- `prefix-edit` leaves your own `enter` and `esc` bindings alone while the prefix is not being edited.
- A word with a newline is whole in the preview's `$word`.
- Control characters in a symlink's target are shown as such; a newline made two rows.
- `list-colors ''` means zsh's default colors without the C module too, and an empty `ln=` no longer counts as `ln=target` with it.
- A long `TMPPREFIX` no longer keeps the popup from opening; sockets left by killed shells are removed.

## [1.3.0+nj.125] - 2026-12-31

### Fixed

- `setopt numericglobsort`: files are listed as numbers, 2 before 10, as zsh lists them (upstream #224).
- `print-query ''` turns the key off. Enter was taken for it, and every pick inserted nothing.
- A group whose name has a newline: the name is one line now. Its second line was listed among the rows.
- A completion tag named `group` no longer hides its group from the counts, `desc-log`, `split-switches` and `combine-switches`.
- `ftb-zstyles` takes `active-group-style bold,italic` and a number such as `.5`, both of which work.
- The man page describes `module-rebuild`.

## [1.3.0+nj.124] - 2026-12-31

### Added

- From upstream's 21 commits of 2026-12-31, merged: CI on zsh 5.9.3 and a check that the built module loads. The fork had
  the other fixes already, but for the ones below.

### Fixed

- Tab with the cursor inside a word extends the common part first (`it|x` to `item|x` for `item1x` and `item2x`), then lists
  (upstream #611).
- A Tab widget that returns 0 whatever it did (Oh My Zsh's waiting dots) keeps zsh's own messages and list (upstream #613).
- Previews and `{_FTB_INIT_}` bindings: with a space in `TMPPREFIX`, or with `NO_UNSET`, `SH_WORD_SPLIT` or `SH_GLOB` set in
  `~/.zshenv`, they printed errors or had no variables. `$group` is empty, not unset, for a row without a group. On an empty list, or a row that is not fzf-tab's, they
  do nothing (upstream #612, #617).
- `--tmux` or `--popup` in `fzf-flags` opens no popup inside the popup, and one in a comment or a prompt of fzf's defaults
  is not taken for the option (upstream #621).
- MSYS and Cygwin: fzf's arguments are not rewritten as paths, and `/` is the `continuous-trigger` there too, not `//`
  (upstream #620). Not tried on such a machine.

### Changed

- `build-fzf-tab-module` builds zsh's `Src` only: no `man` or `nroff` is needed (upstream #618).

## [1.3.0+nj.123] - 2026-12-31

### Fixed

- One word with other text around it is a row of its own (upstream #624): man's `1 page` and `5 page` always gave `1 page`,
  and two matches that differ only in their suffix were one row.
- `dd if=dir/<Tab>`, `--file=dir/<Tab>` and the like: directories get their `/` and color, and the preview the right
  path (upstream #619).
- What was typed is the list's first query only when every row has it (upstream #614). A list whose rows leave it out
  (`prefix-hidden`, a completer's own texts, corrections of a typo) opened filtered to nothing, or to some of its rows.
- A row with color codes or control characters in its description can be picked; they are taken out of the row.
- The C module: a `^B` in a description made it read past its array, and a `compadd -Q` word with a lone quote printed errors
  in place of the list.
- `placement-toggle` and `placement-cycle` with `prefix-edit` and a preview: they closed the list.
- `prefix-mode word` completes files that start with a dot (`ls .ba<Tab>`).
- `prefix-edit-key` set to Ctrl-W, Ctrl-U, Alt-Backspace, Left or Home does that key's own work while the prefix is edited.
- `list-cache`: a list from the cache has the zstyles of its own context again (since nj.118 it had the general ones).

## [1.3.0+nj.122] - 2026-12-31

### Fixed

- Lists are sorted with their symbols in locales that skip them, such as `en_US.UTF-8`: `git`, `git:log`, `github`, where
  `github` stood among the `git:` rows and `git` near the end. Symbols in front of a name (`-a`, `--all`) still do not count.

## [1.3.0+nj.121] - 2026-12-31

### Fixed

- A directory whose name holds a tmux format ran it when the popup or a split opened: Tab in `#(cmd)` ran `cmd`, and in
  `a#{pid}b` the popup opened in `/`.
- With `ln=target` in list-colors and without the C module, a symlink's name was evaluated: listing one named `x$(cmd)`
  ran `cmd`.
- Completing inside a quoted command line (`sh -c "ls fi<Tab>"`, an alias's value) kept only the match: the rest of the
  command line stays now (upstream #615).
- `prefix-mode word` removed the typed word where fzf-tab does not complete: with `disabled-on`, without fzf, and for zsh's own
  widgets (`complete-word`, `list-choices`). Inside quotes the word is the last one of the command line there.
- `prefix-edit` changed the wrong part of the line with the cursor inside closed quotes.

## [1.3.0+nj.120] - 2026-12-31

### Changed

- `prefix-edit-delay`, when not set, is `no` in the popup, a split and a float: keys typed while those close and open again
  went to the shell. In the terminal it is still 2000, and a value that is set applies everywhere.

## [1.3.0+nj.119] - 2026-12-31

### Fixed

- Closing a pane while its popup list is open no longer leaves a tmux hook that fails with 127 at every later resize of the
  window.

## [1.3.0+nj.118] - 2026-12-31

### Added

- `prefix-mode word`: completes the line without the word being typed, which is only the query. `git com` lists all of
  git's subcommands, filtered by `com`.
- `prefix-edit`: the prefix is shown after the prompt, and Backspace with an empty query edits it in the list, for
  other completions without starting over. `prefix-edit-delay` and `prefix-edit-key` set when it completes and the key.

## [1.3.0+nj.117] - 2026-12-31

### Fixed

- The test for each group's order passes on zsh before 5.8, whose `compadd -o` takes no order.

## [1.3.0+nj.116] - 2026-12-31

### Fixed

- `ftb-zstyles` waits for the plugins zinit loads after the prompt. On a busy machine it could check a handful of zstyles
  and report no errors.

## [1.3.0+nj.115] - 2026-12-31

### Added

- `fzf-max-height`: how much of the terminal the list may take, in lines or percent, in place of two thirds.
- debug-key's page is saved as text too, for a bug report; its last line names the file.
- `fzf-tab-debug` with a numeric argument traces every fzf-tab function.
- `just test-fast`: the tests in parallel parts, in one or more locales.

### Changed

- Each group is listed in the order its completer asks for (`compadd -V`, `-o nosort`, `numeric`, `reverse`), so a
  `sort` zstyle for one tag works. Before, every group was sorted by name unless `sort` was off for the whole list.
- Long lists with descriptions line up faster (`align-descriptions`), and `desc-log` no longer reads the rows of groups it has.

### Fixed

- The list is as high as it needs to be: a border, a second group line or a preview below no longer takes rows from it
  while there is room. When the terminal gets taller, a list that did not fit grows.
- The `sort` zstyle's `match`, `numeric` and `reverse` turned sorting off.
- list-colors: `=PATTERN=COLOR` entries color files. With the C module, a file with a suffix alias keeps its
  pattern's color, and patterns match names with letters such as `ă`; without it, `sa` is known.
- A list opened again in another place, or after a resize, keeps the preview hidden when you hid it.
- help-key and debug-key show their page when no row matches.
- The keys page reads bindings with an argument in `[ ]`, `{ }` and fzf's other pairs, and the comment of a binding for several keys.
- The debug page no longer shows `$FZF_API_KEY`.
- Group names in wide characters line up in the group line.
- `ftb-tmux-popup` no longer runs a `tmux` or `cat` function of yours.

## [1.3.0+nj.114] - 2026-12-31

### Fixed

- The test suite runs past the popup width test on macOS, whose `sed` stops at text that is not UTF-8.

## [1.3.0+nj.113] - 2026-12-31

### Fixed

- Outside a UTF-8 locale the query no longer starts with part of a character the rows' names have in common.

## [1.3.0+nj.112] - 2026-12-31

### Added

- `help-key`: a key that shows the keys in force in the preview window, by what they do: fzf-tab's own and those
  of fzf's options that are not fzf's defaults. A comment above a `--bind` in fzf's options file describes it.
- `debug-key`: a key that shows what the list was made from there: the row and its match, the completion, the
  groups with their rows, the preview, the zstyles set for the list, fzf's state and the temporary files.
- `preview-plain`: a function names the rows whose preview has more than the row itself. The preview hides on
  the others and comes back on the next row that has more, in the layout it had, unless it was hidden by hand.
- `align-descriptions`: the descriptions of all groups start in one column.

### Fixed

- The command line keeps its syntax colors when the list is closed without a pick.


## [1.3.0+nj.111] - 2026-12-31

### Added

- `preview-fit-header`: the preview's `<N(...)` layout from `fzf-flags` is also used where the group names would
  not fit on one line beside the preview (`'--preview-window=right,50%,<40(down,30%)'`: right, else below).
- `description-prefix ''` shows descriptions with no separator (documented; it worked before).

### Fixed

- The group line wraps again when the terminal, a split or a float changes width, with the query, the cursor and
  the marked rows kept (fzf 0.71 or later); a popup, which opens again on a resize, wraps it for its new size. Names
  past the edge were cut before.
- In a split or a float narrower than the terminal the group line fits it.

## [1.3.0+nj.110] - 2026-12-30

### Changed

- Long lists open faster: the common prefix of the rows is found by search, not in a loop over them (82,000
  rows: 20 ms instead of 2 s).

### Fixed

- The query is no longer a prefix the rows do not share when one of them is empty, and rows with invalid
  UTF-8 give no `pcre_exec` error.

## [1.3.0+nj.109] - 2026-12-30

### Changed

- The color cycle leaves out only the colors `group-color-map` gives to groups of the list being shown. A
  pattern no group matches takes no color out, nor does `all` where the group line has no such name.

## [1.3.0+nj.108] - 2026-12-30

### Added

- The pattern `all` in `group-color-map` colors the group line's name `all`.

### Fixed

- A color `group-color-map` assigns is left out of the cycle whatever its attributes: `#00afaf bold` in a
  pattern still left `#00afaf` for other groups.

## [1.3.0+nj.107] - 2026-12-30

### Added

- The C module, once built, keeps itself up to date: a new shell that finds it older than its source, or
  built for another zsh, builds it in the background for the next shell. zstyle `module-rebuild`: `auto`
  (default), `ask` (the question it asked until now) or `no`.
- `just test-zsh VERSION...`: the test suite on old zsh versions, in docker.

### Changed

- Building the module again takes seconds, not a full configure and build of zsh, and needs no network: the
  two zsh 5.9 patches are in the repository. The new module replaces the old one only once it loads.
- list-colors patterns are matched against a file's name, as in zsh's own list, not its path (`disk*` now
  colors `sub/disk1`); one with a `/` is still matched against the path.

### Fixed

- A C module that cannot be loaded (after a zsh upgrade) printed errors and asked to rebuild in every new
  shell. One built for another zsh version is no longer tried.
- Words of a group that show the same text (`compadd -d`) were one row, and only the first could be picked.
- Directories get list-colors' `st`, `ow` or `tw`, and files only their group or others can run `ex`, with and
  without the C module, as in zsh's own list.
- `dircolors`' `*~` and `*#` in list-colors: the first colored every file, the second was an error without the
  C module.
- `bright-default` gave an escape code that is no color; it is an unknown word now, for `ftb-zstyles` too.
- With `setopt posix_strings` a pick inserted nothing.
- The test suite can no longer reach the tmux server it is started from.

## [1.3.0+nj.106] - 2026-12-30

### Added

- zstyle `list-cache FUNCTION`: a function of yours that can open a list saved before instead of
  completing (`-ftb-list-load`), and save a new one (`-ftb-list-save`), for completions that take long.

## [1.3.0+nj.105] - 2026-12-30

### Added

- End-to-end tests (`test/integration.ztst`): a shell in tmux with the real fzf, part of `just test`
  and CI; skipped where tmux or fzf is missing.

### Fixed

- A word listed in two groups, again: 1.3.0+nj.104's fix did nothing with the real fzf, which does not
  print the group's number. Such rows now end in invisible marks (in a UTF-8 locale).

## [1.3.0+nj.104] - 2026-12-30

### Added

- A switch's short and long forms with the same description are one row, `-h, --help  -- show help`,
  which inserts the long form. On with `split-switches`; zstyle `combine-switches` (long, short, no)
  picks the form or turns it off.

### Fixed

- zsh 5.3 to 5.7: a list of files whose names have no extension hung the shell, and on 5.3 no list
  opened at all.
- A word listed in two groups: picking it from the second one inserts it with that group's suffix and
  options, not the first one's.
- C module (rebuild it: `build-fzf-tab-module`): a `list-colors` color over 19 characters (a truecolor
  foreground and background) overwrote other colors; a pattern starting with a type's two letters
  (`node_modules*=31`, `dist=33`) was taken for that type; each list of files leaked memory.
- zsh 5.8 and older: a `list-colors` pattern starting with `=` made the list fail, without the C module.

## [1.3.0+nj.103] - 2026-12-30

### Removed

- The bundled zsh-ls-colors library: the one function fzf-tab used, for colors by file type without the
  C module, is in `-ftb-mode-color`, with the same colors.

## [1.3.0+nj.102] - 2026-12-30

### Changed

- The `-ftb-*` helper functions are in `lib/helpers/`; `lib/` keeps `ftb-switch-group` and the links to
  `scripts/` and `data/`. Shells opened before the update need to be opened again.

## [1.3.0+nj.101] - 2026-12-30

### Added

- The group header starts with `all`, active as the list opens: every group's rows. The next key goes
  from it to the first group, the previous key to the last. zstyle `group-all no` turns it off; the
  keys then go around the groups only.

### Fixed

- Switching groups with ten groups or more goes through them in the order of the header; it followed
  the group numbers as text (1, 10, 11, 2).
- A header of several lines wraps at the list's width when a preview is beside it, where names past
  the preview's edge were cut off. A tmux popup widens to fit the header, up to its maximum width.
- In a tmux popup that opens upward, the header's lines are in order, not bottom line first.
- `active-group-style` wins over `group-header-preset`, as documented; the preset's style was used.
- A first group name too long for the terminal no longer puts an empty line in the header.

## [1.3.0+nj.100] - 2026-12-30

### Fixed

- `split-switches` no longer takes commands whose names start with `-` for switches, as Tab at an
  empty prompt showed them.

## [1.3.0+nj.99] - 2026-12-30

### Changed

- `zstyles.tsv` and `compstyles.tsv` are in `data/`. `lib/zstyles.tsv` stays as a link, for tools that
  read it there.
- The code that builds the list and the popup is split into smaller functions, with the same lists and
  speed.

### Fixed

- `lib/ftb-fzf` and `lib/ftb-tmux-popup` are there again, as links to `scripts/`: shells opened before
  1.3.0+nj.98, and configurations that name those paths, keep working.
- `ftb-tmux-popup` as a function in a shell without fzf-tab follows a resize of the window too.

## [1.3.0+nj.98] - 2026-12-30

### Added

- `ftb-zstyles` checks the `:fzf-tab:` and `:completion:` zstyles a fresh shell sets: unknown styles,
  wrong values, invalid patterns, contexts that match nothing, and assignments that a later one
  replaces, each with its file and line. It also checks single files, or `zstyle -L` on stdin.
- `ftb-tmux-popup` with nothing piped in lists the files under the directory, as `fzf` does.
- `man fzf-tab`: the scripts, commands, contexts, preview variables and every zstyle.
- `just install` links `ftb-fzf`, `ftb-tmux-popup` and `ftb-zstyles` into `~/.local/bin`, with
  completions and man pages. `just uninstall` removes them.

### Changed

- The public scripts are in `scripts/`, not `lib/`. A path to `lib/ftb-tmux-popup` or `lib/ftb-fzf`
  needs changing; their names as functions are the same.
- `ftb-tmux-popup` outside fzf-tab follows `FZF_DEFAULT_OPTS`, unless `use-fzf-default-opts` is no.

### Fixed

- `ftb-tmux-popup` runs as a command, not only as a function of a shell with fzf-tab.

## [1.3.0+nj.97] - 2026-12-30

### Fixed

- Switching tmux panes while a list is still being built no longer types `IOIO` into fzf's query.
  With `focus-reporting restore`, focus reporting is now off from the Tab press until the
  completion is done, not only while fzf runs.
- With a preview and `prompt-group-color` or `prompt-group-label`, Escape no longer puts
  `_entry='[group name]'` on the command line, and `continuous-trigger` and `accept-line` keys
  are recognized again.
- The popup's width for lists of over 500 rows counts columns, not bytes: rows with accents, icons
  or CJK characters no longer make it too wide.
- C module: a symlink removed while its row is being colored no longer causes a write outside the
  buffer (rebuild with `build-fzf-tab-module`).

## [1.3.0+nj.96] - 2026-12-30

### Fixed

- Symlink rows, with or without the C module:
  - A relative target (`link -> notes.md`) is now found from the link's directory, so it shows in
    the target's colors, not the link's.
  - The module colored the target by the link's name; it now uses the target's own name.
  - A broken link's name is in `or` (`ln`'s color when unset), and its target in `or`.
  - The module no longer keeps an `or` color from an earlier `list-colors`, and no longer colors
    the target when `list-colors` is unset.
  - With `ln=target`, the zsh path now colors the link as its target.
  - The ` -> TARGET` arrow now always shows: the zsh path showed it only with `list-colors`, and
    dropped it with `LIST_TYPES` off.
- File rows' `LIST_TYPES` suffix without the C module:
  - Executables show `*`, and fifos, sockets and devices `|` `=` `#` `%`, as the module and zsh's
    own list do.
  - A symlink to a directory shows `@`, not `/`.
  - The module no longer adds a space after a plain file's name.

## [1.3.0+nj.95] - 2026-12-30

### Added

- A justfile: `just test` (both passes; one with `test-zsh` or `test-module`), `just lint` (the
  zsh sources' syntax), `just build-module` and `just version`.

## [1.3.0+nj.94] - 2026-12-30

### Fixed

- Without the C module, file colors follow zsh's own list and the module in two more cases: a
  type list-colors leaves out gets zsh's default (a directory without `di=` is 1;31, an
  executable without `ex=` 1;32), and an empty color (`di=`, `*.md=`) shows the file uncolored
  instead of falling through to later patterns or `fi` (an empty `di=` gave directories the
  `ex` color).

## [1.3.0+nj.93] - 2026-12-30

### Fixed

- print-query (Alt-Enter), and a query nothing matches, inserted whichever word sorted first in
  the list instead of the query whenever one sorted before it (`zzz` gave `alpha`); a query that
  does not fit the typed word now inserts nothing instead of a word.

### Added

- Tests for every zstyle that had none (fzf-bindings, fzf-bindings-default, fzf-pad,
  fzf-min-height, query-string, disabled-on, popup-pad, popup-min-size, popup-smart-tab,
  print-query), toggle-fzf-tab and the version string, and a test that fails when a zstyle in
  lib/zstyles.tsv is named by no test.

## [1.3.0+nj.92] - 2026-12-30

### Changed

- Without the C module, a file that several list-colors patterns match takes the first of them
  in the list, as the module and zsh's own completion list do (`*.gz` listed before `*.tar.gz`
  colors `a.tar.gz` as `.gz`). It took the longest extension, then any other pattern; a pattern
  given twice now keeps its first color.

## [1.3.0+nj.91] - 2026-12-30

### Fixed

- fzf's version is read once per shell again, not with `fzf --version` before every list
  (about 8 ms each), and the notice about an unusable temporary directory prints once per
  shell, not on every Tab.

## [1.3.0+nj.90] - 2026-12-30

### Fixed

- In a tmux popup, a query that matched nothing and was exactly `-n` or `-e` came back empty.

## [1.3.0+nj.89] - 2026-12-30

### Fixed

- Without the C module, a list-colors entry with an empty color (`*.md=`) or in complist's
  `=PATTERN=COLOR` form made completion fail ("bad set of key/value pairs").

## [1.3.0+nj.88] - 2026-12-30

### Fixed

- The C module colors file lists by extension through an index instead of trying every
  list-colors pattern on every file (5,000 files, 614 patterns: 680 -> 88 ms), with the same
  result. Rebuild the module (`build-fzf-tab-module`) to get it; an older build keeps working.

## [1.3.0+nj.87] - 2026-12-30

### Fixed

- Switching groups read backslashes in rows as escapes: a `\c` in a file name or description cut
  the list off there, and `\t`, `\e` or `\\` were rewritten.

## [1.3.0+nj.86] - 2026-12-30

### Fixed

- With `accept-line enter`, Enter on a query nothing matches ran the command line as it was,
  dropping the query. The query is inserted, then the line runs. Another `--expect` key inserts
  the query too (a back-trigger key still goes back).

## [1.3.0+nj.85] - 2026-12-30

### Fixed

- File lists with the C module open twice as fast: the module's rows held zsh's heap to the end of
  the list's build and slowed every step after it (5,000 files: 3.7-4.1 -> 2.3 s).
- Without the module, a file list's colors are found for all files at once, not by a call per
  file (5,000 files: 2.15 -> 1.8 s). Symlinks keep the per-file lookup.

## [1.3.0+nj.84] - 2026-12-30

### Changed

- With fzf's key bindings on Tab (`fzf-completion`), a word that does not end in fzf's `**`
  trigger runs zsh's completion widget directly, not through `fzf-completion` and the plugin
  wrappers around it: 6-17 ms less per completion round. `**` still opens fzf's finder.

## [1.3.0+nj.83] - 2026-12-30

### Changed

- A Tab that only inserts an unambiguous prefix no longer builds the list first (upstream PR
  #606): the groups are not split, reordered or styled for a list that never opens. group-log
  and desc-log now record a list's groups when it is built, not on such a Tab.

## [1.3.0+nj.82] - 2026-12-29

### Fixed

- Large file lists open faster without the C module: 5,000 files with icons, second colors and
  a full LS_COLORS, 3.75 -> 2.1 s. Rows are styled, given their icons and keyed with whole-array
  substitutions instead of a loop per row (row-source groups keep the loop).
- list-colors are looked up by a file's extension before the other patterns, and a symlink is
  the only file stat'ed twice (upstream PR #607). A name matching several extension patterns
  takes the longest (`*.tar.gz` over `*.gz`); before, whichever came first in the hash.

## [1.3.0+nj.81] - 2026-12-12

### Fixed

- Large lists without files open faster: their rows are built and styled with whole-array
  substitutions instead of a loop per row (12k rows: 660 -> 370 ms plain, 1.7 -> 1.1 s with
  description-style, description-prefix and second colors). File lists keep the loop.

## [1.3.0+nj.80] - 2026-12-12

### Fixed

- Large lists with `description-prefix` open in 1.7 s at 12k rows instead of 12 s (the map from
  shown text to row is filled in one assignment).
- Faster at 12k rows: `group-order`'s reorder (448 -> 129 ms), the prompt's group colors and label
  (111 -> 9 ms), and the list's words file for previews (105 -> 31 ms at 5000 rows).

## [1.3.0+nj.79] - 2026-12-12

### Added

- `popup-width-pad`: the new name of `fzf-tmux-width-factor` (cells added to the widest row to size
  the popup), which still works.

### Changed

- `group-header-brackets` and `group-header-preset` each take the other's words: `brackets`,
  `focus-brackets`, `no-brackets` in the first, `always`, `focus`, `none` in the second.

### Fixed

- Docs: `default` in a style is the default foreground (fzf's `fg`), and the list's words file is
  written for every list with a preview.

## [1.3.0+nj.78] - 2026-12-12

### Added

- `desc-log FILE`: once per group and command, the group's rows that have no description (GROUP,
  COMMAND, MISSING/TOTAL, up to 5 of the words, DATE), so tools whose completions lack their data
  show up. Files and directories are left out.

## [1.3.0+nj.77] - 2026-12-12

### Added

- `group-header-count`: each name in the header followed by how many rows its group has, dim
  (`commands 12`); switching groups keeps it after the active name.
- `prompt-group-label`: the highlighted row's group name before the prompt (`option > `), in its
  group's color with `prompt-group-color`, else dim.
- `show-after-unambiguous` (upstream #596): after inserting the matches' common prefix, the list of
  them opens; Esc keeps the prefix.

### Changed

- The default `group-order` puts groups of examples (`*example*`) last, after files.

## [1.3.0+nj.76] - 2026-12-12

### Fixed

- A file name with a space (`my file`) is no longer split by the second color
  (group-colors-secondary, a map's `STYLE | STYLE2`); and with one group and `single-group` without
  `color`, the second color goes along with the first.
- `ftb-tmux-popup` with `TMUX_PANE` set but no tmux to ask (no server, tmux failing or off PATH,
  `sudo -E`) runs fzf in place, as outside tmux, instead of failing with "command not found"; run on
  its own it finds `ftb-fzf` for that.

## [1.3.0+nj.75] - 2026-12-12

### Fixed

- group-order: a row whose PREFIX (or another field) is the word `group` moves with its group when
  the groups are reordered, and keeps its group's color.
- `ftb-tmux-popup` run on its own (`ls | ftb-tmux-popup`) no longer prints `REPLY=...` before fzf's
  output, and leaves no `line`, `popup_border_style`, `popup_border_color` or `use_fzf_default_opts`
  behind in the shell.
- `show-group brief` and `none` hide groups from the header only: group-log records their names,
  `group-color-map` and prompt-group-color find them, and a preview's `$group` is the group's name
  instead of `__hide__N`.

## [1.3.0+nj.74] - 2026-12-12

### Added

- `lib/zstyles.tsv`: every zstyle fzf-tab reads, with its kind, values, default, summary and
  origin (upstream or fork), for tools that edit them (fzx's settings mode). A test fails when the
  code reads a zstyle with no row, or a row names one the code does not read.
- `group-colors` and `group-colors-secondary` take style words as the other color zstyles do
  (`'bold red'`, `'#5fafff'`, `38;5;80`), besides escape sequences; a `group-colors` entry
  `STYLE | STYLE2` gives its group's second color too.

## [1.3.0+nj.73] - 2026-12-12

### Added

- `switch-group` takes a third key: it goes to the highlighted row's group, and from a group back
  to all of them, instead of stepping through the groups one by one.

## [1.3.0+nj.72] - 2026-12-12

### Added

- fzf-preview gets `$ftb_tag`, the zsh tag the row's match was added under (`commands`,
  `options`, `values`, `files`, ...), so a preview can tell a subcommand from a switch or a value
  without reading the group's name.

## [1.3.0+nj.71] - 2026-12-12

### Fixed

- A completer that leaves the directory in `$PREFIX` and shows only the names (carapace:
  `ls dir/<Tab>`) no longer opens with the query `dir/` and no matches: a query with a `/` that
  no row holds keeps only what follows its last `/` (upstream #601).

## [1.3.0+nj.70] - 2026-12-12

### Changed

- split-switches is faster on long lists: it returns at once when no row is a switch, and counts
  each group's switches with whole-list expansions instead of unpacking every row. An empty
  command-word Tab's 12,000 rows: 147 ms down to 39 ms.

## [1.3.0+nj.69] - 2026-12-12

### Fixed

- back-trigger keeps quoted words whole and stops at a command word after a separator:
  `git commit -m "fix the bug" --amen` goes back to `git commit -m `, not into the quote, and
  `ls; cd foo` stays instead of becoming `ls; `.

## [1.3.0+nj.68] - 2026-12-12

### Fixed

- A `description-prefix` other than `-- ` no longer breaks described rows: picking one inserted
  nothing, and its preview got an empty `$word`. The prefix changed the row's text, which picks and
  previews look the row up by.

## [1.3.0+nj.67] - 2026-12-12

### Fixed

- A `group-row-source` that runs past its timeout has its child processes killed on systems
  without `pgrep` too (containers without procps): the process tree is read from `/proc`. Before,
  only the source's own subshell was killed there, and its children ran on.

## [1.3.0+nj.66] - 2026-12-12

### Changed

- `split-switches` leaves a group of examples (its name `*example*`) whole: its rows are command
  lines, some of which start with a switch.

## [1.3.0+nj.65] - 2026-12-12

### Changed

- `$ftb_list_words` lines carry the word's group name as a fourth column, so a preview can tell
  one word in two groups apart (musicman's `context` as a filter and as an assignment).

## [1.3.0+nj.64] - 2026-12-12

### Added

- A second color per group: `group-color-map`'s `"STYLE | STYLE2"` and `group-colors-secondary`
  for the cycle. A name of several words (`recommend add`, the header's `docker command`) shows
  its words after the first in it; not after a comma (`-c, --context`).
- `description-prefix` (the text for zsh's `-- ` before a description) and
  `description-prefix-style`.
- `preview-colors` (roles of a preview's own, as `$ftb_preview_colors`) and `$ftb_list_words`
  (the list's words with their group colors), for previews that color help text by value.

### Fixed

- The active group's name in the header is found when a color sits inside it.

## [1.3.0+nj.63] - 2026-12-12

### Fixed

- In a bottom-up popup, keys that change the preview's layout (`change-preview-window`, such as
  fzfrc's alt-? cycle) put their `down` layouts above the list too.

## [1.3.0+nj.62] - 2026-12-12

### Added

- `split-switches`: a group holding both switches and other words (`docker <Tab>`: its commands
  and global switches in one group) gives the switches a group of their own, an options group
  already in the list or a new `switches` one; `group-order` places it.

## [1.3.0+nj.61] - 2026-12-12

### Added

- `back-trigger`: keys that take the command line back a word and complete there, the reverse of
  `continuous-trigger` (`musicman recommend <Space>` then back lists `musicman `'s
  subcommands again; in a path, back to the `/` before). Nothing is inserted, and it never goes
  past the command word.

## [1.3.0+nj.60] - 2026-12-12

### Fixed

- A popup above the cursor (bottom-up, the prompt on its last row) put a preview set to `down`,
  such as the `<40(down,...)` alternative, between the prompt and the command line; there it now
  opens above the list.

## [1.3.0+nj.59] - 2026-12-12

### Changed

- The first next-group key of a list goes to the second group: the all view, where a list opens,
  already shows the first group's rows first. The previous key, and later next keys, keep the ring.

## [1.3.0+nj.58] - 2026-12-11

### Fixed

- With `file-icon-command` set, a list with no file rows (systemctl units, options, processes) failed
  with "bad set of key/value pairs for associative array" and fell back to zsh's own list (since
  1.3.0+nj.53).


## [1.3.0+nj.57] - 2026-12-11

### Fixed

- Ctrl-C while the list is open (inline, popup, split or float) no longer leaves the list's files
  (`completions`, `compcap`, `groups`, `prompt`, `ftb_preview_init`) in the temp dir until the next
  completion.


## [1.3.0+nj.56] - 2026-12-11

### Added

- `group-row-source-timeout` (seconds, 2 by default, 0 for no limit): a group-row-source command that
  runs longer is killed with every process it started, and its group keeps its own rows, so a slow
  lister no longer hangs Tab.


## [1.3.0+nj.55] - 2026-12-11

### Fixed

- The resize relaunch no longer breaks popups and floats on fzf before 0.66 (its `--listen` there
  took the socket path as ADDR:PORT and fzf exited): it is used from 0.66 only, and the cursor is
  restored with `result` before fzf 0.74's `result-final`. A `FZF_API_KEY` in tmux's environment no
  longer makes the relaunch request fail.
- Ctrl-C in the completing pane while a split or float is open closes it, with its resize hook and
  files, instead of leaving an orphan fzf whose relaunch file a later completion took for a resize.


## [1.3.0+nj.54] - 2026-12-11

### Fixed

- A list reopened by a window resize, placement-toggle or placement-cycle no longer inserts its
  lone match on its own (fzf-flags' `--select-1`) or closes when nothing matches (`--exit-0`), and
  it starts with every group shown again instead of the switched-to group's state.
- placement-cycle from a placement not in `placements` (a widget's own) goes to the first entry.
- Splits and floats keep the list top-down; the cursor-relative layout and smart Tab bindings are
  the popup's.


## [1.3.0+nj.53] - 2026-12-11

### Fixed

- Long lists open faster: the row loop no longer slows with each row when file-icon-command or
  group-row-source is set (an empty command-word Tab over about 12k rows spent 2.5 s there), and the
  description pass, the group reordering, the query prefix and applying many picks are no longer
  quadratic.
- File icons show for rows without a group (no descriptions format), and a file name with a newline
  no longer shifts the icons of the rows after it.


## [1.3.0+nj.52] - 2026-12-11

### Changed

- CI's "test binary module" step runs only the module's pass (the step before it runs the pure-zsh
  one).


## [1.3.0+nj.51] - 2026-12-11

### Fixed

- The popup's width counts what fzf shows of a row: not the hidden group prefix, the NUL field
  separators or (past 500 rows) the newline; without perl, long lists are measured in zsh instead of
  falling back to the width factor alone.


## [1.3.0+nj.50] - 2026-12-11

### Fixed

- A temporary directory, plugin path or fzf/zsh path with a space (or other shell characters)
  broke group switching, the preview's init, the prompt color and the popup: they are quoted in
  the commands fzf and tmux run. A `)` in one still ends fzf's own `reload(...)`.


## [1.3.0+nj.49] - 2026-12-11

### Fixed

- list-colors' `fi` colors regular files without the C module too (the vendored ls-colors library
  gives them no mode color).


## [1.3.0+nj.48] - 2026-12-11

### Fixed

- With the C module, a row with an empty description was empty (now its word, as without the
  module) and a description with a newline split into dead rows (now joined).


## [1.3.0+nj.47] - 2026-12-11

### Fixed

- With the user's `ksh_arrays` (or `sh_word_split`) set, picking a candidate inserted nothing: the
  widget and apply now run without them.


## [1.3.0+nj.46] - 2026-12-11

### Added

- Previews get `$ftb_current`, the index in `$words` of the word being completed (zsh's `CURRENT`):
  with the cursor mid-line it is not the last.


## [1.3.0+nj.45] - 2026-12-11

### Fixed

- The macOS CI job (failing since nj.28): the test popup's stub rewrote a file with GNU `sed -i`,
  which BSD sed reads differently.

## [1.3.0+nj.44] - 2026-12-11

### Added

- A test runs the real fzf (`--filter`) with the arguments and rows fzf-tab gives it, so a flag fzf
  rejects or misreads fails; the Linux CI jobs install the current fzf for it.

## [1.3.0+nj.43] - 2026-12-11

### Fixed

- The tmux popup opens on tmux before 3.3 (Ubuntu 22.04's 3.2a): the border flags (`-b`, `-S`,
  from `popup-border-style` and `popup-border-color`) go only to tmux 3.3 and newer.

## [1.3.0+nj.42] - 2026-12-11

### Fixed

- `:completion:` styles are looked up in compsys's context shape: a command's `sort false`
  (`zstyle ':completion:*:*:git-checkout:*' sort false`) keeps the completer's order, and
  list-colors set with the `default` tag (`':completion:*:default'`) color the rows.

## [1.3.0+nj.41] - 2026-12-11

### Fixed

- Inside an open quote (`tst "a<Tab>` with abc1 abc2) the common prefix is inserted (`"abc`)
  instead of the picker opening: the unambiguous check left the opening quote on.

## [1.3.0+nj.40] - 2026-12-11

### Fixed

- A file with a backslash in its name (`a\b`) inserted nothing: the carapace unquoting no longer
  touches file words, which `_path_files` quotes itself, and the query from their common prefix is
  the name unquoted, as fzf matches it.

## [1.3.0+nj.39] - 2026-12-11

### Changed

- Group switching: all groups (every row, no group active, as the list opens) is a stop between
  the last group and the first: previous from the first group and next from the last go there,
  and next from there goes to the first group again.

## [1.3.0+nj.38] - 2026-12-11

### Changed

- `group-color-map`: a color a pattern assigns is taken out of `group-colors`' cycle, so no other
  group repeats it.

### Fixed

- Groups past the end of `group-colors` had no color: the cycle starts over (group N+T takes
  color N).

## [1.3.0+nj.37] - 2026-12-11

### Added

- `placement-cycle KEY` and `placements`: the open list moves to the next placement with its
  query: inline, popup, `split:DIR[,SIZE]` (a tmux pane) or `float[:SPEC]` (a floating tmux pane,
  tmux's new-pane), like fzx's placements.
- A popup or float reopens at the window's new size after a tmux window resize (once it has
  held 300 ms), with its query and cursor.

### Fixed

- `placement-toggle` with a key containing a glob character (`^`) never matched.

## [1.3.0+nj.36] - 2026-12-11

### Fixed

- `file-icon-command`: an icon goes only to its own file row, not to a row of another group with
  the same text (the builtin `.` took the folder icon of the local directory `.`).

## [1.3.0+nj.35] - 2026-12-11

### Fixed

- `file-icon-command`: a directory's path goes to the command with a trailing `/`, so prettypath
  shows the folder icon (it stats nothing by default and took directories for files).
- A colored file name keeps its color on the `/` after it: `list-colors` gave the suffix a reset
  of its own, and the `/` showed in fzf's own fg (red with `fg:1`). A name the command prints with
  the `/` it was given is used too.

## [1.3.0+nj.34] - 2026-12-11

### Added

- `group-log FILE`: each group name a list shows, with the command it came from, appended once to
  FILE. A color editor uses it to show every name there is to assign.

## [1.3.0+nj.33] - 2026-12-11

### Added

- `group-header-preset`: the header line's decorations named by dash-separated words.
  `focus-brackets-bold` puts brackets on the active group only, with spaces in their place on the
  others so nothing moves when you switch. `underline-brackets-bold` keeps them on every name.
  `group-header-brackets always|focus|none` and `active-group-style` override the preset.

## [1.3.0+nj.32] - 2026-12-11

### Added

- `file-icon-command` can color the file names too: a line `ICON<TAB>NAME` puts NAME, the name
  in the command's colors (prettypath's `%name%`), in place of the row's plain name, and the
  name's color carries on over a directory's `/`.

## [1.3.0+nj.31] - 2026-12-11

### Added

- `group-row-source PATTERN COMMAND ...`: the groups whose name matches show the rows COMMAND
  prints (`WORD<TAB>DISPLAY`, optional `<TAB>HEADER`), matched by the word each row inserts.
  Picking a row still inserts its own match, and a lone group's header line shows the column
  titles. The preview finds the row's match and gets `$ftb_row_source`.

### Changed

- The test stub for fzf (`test/select`) prints a selection without its colors, as fzf does.

## [1.3.0+nj.30] - 2026-12-11

### Added

- `file-icon-command`: a command that prints an icon for each file row's path
  (`prettypath --format=%icon%`). It runs once per list, and each icon goes before its row's
  name, outside what the query matches.
- `default` as a color name in styles (`group-color-map`, `description-style`).

## [1.3.0+nj.29] - 2026-12-11

### Added

- `group-order`: the groups in the order of name patterns. When nothing else sets an order,
  commands come first, then options, then the other groups, with files and directories last.
- `group-color-map PATTERN STYLE ...`: colors by group name (`'*command*' '#00d7af'
  '*option*' '#005fff'`), the first matching pattern winning over `group-colors`' colors by
  place. Styles take `#rrggbb`, 256-color indexes, color names
  and attributes. Previews get the map as `$ftb_color_map`.
- `description-style`: the ` -- description` part of a row in its own style (`gray italic`).
  Previews get it as `$ftb_description_style`.
- `prompt-group-color`: the prompt, with fzf's own symbol, takes the color of the highlighted
  row's group.
- `placement-toggle KEY`: reopens the list, with its query, in the other place (tmux popup or
  fzf in the terminal). `FZF_TAB_PLACEMENT=popup|inline` picks the place for one completion.
- `popup-layout horizontal|vertical` (or `right`, `left`, `up`, `down`): where the popup puts
  the preview. It replaces the position of an inherited `--preview-window`, and any `<N(...)`
  alternative it has, and keeps the rest.

### Fixed

- With the C module, the last group got no color when there were exactly as many groups as
  `group-colors` (an off-by-one that upstream has too).

## [1.3.0+nj.28] - 2026-12-11

### Fixed

- The tmux popup (`fzf-command ftb-tmux-popup`) matched no query: it added a second
  `--delimiter` with literal quotes in it, which overrode the real one. Run on its own,
  `ftb-tmux-popup` keeps the caller's flags (`-n 2..`) again.
- A `{}`, `{q}` or `{1..3}` on the command line no longer reaches fzf's preview command, where
  fzf replaced it with the highlighted row, unquoted, and the preview shell ran it
  (`find . -exec ls {} \; <Tab>`). The preview sources its setup from a file instead.
- The popup drops only `--height` and `--layout` flags themselves, not any flag that mentions
  them (a `--preview` running `eza --layout=...` was cut short).

## [1.3.0+nj.27] - 2026-12-11

### Added

- The preview gets `$ftb_context`, the completion context of the highlighted row's match
  (`complete:-command-:` for the command word, `complete:git:options`, ...), so a preview can tell
  a command word from a subcommand or an option with the same name.

## [1.3.0+nj.26] - 2026-12-03

### Fixed

- A candidate in several groups (an alias and a command of the same name) gets its own group's
  `$group`, `$word` and `$realpath` in the preview and in execute bindings, not those of the
  first group with that name (upstream #263). A row with no completion behind it leaves them
  empty instead of printing "bad set of key/value pairs for associative array" (upstream #336).
- `preview-dump parameters` no longer reads `RANDOM` or `SRANDOM`: reading `RANDOM` stepped the
  shell's generator, so a seeded sequence changed each time the list opened.
- The preview-dump test runs on zsh 5.3 (CI's oldest), which cannot autoload a function by path.

## [1.3.0+nj.25] - 2026-12-03

### Added

- `preview-dump` zstyle (`aliases`, `functions`, `parameters`): fzf-preview runs in a zsh of its
  own, which has none of the completing shell's aliases, functions or unexported parameters. The
  styles it names are written to fzf-tab's temporary directory when the list opens, as
  NUL-separated records, and the preview finds them through `$ftb_dump_aliases`,
  `$ftb_dump_functions` (with `$ftb_dump_functions_source` and `$ftb_dump_fpath`) and
  `$ftb_dump_parameters`. They are removed when the list closes. Parameter values are cut to 300
  characters or 100 elements, `typeset -H` values are left out, and so are the locals of
  completion itself. All three take about 60ms with 8000 functions and 1700 parameters.

## [1.3.0+nj.24] - 2026-11-27

### Changed

- The first group switch goes to an end of the list: the next-group key (`switch-group`'s second)
  selects the first group, the previous-group key the last. Every group's rows show until then, so
  both used to jump to the second group, as upstream does.

## [1.3.0+nj.23] - 2026-11-27

### Added

- `group-header-style` gives every name in the header line attributes of its own (`bold`, `dim`,
  `italic`, `underline`, `reverse`), without touching the candidate rows that share
  `group-colors`; `dim` sets the other names off from the active one.

### Changed

- The active group's name drops dim (SGR 22 before its `active-group-style`), so a dim group color
  or `group-header-style dim` no longer dims it too.
- `group-header-layout compact` puts one space on each side of each name: two between names.

## [1.3.0+nj.22] - 2026-11-27

### Added

- `group-header-layout compact` puts one space after each group name in the header line instead
  of columns as wide as the longest name (default `columns`; `group-header-align` applies to
  columns only).

## [1.3.0+nj.21] - 2026-11-27

### Added

- `group-header-align center` centers each group name in its column of the header line (default
  `left`, as before).

### Fixed

- The active group's header gets its `active-group-style` decoration. A comma-separated value
  (`bold,italic`, as this README showed) was dropped whole, which left no style at all; both
  `bold,italic` and upstream's `bold italic` work now.
- The decoration also applies to group names with brackets or other pattern characters, such as a
  `'[%d]'` descriptions format gives (`[alias]`); they never matched.

## [1.3.0+nj.20] - 2026-11-27

### Added

- `active-group-style` takes any comma-separated combination of `bold`, `italic`, `underline` and
  `reverse` (`reverse,italic`, `bold,underline,reverse`, ...), with `none` overriding the rest;
  before, only a fixed list of pairs worked. Upstream PR #582's code, with the fork's `italic`.

### Changed

- More tests for the unambiguous fast path: case twins that differ before the last path segment
  (`A/xaaa`, `a/xaaa`), and upstream PR #605's two unclosed-quote cases. The twins tests now run
  with zsh about to insert, as in the upstream report, so the fast path's checks really run.

## [1.3.0+nj.19] - 2026-11-26

### Added

- `FZF_TAB_NO_MODULE=1`, set before fzf-tab loads, keeps a built C module unloaded (the pure zsh
  path). The test runner runs each test file without and then with the module when it is built.

### Changed

- `modules/Src/fzftab.c` is upstream's file again: the fork had only reformatted it, which made
  every upstream change to the module a merge conflict. No change in behavior.
- CI uses `actions/checkout@v5` and runs the tests on macOS too.
- README.md says it is the fork (badges point at the fork's CI), describes `popup-max-height` as
  bounding the list's rows (the popup adds 4), and says what `use-fzf-default-opts` covers
  (`FZF_DEFAULT_OPTS_FILE` too) and that `--history` and `--preview` are always turned off.

## [1.3.0+nj.18] - 2026-11-26

### Fixed

- Sourcing fzf-tab a second time (`source ~/.zshrc`, a plugin reload) with the C module loaded no
  longer reports the module out of date and asks to rebuild it.
- fzf-tab's temporary directory (`${TMPPREFIX:-/tmp/zsh}-fzf-tab-$USER`), whose files previews,
  bindings and the popup source, must be your own, mode 700 and not a symlink. One that someone
  else owns (created first on a shared host) or a symlink is not used: fzf-tab moves to
  `$XDG_RUNTIME_DIR/fzf-tab` with a notice, or stops with a message when that is unset. Your own
  directory made with the umask by earlier versions is made 700. `fzf-tab-debug`'s logs go there
  too.
- The tmux popup is placed correctly below a one-line status bar at the top (tmux reports it as
  `on`, which counted as 0 lines).
- `ftb-tmux-popup` on its own (`ls | ftb-tmux-popup`) reads `fzf-tmux-width-factor`, with its
  default of 5; it used 0.
- `disable-fzf-tab` puts Tab and `^X.` back in both the emacs and viins keymaps, as it found them,
  and forgets the saved `list-grouped` setting (a misspelled name kept it).
- Without fzf on `PATH`, Tab is zsh's own completion menu, with a one-time notice, instead of
  failing with "command not found: --ansi". `ftb-fzf` and `ftb-tmux-popup` say "fzf not found on
  PATH" and return 127.

## [1.3.0+nj.17] - 2026-11-26

### Fixed

- Switching tmux panes with the completion list open no longer types an I or O (focus events)
  into fzf's query or, with the popup, onto the command line: fzf-tab turns the terminal's focus
  reporting off while fzf runs. Since 1.3.0+nj.9 fzf-tab runs the fzf binary directly, past the
  `fzf` shell function that used to do this.

### Added

- `focus-reporting restore` turns focus reporting on again after fzf, for a shell that keeps it
  on at the prompt (the default, `off`, leaves it off).

## [1.3.0+nj.16] - 2026-11-25

### Fixed

- With the C module loaded, carapace's doubly quoted words are inserted with one backslash too:
  1.3.0+nj.5's fix (upstream PR #584) ran in the zsh loop that the module's
  `fzf-tab-compcap-generate` replaces, so it never applied there. The words are cleaned before
  either path stores them; the suite passes with and without the module.

## [1.3.0+nj.15] - 2026-11-22

### Removed

- `util.zsh` (logging helpers nothing called; `fzf-tab-debug` keeps its per-user log directory
  itself), the empty `fzf-tab-complete-popup` widget, and the commented-out log calls and
  leftover lines in `lib/-ftb-fzf` and `lib/ftb-tmux-popup`.

## [1.3.0+nj.14] - 2026-11-22

### Fixed

- Messages from `_message` and `compadd -x` stay visible when completion finds nothing and the
  Tab widget still returns 0 (a wrapper that ends in `zle redisplay`): fzf-tab's apply step
  cleared zsh's list that holds them (upstream #604, its suggested fix; the warnings test now
  clears the list before its `clear-screen`, which redrew it into the log a second time).
- Temporary files of shells that died while fzf was open are removed the next time fzf-tab uses
  its directory: files whose PID suffix is no running process of yours.

## [1.3.0+nj.13] - 2026-11-22

### Fixed

- Completions with an `fzf-preview` work again: since 1.3.0+nj.9 the preview command was also
  passed to fzf as an argument of its own (`${fzf_preview:---no-preview}` is the preview when
  there is one), and fzf stopped with `unknown option: ...`. `--no-preview` is added only when
  there is no preview; the preview test checks fzf's arguments for it.

## [1.3.0+nj.12] - 2026-11-22

### Fixed

- `fzf-command` other than `fzf` and `ftb-tmux-popup` (`sk`, an fzf with flags) runs as
  configured again; since 2025-08 the fork replaced every one with `ftb-fzf`, which runs
  `$commands[fzf]`. The default `fzf` still goes through `ftb-fzf`.

## [1.3.0+nj.11] - 2026-11-22

### Fixed

- Switching groups works when two groups share a color: the list keeps a hidden group number
  for the filter and the header style (upstream #581, PR #585, cherry-picked with its tests).
- A `compadd -x` message with spaces is passed as one argument; unquoted, the words after the
  first became matches. Upstream PR #592's version (`$_mesg[2]`) drops the message: `_mesg` is
  an associative array keyed `-x`, so this uses `${_mesg[-x]}`.
- fzf inside the tmux popup no longer opens a popup of its own when fzf's defaults carry
  `--tmux`/`--popup` (upstream #587): `--no-tmux` is added then, also for a defaults file, where
  upstream PR #588 only edits the variable.

## [1.3.0+nj.10] - 2026-11-22

### Fixed

Upstream fixes, cherry-picked:

- `$realpath` and `$word` reach execute bindings, and fzf-tab's own `lib/` comes first in `fpath`,
  so another fzf-tab copy's helpers are never autoloaded instead (PR #577).
- Loading no longer registers an autoload stub named `--` (#593, PR #598).
- The external `sort -u` fast path is used only with GNU sort; BSD sort dropped candidates that
  differ only in CJK characters (#602, PR #595).
- `build-fzf-tab-module` uses `builtin cd`, so a `cd` function (zoxide) cannot break it (PR #594).

### Added

- A test that runs a preview as fzf does (`{f}` a file of the row) and checks `$word` and
  `$realpath`; the tmux stub now keeps the rows and fzf-tab's temporary files for it.

## [1.3.0+nj.9] - 2026-11-22

### Fixed

- fzf's defaults file (`$FZF_DEFAULT_OPTS_FILE`) follows `use-fzf-default-opts` like
  `$FZF_DEFAULT_OPTS`: without it fzf-tab ignores the file too (upstream PR #505 cleared only
  the variable, as fzf-tab did). With it, two options that cannot work on fzf-tab's rows are
  turned off on the command line, where `fzf-flags` can turn them on again: `--history` (completion
  queries filled fzf's search history) and `--preview` where no `fzf-preview` applies (a
  `--preview` from the defaults got fzf-tab's NUL-separated row for `{}`, not a path). In the tmux
  popup as well.

## [1.3.0+nj.8] - 2026-11-22

### Fixed

- With `complete_in_word`, Tab inside a word with several matches (`ls ab|x`) opens the picker:
  the fast path compared zsh's common string with the part of the word before the cursor only,
  so it took the whole word for something new to insert, did nothing, and did it again on the
  next Tab (upstream #603). The comparison includes the part after the cursor now; 1.3.0+nj.7's
  check already sent this case to the picker, and the test covers both.

## [1.3.0+nj.7] - 2026-11-22

### Fixed

- Tab no longer inserts a common string that no candidate has. fzf-tab's unambiguous fast path
  took zsh's `compstate[unambiguous]` as it came, but with matchers it can be a string no
  candidate starts with or contains; it now opens the picker in those cases instead:
  - the typed word is already longer than the common string (`dir/` became `dir`), or the string
    starts no candidate (substring matchers fabricated `fforgejo-actions`; carapace's doubly
    quoted words gave `my\\ ` for `my\ file.json`) (upstream PR #597);
  - subsequence matchers produced a string not found in every candidate (upstream #560, PR #576);
  - case-insensitive matchers with candidates that differ only by case (`xaaa`, `Xaaa`) inserted
    one of them (upstream #589, PR #600).

  The three upstream PRs patch the same lines; their checks are combined in
  `-ftb-unambiguous-safe`, with their tests.

## [1.3.0+nj.6] - 2026-11-22

### Fixed

- Upstream's changes to `fzf-tab.zsh` are back. The 1.3.0+nj.1 merge took the fork's whole file
  where only a blank line conflicted, dropping what upstream had changed in it since 2023: the
  `_approximate` fixes (#554, #568: corrections showed zsh's own menu), the SIGCHLD workaround
  for zsh's non-reentrant pattern buffer, cygwin's `//` trigger (#531), the subshell-free
  `-ftb-compadd` (#514) and the rest. Merged again three-way; only the fork's own changes differ
  from upstream now.

## [1.3.0+nj.5] - 2026-11-22

### Fixed

- A file picked from a carapace completion is inserted with one backslash before a space
  (`my\ file.json`), not two: carapace hands `compadd -Q` words quoted twice, and fzf-tab put
  them on the line as they were. Upstream PR #584, with a test.

## [1.3.0+nj.4] - 2026-11-22

### Fixed

- The tmux popup's zstyles apply again: since 2025-08-02 `lib/-ftb-fzf` ran `ftb-tmux-popup` (and
  `ftb-fzf`) by path, as a separate zsh that sees none of the completing shell's zstyles, so
  `popup-border-style`, `popup-border-color`, `popup-max-height`, `popup-max-width`,
  `popup-smart-tab-bindings`, `use-fzf-default-opts` and `fzf-tmux-width-factor` all fell back to
  their defaults. They are autoloaded functions and are called by name again, as upstream does.
- `fzf-tab-debug` writes its trace to `${TMPPREFIX:-/tmp/zsh}-fzf-tab-$USER/debug-PID-N.log` (the
  per-user directory fzf-tab already uses, created with mode 700), not
  `/tmp/fzf-tab/-PID-fzf-tab-N.log` in a directory that might not exist.

### Added

- README.md documents the fork's zstyles (continuous-trigger keys, active-group-style values, the
  popup options).
- Tests for the popup options (a stub tmux records `display-popup`'s arguments), including one
  through a real completion.

### Removed

- `README`, the man page zinit's z-a-man generates from README.md, is no longer committed
  (`.gitignore`); z-a-man still writes it locally.

## [1.3.0+nj.3] - 2026-11-22

### Fixed

- `util.zsh` no longer forks `date`: it ran `$(date +%s)` whenever it was sourced, which was at
  every shell start and, since `lib/-ftb-fzf` sourced it again, at every completion. Times come
  from `$EPOCHSECONDS` and the `strftime` builtin. `lib/-ftb-fzf` no longer re-sources it (the
  plugin loads it once in the same shell), and `lib/ftb-tmux-popup` no longer sources it on every
  popup (its logging calls are commented out).

## [1.3.0+nj.2] - 2026-11-22

### Added

- `continuous-trigger` takes several keys (`zstyle ':fzf-tab:*' continuous-trigger / ' '`): fzf
  expects them all, and any one accepts the selection and completes again. A space accepts it as
  an argument and completes the next one: after a directory (`dir/`) it adds the space instead of
  going into the directory, which `/` still does. After a space, a next argument with a single
  candidate is not inserted: completion stops with the cursor after the space.

## [1.3.0+nj.1] - 2026-11-22

The fork's first versioned release: its changes since it branched (upstream 6aced3f, 2023),
merged with upstream's master at 24105b1 (v1.3.0 and 3 commits).

### Added

- tmux popup options: `popup-border-style`, `popup-border-color`, `popup-max-height`,
  `popup-max-width`, `popup-smart-tab-bindings` (the tab/btab bindings when the popup opens above
  the cursor), `fzf-tmux-width-factor` (added to the candidates' width).
- `use-fzf-default-opts` (upstream's) applies to the tmux popup too.
- `lib/ftb-fzf`, the fzf wrapper the non-popup path runs; `util.zsh` logging helpers.
- `active-group-style` accepts `italic` and `bold,italic` (the fork drew the active group header
  bold italic before upstream's option existed).

### Changed

- Synced with upstream master (24105b1), except `fzf-tab.zsh`, whose upstream changes were lost
  in the merge (restored in 1.3.0+nj.6): the preview setup comes from upstream's
  `lib/-ftb-preview.tpl`, which still exports `word` as completion inserts it (quoted), as the fork
  did; group switching uses upstream's `active-group-style`; the `dd` query workaround is gone, as
  upstream removed it.
- The C module's source is reformatted.
- Debug traces go to `/tmp/fzf-tab/` (`__LOGDIR`).
