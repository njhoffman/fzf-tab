# TODO

Open work on the `njhoffman/fzf-tab` fork.

Reviewed: 2026-12-31

Categories: bug feature refactor docs test chore perf

Scanned 2026-11-22: upstream's 88 open issues and 27 open PRs (the fork has issues off and no PRs).
Rescanned 2026-12-03 against what nj.20-25 added (group headers and switching, preview-dump): the
same 88 and 27, none new; the items below came out of it.
"Merges cleanly" means `git merge-tree` of the PR against master had no conflicts that day.

## Upstream overlap

- [ ] **Check upstream for new issues, PRs and commits.** (p3) [chore] (added 2026-11-22) Recurring, every week or
  two. Last checked 2026-12-30, in the evening: two new commits, #594 (`builtin cd` in the module's build)
  and #598 (`autoload --` before its operands, issue #593), both here already, test included, and merged;
  the PRs below, #606-#609 among them, all still open. Before that, 2026-12-29: 87 open
  issues, 31 open PRs. New since 2026-12-11: PRs #606-#609 (2026-12-17, one author,
  perf and load order; each has an item below or in the perf items) and a comment on #596 (about the
  `/` trigger, nothing for the fork). The `upstream` remote and branch were missing from this clone
  that day and were added back (`git remote add upstream https://github.com/Aloxaf/fzf-tab`;
  `git branch --track upstream upstream/master`). `git fetch upstream; git log
  master..upstream/master`; `gh issue list -R Aloxaf/fzf-tab --search "updated:>DATE"` and the
  same for `gh pr list`. Add an item for each one that affects this setup, merge new commits as
  CLAUDE.md says, then update the date here. Never comment, open PRs or file issues upstream.
  Open upstream PRs the fork already carries (re-checked 2026-11-27, all still open): when one
  merges, take upstream's version in the sync and drop the fork's copy. #543 (`popup-max-height`,
  `popup-max-width`), #523 (`popup-smart-tab-bindings`), #542 (the `--style` height adjustment),
  #582 (`active-group-style` combining and `reverse`; the fork adds `italic` to it), #597 and #603
  (in `-ftb-unambiguous-safe` and the fast-path check), #605 (its tests only), #607 (taken in nj.82;
  `lib/-ftb-colorize` keeps the fork's `fi` line after its `-ftb-color-by-name`), #606 (nj.83).
  Checked and set aside 2026-12-03: #205 and PR #236 (the prompt moves up after a completion with
  no matches, or on each continuous `/`, with multi-line prompts) do not happen with `~/.shell`'s
  two-line p10k prompt (no-match twice, `/` and Esc in a tmux probe, the prompt row unchanged);
  #394 and PR #499 (an alias's definition in `$desc`) are covered by `~/.shell`'s
  `fzf-tab-preview`, which shows the definition and what it runs.

- [x] **Insert an unambiguous prefix before building the list (upstream PR #606).** (p3) [perf] (added 2026-12-29) (done 2026-12-30 00:00)
  `fzf-tab.zsh` runs `-ftb-generate-complist` (line 225) before the unambiguous fast path (line 272) that
  returns without opening fzf, so a Tab that only inserts a prefix still builds, styles and sorts every
  row. #606 moves the check first (3,000 branches: 724 -> 576 ms upstream). The fork's copy needs its
  own guards kept: #597/#603's `-ftb-unambiguous-safe`, the same-word collapse, and show-after-unambiguous.
  Done (nj.83): the check runs before split-switches, group-order and the list (with the fork's
  `$SUFFIX$ISUFFIX` and `-ftb-unambiguous-safe` kept, and #606's distinct-word count for the collapse);
  group-log and desc-log no longer see such a Tab. The work skipped is the whole build: 2.1 s at 5,000
  files without the module.
- [x] **Tab runs through autosuggestions' and fzf's wrappers on every completion.** (p3) [perf] (added 2026-12-29) (done 2026-12-30 00:09)
  Checked in a fresh `zsh -il` that day: `_ftb_orig_widget` is `fzf-completion` (fzf's key bindings bind
  Tab before fzf-tab loads), and `.fzf-tab-orig-fzf-completion` is a copy of
  `_zsh_autosuggest_bound_1_fzf-completion`, whose `expand-or-complete` is fast-syntax-highlighting's
  wrapper: each fzf-tab round runs both plugins' hooks inside the completion. Upstream PR #609 handles
  this for compinit's own widgets only (`builtin` or `user:*` named in `compinit_widgets`), so it does
  not change this setup. `fzf-completion` is what keeps fzf's `**` trigger working under fzf-tab, so
  dropping it is a decision for `~/.shell`, not a fix: measure what the wrappers cost first, then
  choose between copying the builtin (losing `**`) and an `**` check in fzf-tab itself.
  Measured 2026-12-30 in a fresh `zsh -il` (20 calls each, per call): no match, 51.6 ms through the
  copied chain against 34.5 ms through `.expand-or-complete` itself; `ls /usr/share/zon`, 23.5 against
  17.8 ms. `fzf-completion` alone costs the same as the chain (52.0, 26.2 ms): the time is
  fzf-completion's and fast-syntax-highlighting's `expand-or-complete` wrapper under it, not
  autosuggestions'. 6-17 ms per completion round.
  Done (nj.84), the fork's choice of the three: `enable-fzf-tab` makes `.fzf-tab-direct-WIDGET` from
  `$fzf_default_completion` when Tab was `fzf-completion` and the trigger is not empty, and
  `-ftb-orig-widget` runs it for a word not ending in the trigger. Checked in a probe shell: Tab on a
  plain word through the builtin, `ls al**` the same as before.

## Deep scan (2026-12-11, second pass)

Measured on charon: an empty command-word Tab in `~/.shell` (12.3k rows, C module) took 3.1 s, 2.6 s of
it in `-ftb-generate-complist`.

## Deep scan (2026-12-12)

Three read-only reviews (core code, the preview and config in `~/.shell`, features/docs/upstream), with
repros on a copy of the repo. Upstream: nothing new since 2026-12-11 (still 24105b1, 87 issues, 27 PRs).
Fixed at once in `~/.shell`: help previews ran for any `CMD-*` command (0.234.1), and the examples group
stopped a single match from completing (0.234.2).

### Core (`fzf-tab.zsh`, `lib/`)

- [x] **File lists still go through the per-row loops.** (p3) [perf] (added 2026-12-12) (done 2026-12-29 23:58) With icons, row-source
  displays or file rows, both loops in `lib/-ftb-generate-complist` run per row (a file's `-d` test and
  colors stay per row; its icon and second-color steps need not). The heap note above may apply there.
  Upstream PRs #607 and #608 (2026-12-17) cover part of it: `-ftb-colorize` runs a second `zstat` on
  every file, not only symlinks, and matches every list-colors pattern against every name (5,000 files:
  562 -> 353 ms upstream); the compcap entries of a list with no descriptions are appended one at a
  time (`fzf-tab.zsh` line 141). Take their changes in a form that merges cleanly when they land.
  Done (nj.82), without the C module, which this checkout had not built that day: 5,000 files with
  `~/.shell`'s zstyles (615 LS_COLORS patterns, prettypath icons, second colors) 3.75 -> 2.1 s, the same
  rows and row map as the loops (12 style variants and the 5,000 files compared). #607 taken as it is
  (3.75 -> 2.65 s); the display, icon gathering and the second-color file-row keys whole-array; a
  list with no " -- " anywhere skips the pattern that finds the first one. #608 not taken: the fork's
  compcap loop is not where a file list's time goes.
- [x] **A file list's colors are still found one file at a time.** (p3) [perf] (added 2026-12-29) (done 2026-12-30 00:14) Without the C
  module, `-ftb-colorize` runs once per file row in `lib/-ftb-generate-complist`'s build loop: 5,000 files,
  about 650 ms of the 2.1 s left (`zstat`, the vendored `fzf-tab-lscolors::from-mode`, and
  `-ftb-color-by-name`, each a function call per file). Doing it whole-array means classifying the
  modes (su, sg, sticky, other-writable, broken links) without the vendored library, a bigger change
  with its own risk; building the module (`build-fzf-tab-module`) removes this loop.
  Done (nj.85), without replacing the vendored library: one `zstat -L -N` over every path, `from-mode`
  once per distinct mode, then `-ftb-color-by-name`'s lookups over the whole list; symlinks, and every
  row when a path cannot be stat'ed, keep `-ftb-colorize`. 5,000 files: 2.15 -> 1.8 s, the same rows (14
  variants, a missing file and `fi` among them). Found on the way: with the module the same list took
  3.7-4.1 s, its builtin's heap held to the end of the function slowing every later step; it runs in
  a function of its own now (2.3 s).
- [x] **The C module colors a file list slower than the zsh path.** (p3) [perf] (added 2026-12-30) (done 2026-12-30 00:41) With
  `~/.shell`'s 615 LS_COLORS patterns, `fzf-tab-candidates-generate` takes 865 ms for 5,000 files against
  703 ms for the zsh build loop (with #607's lookup by extension): `modules/Src/aloxaf/fzftab.c` matches
  every pattern against every name. An extension index in C, as #607 does in zsh, or upstream's take on
  it; upstream's file, so a change there is one to offer upstream's way of working, kept minimal.
  Done (nj.88): `modules/Src/fzftab.c` indexes the plain `*.EXT` patterns (ASCII, no pattern characters)
  by extension, the first in the list kept for each, and tries the other patterns in list order up to
  the first extension match: the same pattern wins as before. 5,000 files, 614 patterns: 680 -> 88 ms;
  the old and new modules' rows identical for six list-colors orders (`*.gz` before and after
  `*.tar.gz`, a non-extension pattern first, a duplicate, hidden, upper-case and bracketed names).
  A module built before nj.88 keeps working, slower: `build-fzf-tab-module` (its version is unchanged,
  so no rebuild prompt).
- [x] **The module and the zsh path color a name several patterns match differently.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 01:09)
  The module takes the first matching pattern in list-colors' order (`*.gz` listed before `*.tar.gz`
  colors `a.tar.gz` as `*.gz`); the zsh path (#607's `-ftb-color-by-name`) takes the longest extension,
  then the other patterns (`*.tar.gz`; `*README*` before `*.md` loses to `*.md` for `README.md`).
  Before #607 the zsh path took whichever key came first in its hash. `ls` (GNU) takes the last match.
  Pick one rule for both (the module's list order is cheapest to match in zsh with the index's idea),
  then a ztst case with a conflict that both passes check.
  Done (nj.92): list order in both, as the module and zsh's own list (complist) take it; complist
  checked: `*.gz` before `*.tar.gz` colors a.tar.gz 31, swapped 32 (it reads `*README*` as a literal
  suffix and matches nothing; fzf-tab, both paths, keeps it a pattern). The zsh path indexes `*.EXT`
  by place and finds the paths the other patterns match first (the literal suffixes in one union
  over the base names): 5,000 files with LS_COLORS (596 patterns, 39 others) 1.88 -> 2.05 s. The
  module, the bulk zsh lookup and the per-file one agree on six orders (scratch harness); a test
  runs two orders in both passes.
- [x] **The module and the zsh path still differ on a directory without `di=` and an empty color.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 01:28)
  With no `di=` the module colors directories with its built-in default `1;31` (`defcols` in
  `modules/Src/fzftab.c`), the zsh path with the name's pattern, else none. An empty color (`*.md=`)
  matches in the module (`\e[m`, no color, and no later pattern tried) but counts as none in the zsh
  path, which goes on to `fi` (the nj.89 test expects each). Upstream's behavior in both; pick
  one per case, then one test for both passes.
  Done (nj.94): zsh's own list (complist) checked, and the module follows it: no `di=` colors a
  directory 1;31 (complist's defaults for the type keys), an empty color is found (`\e[m`, nothing
  tried after it, not fi). The zsh path now fills complist's defaults (di ln pi so bd cd su sg ex)
  when list-colors is set, and `-ftb-mode-color` (new) and `-ftb-color-by-name` report an empty
  color as found; the vendored from-mode could not tell `di=` from no di (and gave such a directory
  the ex color). Module, bulk zsh and per-file zsh agree on 10 orders; a test runs both passes.
- [x] **Symlink rows: the zsh path resolves a relative target from the current directory, and the module colors the target by the link's name.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 02:29)
  `lib/-ftb-colorize`: `rsv=$lstat[14]` is the link's text (`notes.md`), stat'ed and tested (`-e`) from
  the shell's directory, not the link's: a relative link's target is not found, and the arrow shows
  it in the link's own color (`link -> notes.md` in `<LN>`, not `<MD>`). The module (`fzf_tab_colorize`)
  colors the target with `get_color(file, ...)`, the link's own path: by the link's name (`<FF>`), and
  a broken link's name with `ln` (zsh: `or`), and adds `@`. Pick what ls does (the target by its own
  name and type, a broken link `or`), fix both, then a symlink case in the per-file test (nj.94's
  list-colors tests; the case was dropped because the paths differ).
  Done (nj.96): both paths stat the target through the link and color it by its own type, then its
  own name; a broken link's name and target in or (ln's color when unset). The arrow always shows.
  Test: relative links, a link to a directory and a broken one, with list-colors, ln=target, none,
  and LIST_TYPES off; both passes give the same rows.
- [x] **The zsh path shows no `*` after an executable's name.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 02:29)
  The module adds LIST_TYPES' suffix for an executable (`run.sh*`, `get_suffix` in fzftab.c), as zsh's
  own list does; the zsh path adds `/` and `@` but not `*` (`lib/-ftb-generate-complist`'s suffix
  for file rows). The nj.94 test strips it. Add it when LIST_TYPES is set (and `=`, `|`, `#`, `%`
  for sockets, fifos and devices, as `get_suffix` gives them), then drop the test's sed.
  Done (nj.96): `-ftb-type-suffix` (zsh's file_type, by distinct mode over the bulk zstat with
  list-colors, by file tests without); a plain file gets none in both paths (the module's space
  dropped); a symlink to a directory shows @. 5,000 files: 350 ms without list-colors (310 before).
- [x] **An empty list-colors value breaks the zsh path.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 00:47) A `*.md=` (or any
  `KEY=` with nothing after it) in list-colors fails `lib/-ftb-generate-complist:27` with "bad set of
  key/value pairs": `${(@s:=:)...}` drops the empty word, so the pairs are odd, and the completion
  errors out. Upstream's line. Fix: split each entry at one `=`.
  Done (nj.89): a PATTERN=COLOR entry split at its last `=` (as the module does), a two-letter KEY=COLOR
  at its first; a complist `=PATTERN=COLOR` entry no longer breaks it either. Rows unchanged for the
  ordinary setups (8 variants compared); a test with `*.md=`, `di=` and `=(#b)(no)*=01=02`.

## Preview and its pages

- [x] **The list opened again forgets a hidden preview.** (p2) [bug] (added 2026-12-31) (done 2026-12-31 05:19) Hide the preview, press placement-cycle: it is
  shown again in the new place (reproduced, inline to split). `-ftb-fzf` starts fzf from the zstyles each time. A
  popup's resize and placement-toggle open the list the same way, and a layout picked with change-preview-window should
  be lost too (not tried). Pass on what `$FZF_PREVIEW_COLUMNS` and the layout were, as the query is.
- [x] **help-key and debug-key show an empty window when no row matches.** (p3) [bug] (added 2026-12-31) (done 2026-12-31 05:19) With `0/2` rows F2 opens the
  preview blank: fzf runs no preview without a row. That is when the keys are wanted most. Try
  `transform-header`, or a preview command that needs no row.
- [x] **The keys page splits a binding at a comma inside `[ ]` or `{ }`.** (p3) [bug] (added 2026-12-31) (done 2026-12-31 05:19) `bind_split` (`lib/ftb-info`)
  knows only `( )`: `ctrl-y:execute-silent[echo a,b:c]+down` shows as `ctrl-y` and a made-up key `b`. fzf takes other
  pairs too (`man fzf`, "ACTION ARGUMENT"). Also there: the comment above `--bind=alt-x,alt-y:...` in the options
  file is lost, as `described` is keyed by the whole `alt-x,alt-y`.
- [x] **debug-key's page shows $FZF_API_KEY.** (p3) [bug] (added 2026-12-31) (done 2026-12-31 05:19) `page_debug` (`lib/ftb-info`, "fzf") lists every
  exported `FZF_*` but two; `FZF_API_KEY` is the password of fzf's `--listen`, and this page is what gets
  screenshotted for a bug report. Reproduced with a made-up key. Show `set` instead of its value.
- [x] **A key on the debug page that saves a report.** (p3) [feature] (added 2026-12-31) (done 2026-12-31 05:19) The page has what a bug report needs, but only on
  screen. Write its plain text beside `fzf-tab-debug`'s log and say where, without values that can be private.
- [x] **`fzf-tab-debug` traces three functions.** (p3) [feature] (added 2026-12-31) (done 2026-12-31 05:19) `fzf-tab.zsh:495` turns on `functions -t` for
  `-ftb-complete`, `_fzf-tab-apply` and `fzf-tab-complete`; most of the work has since moved to `lib/helpers/`. Trace
  those too, or take them as an argument.

## Accepting and inserting

- [x] **Enter on a query with no match runs the command line, the query dropped.** (p2) [bug] (added 2026-12-30) (done 2026-12-30 00:34)
  With `accept-line enter` (`~/.shell` sets it), fzf (0.75, `--print-query --expect=enter,...`) prints the
  query and then `enter`, status 1. `fzf-tab.zsh:325` inserts the query only for `$#choices == 1`, so
  `enter` is taken as the accept key (line ~366): nothing is inserted and `.accept-line` runs the
  unfinished line. A continuous- or back-trigger key loses the query the same way (the list reopens).
  Confirmed from the code and fzf's output (deep scan 2026-12-30); no test covers accept-line. Fix: output
  of only the query and a key, with no selection, inserts the query, then honors the key; a test with
  `select -n QUERY -e enter`.
  Done (nj.86): a query and a key with no selection inserts the query; the accept-line key then runs
  the line, a back key still goes back without it. Test: `touch ./d` with the query `dragon` and Enter
  runs `touch ./dragon` (before: `touch ./d`).
- [x] **A popup query of exactly `-n` or `-e` is lost.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 00:49) `lib/ftb-tmux-popup:307`
  hands the result back with `echo -E "$(<result)"`; with no match the result is the query, and
  `echo -E "-n"` prints nothing (`-e`: an empty line). Upstream's line. Fix: `print -r -- "$(<...)"`.
  Done (nj.90): `print -r --`; the tmux stub writes `$POPUP_RESULT` as fzf's output, and a test
  completes with `-n` and `-e` as the query (before: an empty line).
- [x] **The cursor can stay hidden after Ctrl-C in a slow completer.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 00:50)
  `fzf-tab.zsh:473` hides it (`echoti civis`) and line 533, after the loop, shows it again: an interrupt
  inside the original widget skips that. Not reproduced. Upstream's lines. Fix: the loop in
  `{ } always { echoti cnorm }`.
  Not a bug (checked 2026-12-30): an interrupt ends only the completion widget, and fzf-tab-complete
  goes on to `cnorm`; a real Ctrl-C during a 5 s completer (private tmux) logs `civis cnorm` too.
  Upstream's lines left as they are; a test (`kill -INT` in the completer, `echoti` logged) guards it.

- [x] **list-cache: a function that can load a saved list instead of completing.** (p2) [feature] (added 2026-12-30) (done 2026-12-30 21:13)
  Built by the zsh-complete session on branch `list-cache` (b609e6d) for `apt show` (82,000 rows). To
  do here: merge it, with `(@M)` for `(M)` in `-ftb-list-save`'s count (before zsh 5.8 no match counts as
  1, so nothing would be saved), the combine-switches step inside its block, version and changelog.
  Done (nj.106), all of that.
- [x] **Two matches with the same shown text are one row.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 21:38) `compadd -d` with the same
  description for `x` and `y`: the list has one row for both (`_ftb_complist` is unique), and `y`
  cannot be picked; zsh's own menu shows both. Reproduced. Rows need something hidden to tell them apart,
  which `_fzf-tab-apply` reads.

## File rows

- [x] **list-colors patterns are matched against the path, zsh's own list against the name.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 21:38)
  `disk*=31` colors `disk1` in the current directory, but not after `ls sub/`, where the row's
  path `sub/disk1` is tried (both with and without the C module). Seen while testing nj.104. Fix: the
  last component, unless the pattern has a `/`; check complist's rule first.

- [x] **The C module and the zsh code color some modes differently.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 21:38) A file only its
  group can run is `ex` without the module and `fi` with it (it looks at the owner's bit alone);
  sticky and other-writable directories (`st`, `ow`, `tw`) are always `di` in the module, and both codes
  joined in `-ftb-mode-color`, where zsh's own list takes one. Fix: complist's order in both, and a
  test with one file of each mode.

## Colors

- [x] **`=PATTERN=COLOR` entries of list-colors never color a file.** (p2) [bug] (added 2026-12-31) (done 2026-12-31 05:19) In zsh's own list a
  leading `=` marks a pattern, tried before the type colors, and it can give several colors (`=(#b)(r)*=0=32`:
  `getcoldef` and `putfilecol` in `Src/Zle/complist.c`). `-ftb-list-colors:12` keeps the `=` as part of the
  pattern, so with `=data=31` and `di=34` the directory `data` comes out in 34. The C module compiles the entry
  the same way (read, not run). README says the colors are "as zsh's own list takes them". A `(GROUP-PATTERN)`
  before an entry is not read either. `~/.shell`'s `completions-zstyle.zsh:83` sets such an entry (the typed prefix).
- [x] **The cycle skips only the pattern colors the list shows.** (p2) [feature] (added 2026-12-30) (done 2026-12-30 22:38) A color of
  `group-color-map` was out of the cycle in every list, also where no group matched its pattern.

- [x] **A color for the name all, and a pattern's color out of the cycle whatever its attributes.** (p3) [feature] (added 2026-12-30) (done 2026-12-30 22:15)
  `group-color-map`'s pattern `all` colors the header's `all`. The cycle leaves out a color some pattern
  has, but `#00afaf bold` in a pattern left a plain `#00afaf` in it.

- [x] **`bright-default` gives SGR 99, which is no color.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 21:38) `lib/helpers/-ftb-color`
  computes it from `default`'s 39; `ftb-zstyles` accepts it too. Fix: reject it, as an unknown word.

## C module

- [x] **With the module, a file with a suffix alias loses its color.** (p2) [bug] (added 2026-12-31) (done 2026-12-31 05:19) `alias -s md=nvim` and
  `*.md=35`: `note.md` is 35 without the module and in zsh's own list, uncolored with it.
  `colorize_from_mode` (`modules/Src/fzftab.c`, "Check for suffix alias") returns `sa` before the name patterns are
  tried; zsh tries it after them. The zsh path has no `sa` at all. Move the check after
  `colorize_from_name`, add `sa` to `-ftb-file-color`, test both.
- [x] **With the module, name patterns miss names with some non-ASCII characters.** (p2) [bug] (added 2026-12-31) (done 2026-12-31 05:19) `*b=31` colors
  `xb` but not `ăb` (bytes C4 83); the zsh path colors both. `fzf_tab_colorize` unmetafies the name and gives it to
  `pattry`, which expects zsh's metafied form and takes byte 0x83 for its escape. A name that ends in that
  byte may also be read past its end (from reading, not shown). Give `pattry` the metafied name.
- [x] **A module that does not load asks to rebuild at every start.** (p2) [bug] (added 2026-12-30) (done 2026-12-30 21:38) With a
  `fzftab.so` this zsh cannot load (built for another version, say after a zsh upgrade), sourcing prints
  two errors and then waits at `rebuild now?[Y/n]` in every new shell; the comment there says the
  plain-zsh code takes over. Reproduced with a broken file. Fix: no question when the load failed, one
  line naming `build-fzf-tab-module`; the question only for an old module that did load.
- [x] **The module's build trusts what it downloads.** (p3) [chore] (added 2026-12-30) (done 2026-12-30 21:38) `-ftb-build-module` fetches
  two zsh 5.9 patches with `curl -s` on each build, with no check that they arrived whole; without
  network the build fails even with the source already there. It also reconfigures zsh each time (a
  minute or more, against 2 s for `make fzftab.so` alone). Fix: the patches in the repository, applied
  once, and only the module rebuilt when the tree is configured.

## Group switching

- [x] **Group names in wide characters misalign the group line.** (p3) [bug] (added 2026-12-31) (done 2026-12-31 05:19) `-ftb-generate-header:88,127`
  count characters, not columns: `[文件文件]` before `[abcdefgh]` gets 15 columns, not 11. The width
  used for wrapping and by preview-fit-header is short by as much. Use `${(m)#...}`; test with CJK names.
- [x] **Only sort true and false are followed, and not per tag.** (p2) [bug] (added 2026-12-31) (done 2026-12-31 05:19) zsh's `sort` style also takes
  `match`, `numeric` and `reverse` (`_description:38-44`): `-ftb-complist-sort:7` takes each for false, so the list
  comes unsorted. A `sort false` for one tag (`:completion:*:branches`) is not seen, the lookup has no
  tag, and a group added with `compadd -V` or `-o nosort` is sorted all the same (nothing reads them). Keep each
  match's order option in `-ftb-compadd` and sort by group.
- [x] **A group switch reads backslashes in rows: `\c` cuts the list off.** (p2) [bug] (added 2026-12-30) (done 2026-12-30 00:37)
  `lib/ftb-switch-group:146,148` print the rows with `print -l --`, without `-r`: a row `a\cb` ends the
  output there (the rows after it gone), and `\t`, `\e`, `\\`, `\0NN` in a file name or description are
  rewritten. Reproduced in the deep scan of 2026-12-30. Upstream's lines (58, 60). Fix: `print -rl --`
  in both, and line 19's; a test with a row `a\cb` before another.
  Done (nj.87): `print -rl` in all three; the test switches to a group with `a\cb`, `t\tz\\` and a row
  after them, at 10 rows and at 10,001 (the grep branch). Before: the list ended at `-a`.

## Switches

- [x] **Combine a switch's short and long forms in one row.** (p2) [feature] (added 2026-12-30) (done 2026-12-30 20:51) With
  `split-switches`, `-h` and `--help` with the same description are one row, `-h, --help  -- print help
  information` (fzf-tab turns `list-grouped` off, so zsh's own grouping of them is lost). Only when exactly
  one short and one long switch of the group share the description; the pick inserts the long form, with
  a zstyle for the short one or to turn it off.
  Done (nj.104): `-ftb-combine-switches`, zstyle `combine-switches`
  (long, short, no; long with `split-switches`).

## Tests, docs and CI

- [x] **CI stops at the first failing test, so macOS is unchecked past it.** (p1) [test] (added 2026-12-31) (done 2026-12-31 05:19) macOS has failed on
  every push since 80c0d93 (2026-12-30). nj.113 stopped at line 662 of 3614 of `fzftab.ztst` (BSD `sed`,
  fixed in nj.114), and the older runs' logs are gone, so the tests after it have no known macOS result
  since 267aa9c. Let `test/ztst.zsh` go on after a failure (a switch, or always) and list the failures at the end, then
  look at the next macOS run.
- [x] **CI tests one locale, and does not lint.** (p2) [test] (added 2026-12-31) (done 2026-12-31 05:19) The containers have no UTF-8 locale and a
  developer's shell has one: nj.112 passed here and failed there. Run the suite with `LC_ALL=C` and `C.UTF-8` in one
  Linux job and in `just test`, and add `just lint`'s checks to a workflow.
- [x] **`just test` in parallel parts.** (p3) [chore] (added 2026-12-31) (done 2026-12-31 05:19) The 190 tests are one file, run twice in a row. Split in
  two and run with the end-to-end tests at once, all 5 parts take about 90 s on a loaded machine. Later tests use
  functions and `fpath` set up by earlier ones: move that to `%prep`, then split the file by topic.
- [x] **CI's zsh jobs fail before testing, and old zsh versions are broken.** (p1) [bug] (added 2026-12-30) (done 2026-12-30 20:51)
  `.github/workflows/zsh.yaml` puts Debian buster's archive in images now built on bookworm. Run in
  containers, zsh 5.3.1 to 5.7.1 failed: a list of files without an extension looped forever.
  Done (nj.104): archive.debian.org's sources for the old images, fzf at a fixed version on Ubuntu, a
  limit on each job, and what the jobs then showed on zsh 5.3 to 5.8 fixed. macOS's job got no runner
  from GitHub (rerun 2026-12-30). A push has yet to show the jobs green.
- [x] **End-to-end tests with the real fzf and tmux.** (p2) [test] (added 2026-12-30) (done 2026-12-30 21:11) `test/fzftab.ztst` replaces
  fzf and tmux, so nothing checks that the parts work together: keys, the popup, group switching, the
  preview. `test/integration.ztst`: a shell in a tmux server of its own, driven by keys.
  Done (nj.105): eight tests, 8 s, in `just test` and CI. They found that nj.104's group of a picked row
  never reached fzf-tab (fzf leaves out what stands before a backspace); `test/select` now does as fzf.
- [x] **Tests for the lines none runs.** (p2) [test] (added 2026-12-30) (done 2026-12-30 21:11) Found with line traces of the whole suite
  (direct calls and completions).
  Done (nj.105): `fzf-tab-debug`, the float's place and size, and the shell options a user may set, which
  had no test. The traces miss anonymous functions, so they give candidates, not a percentage.
- [x] **POSIX_STRINGS breaks the list.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 21:38) With `setopt posix_strings`
  in the shell, `-ftb-generate-query` stops at `bad set of key/value pairs` and a pick
  inserts nothing: `-ftb-compadd` runs with the user's options, where `$'\0'` is then empty. Few set these in
  an interactive shell. Fix: `no_posix_strings` beside its other localoptions.
- [x] **One command for the old zsh versions.** (p3) [test] (added 2026-12-30) (done 2026-12-30 21:38) CI is the only place zsh 5.3 to 5.8
  run, and its jobs were broken unnoticed since about nj.81. A `just test-zsh VERSION...` recipe: the
  zsh.yaml images built locally, the suite in each, both passes.

## Performance

- [x] **align-descriptions takes a second on 5,000 described rows.** (p2) [perf] (added 2026-12-31) (done 2026-12-31 05:19) 0.18 s of CPU at 1000 rows, 0.96
  at 5000 (`-ftb-align-descriptions`, the last substitution and the loop over names). A list with few
  descriptions is fast already. `~/.shell` has it on.
- [x] **desc-log goes through every row of every list.** (p3) [perf] (added 2026-12-31) (done 2026-12-31 05:19) `-ftb-log-descs` loops over the rows, 0.54 s
  of CPU at 5000, also when the list's groups are all logged for that command. Look the groups up first and
  skip their rows. `~/.shell` sets it.
- [x] **fzf's version is read again for every list.** (p3) [perf] (added 2026-12-30) (done 2026-12-30 00:54) `-ftb-fzf-version` caches in
  `_ftb_fzf_versions`, but `-ftb-fzf` runs inside `$(... | -ftb-fzf)` (`fzf-tab.zsh:310`), a subshell, so the
  cache is lost each time: `lib/-ftb-fzf:256` forks `fzf --version` per list (8.5 ms), and `-ftb-tmp-dir`'s
  once-per-shell notice (`lib/-ftb-fzf:11`) prints every time. Fix: read the version and run the
  tmp-dir check in `-ftb-complete` before the `$(...)`, in the shell itself.
  Done (nj.91): `-ftb-complete` reads both before the `$(...)`; without a directory the error prints
  once and the list stays closed, as before. The test stub logs each `--version` (1 for two lists)
  and the notice's flag must be set in the shell (the old code fails there; under debug-command the
  old `-ftb-fzf` never read the version, so the count alone would not tell them apart).

## Setup and ~/.shell's fzf-tab config

- [x] **A `window-resized` hook stays on the window when the pane closes with the popup list open.** (p1) [bug]
  (added 2026-12-31) (done 2026-12-31 10:34) It is unset through the pane, which tmux no longer finds, and every later resize then runs a
  file that is gone (127). Use the window's id, and have the hook remove itself when its file is gone.

- [x] **A setting for how much of the terminal the inline list may take.** (p2) [feature] (added 2026-12-31) (done 2026-12-31 05:40) The height is
  capped at `LINES / 3 * 2` (`lib/helpers/-ftb-fzf`, upstream's), so in a pane of 34 lines a list of 27 entries
  (`zsh-complete <Tab>`) shows about 20 and scrolls with room to spare. `fzf-min-height` does not lift the cap, and
  `FZF_TMUX_HEIGHT` replaces the height, short lists too. A zstyle `fzf-max-height`: lines or a percentage.
- [x] **`ftb-tmux-popup` runs the user's `tmux` and `cat` functions.** (p3) [bug] (added 2026-12-31) (done 2026-12-31 05:19) It runs as a function in the
  completing shell, and `scripts/ftb-tmux-popup:118,292` call `cat` and `tmux popup` without `command`, unlike its
  other calls.
- [x] **zinit loads a separate clone, not this checkout.** (p2) [chore] (added 2026-12-30) (done 2026-12-30 00:37)
  `~/.zinit/plugins/njhoffman---fzf-tab` is a clone of its own at nj.74 (c85958c, 2026-12-12 11:46), with
  its own module, so new shells run nj.74: nothing from nj.75 on is live. CLAUDE.md says it is a link to
  `~/ghq/github.com/njhoffman/fzf-tab` (`~/git/fzf-tab` is one, made 2026-12-12 12:22). Fix: the clone
  replaced by that link (or `zinit update` there), then CLAUDE.md checked against it; charon too.
  Done 2026-12-30: the clone moved to `~/.local/state/fzf-tab/zinit-clone-nj74` (clean, 17 behind origin;
  delete it when no longer wanted), its `._zinit/` ice files copied into this checkout (ignored by git),
  and `~/.zinit/plugins/njhoffman---fzf-tab` a link here again. A fresh `zsh -il` reports nj.87, the
  module and the direct widget. charon was already linked (through `~/git/fzf-tab`), at nj.81.
- [x] **The `(cd|ls|lsd)` and `(kill|ps)` fzf-flags replace the global ones.** (p3) [chore] (added 2026-12-30) (done 2026-12-30 00:56)
  `~/.shell/zsh/plugin-configs/fzf-tab.zsh:240` (and 296) set `fzf-flags` for those commands; zstyle takes
  the most specific pattern, so they lose line 196's colors, `--select-1`, `--info=inline` and the
  `<40(down,...)` layout. Probably not meant. Fix in `~/.shell`: the shared flags in an array, used in
  each.
  Done (~/.shell 0.244.2): the shared flags in `__ftb_fzf_flags`; `(kill|ps)` adds its `down:3:wrap`
  after them (fzf takes the last --preview-window); `(cd|ls|lsd)`'s own, the shared window without its
  narrow-terminal rule, dropped. A fresh shell's `zstyle -L` shows both.
- [x] **The colors file still sets `fzf-tmux-width-factor`.** (p3) [chore] (added 2026-12-30) (done 2026-12-30 00:56)
  `~/.shell/zsh/plugin-configs/fzf-tab-colors.tsv:49`: renamed `popup-width-pad` in nj.79, read as the
  fallback. Fix in `~/.shell`: the new name, so fzx's settings show it.
  Done (~/.shell 0.244.2): `set popup-width-pad 25`, and the settings comment's name; a fresh shell reads 25.

## Completed

### Refactoring (completed 2026-12-30)

- [x] **Split `-ftb-generate-complist`.** (p3) [refactor] (added 2026-12-30) (done 2026-12-30 19:10) 660 lines: colors, rows, sort, icons, row sources.
  The type and pattern tables (lines 21-66), `file-icon-command` (333-378) and `group-row-source` (379 on)
  stand apart already. Time 5,000 and 12,000 rows before and after: the heap notes in it matter.
  Done (nj.99): 136 lines left, the rest in `-ftb-list-colors`, `-ftb-complist-files`, `-ftb-complist-sort`,
  `-ftb-file-icons`, `-ftb-row-displays` and `-ftb-complist-display`(`-rows`). Same output for 15 kinds of
  list; CPU time at 12,000 rows and 5,000 files the same within the noise.
- [x] **Split `ftb-tmux-popup`.** (p3) [refactor] (added 2026-12-30) (done 2026-12-30 19:10) Its size and position, the preview-window flip and the placements.
  320 lines in one function; only the size has direct tests of its own.
  Done (nj.99): `-ftb-popup-layout`, `-ftb-popup-list-width` and `-ftb-popup-flip-binds`. The placements stay
  in it: their Ctrl-C trap and cleanup belong to the one function.
- [x] **Data files apart from the code.** (p3) [refactor] (added 2026-12-30) (done 2026-12-30 19:10) `zstyles.tsv` and `compstyles.tsv` to `data/`.
  fzx reads `lib/zstyles.tsv` (`modules/fzftab/source.sh:49-51`), so a link stays there until it reads `data/`.
- [x] **fzf's defaults read twice.** (p3) [refactor] (added 2026-12-30) (done 2026-12-30 19:10) `lib/-ftb-fzf:235-243` and `scripts/ftb-tmux-popup`.
  The same `use-fzf-default-opts` lookup and two variables; one helper would do.
  Done (nj.99): `-ftb-fzf-defaults`.

### Public scripts and checks (completed 2026-12-30)

- [x] **`ftb-tmux-popup` run by path fails.** (p2) [bug] (added 2026-12-30) (done 2026-12-30 18:56) README says it works outside fzf-tab; it exits 1.
  `lib/ftb-tmux-popup:22-28` autoloads `-ftb-tmp-dir` from fpath, which a separate zsh does not have:
  "-ftb-tmp-dir: function definition file not found". Only the autoloaded function works. Suggested:
  put its own directory on fpath first when run as a script.
- [x] **`ftb-tmux-popup` without piped input.** (p2) [feature] (added 2026-12-30) (done 2026-12-30 18:56) As `fzf` does, walk the directory.
  It always runs `cat > completions.$$` outside fzf-tab, so with a terminal on stdin it waits for input.
  Suggested: with a terminal on stdin, no input file (fzf's walker, `FZF_DEFAULT_COMMAND` passed on), at a
  fixed size (80% by 70%, as float's), since there are no rows to measure.
- [x] **`ftb-tmux-popup` on its own ignores `FZF_DEFAULT_OPTS`.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 18:56) `ftb-fzf` honors it.
  `use-fzf-default-opts` defaults to no there too. Suggested: outside fzf-tab, honor fzf's defaults.
- [x] **Public scripts apart from the library.** (p3) [refactor] (added 2026-12-30) (done 2026-12-30 18:56) `ftb-fzf`, `ftb-tmux-popup` to `scripts/`.
  Each both an autoloaded function (its zstyles) and an executable; `lib/` keeps the internal ones.
- [x] **A zstyle checker.** (p2) [feature] (added 2026-12-30) (done 2026-12-30 18:56) For `:fzf-tab:` and `:completion:`, from `lib/zstyles.tsv`.
  Unknown styles, values that do not fit their KIND, malformed patterns, the same pattern and style
  assigned twice (`zstyle -L` keeps only the last, so assignments must be recorded as they load, with
  file and line). A prototype on the live config found 3 unknown completion styles and 1 double one.
- [x] **A man page for the plugin.** (p2) [docs] (added 2026-12-30) (done 2026-12-30 18:56) Scripts, commands, contexts and every zstyle.
  `man/fzf-tab.7`, written by `just man` from `man/fzf-tab.7.in` and `lib/zstyles.tsv`, with the README
  and upstream's wiki as sources.

### Colors, settings and navigation (2026-12-12 request) (completed 2026-12-12)

Spans three projects: fzf-tab (keys, popup, groups), `~/.shell` (`fzf-tab-colors.tsv`,
`plugin-configs/fzf-tab.zsh`, `scripts/fzf-tab-preview`) and fzx (`modules/fzftab`).

### Popup and module robustness (completed 2026-12-30)

- [x] **`_entry=[group name]` printed under the prompt.** (p2) [bug] (added 2026-12-30) (done 2026-12-30 17:27) `lib/-ftb-fzf` declares `local _entry` twice.
  Lines 117 and 171 are in one function scope: zsh prints a parameter a second `local NAME` finds
  already declared. Shows with a preview and prompt-group-color or prompt-group-label.
  Done (nj.97): declared once, at the top. It came out ahead of fzf's result: on Escape it was inserted
  as the query, and after a pick the expect key (continuous-trigger, accept-line) was missed.
- [x] **Focus events show as IOIO at the prompt again.** (p2) [bug] (added 2026-12-30) (done 2026-12-30 17:27) Reported by Nick; nj.17's fix no longer covers it.
  Reproduced: reporting went off only as fzf started, so a pane switch while the list was built (the
  first, or the next after a continuous-trigger) waited in the input for fzf's query. Done (nj.97): with
  `focus-reporting restore`, fzf-tab-complete keeps it off from the Tab press to its end.
- [x] **Popup width counts bytes above 500 rows.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 17:27) Non-ASCII rows make the popup too wide.
  `lib/ftb-tmux-popup:126-127` (the FIXME is there): the perl branch's `length()` runs on undecoded
  bytes, so two CJK characters count 6 columns, where the zsh loop for shorter lists counts 4
  (`${(m)#}`); accents and icons are over-counted too. Suggested: `perl -CS`, plus one column per
  `\p{East_Asian_Width=W}`/`F` character; test a list of over 500 rows against the zsh loop's width.
  Done (nj.97): the perl branch decodes UTF-8 and counts wide characters 2 and combining marks 0; a row
  that is not UTF-8 counts its bytes.
- [x] **A failed `readlink` in the module writes out of bounds.** (p3) [bug] (added 2026-12-30) (done 2026-12-30 17:27) `readlink`'s -1 is not checked.
  `modules/Src/fzftab.c:451-452`: the result goes into a `size_t` and then `symlink[end] = '\0'`, so
  a link removed or replaced between the `lstat` and the `readlink` writes before the buffer, in the
  user's shell. Read from the code, not reproduced (a narrow race). Upstream's code too. Suggested:
  an `ssize_t`, `PATH_MAX - 1` as the size, and an empty target on -1.
  Done (nj.97): `ssize_t`, one byte kept for the terminator, an empty target on -1. No test: the race is not reproducible.

## Widgets and options

- [x] **`prefix-mode word`: complete the line without the word being typed, which becomes the query.** (p2) [feature]
  (added 2026-12-31) (done 2026-12-31 10:31) Paths lose their last segment only, a switch keeps its dash, command names stay as they are; a
  lone candidate that starts with the word is inserted.
- [x] **`prefix-edit`, `prefix-edit-delay`, `prefix-edit-key`: change the prefix inside the list.** (p2) [feature]
  (added 2026-12-31) (done 2026-12-31 10:31) The prompt shows the prefix; the key at an empty query edits it, enter or the delay completes it again,
  Esc cancels, and closing the list puts the first line back.
