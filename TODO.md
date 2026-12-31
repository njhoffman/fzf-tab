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

- [x] **Take upstream PR #605's unclosed-quote tests.** (p3) [test] (done 2026-11-27 00:21) #605 (open, stacked on #603)
  fixes Tab doing nothing in an unclosed quote (`tst "foo bar<Tab>` with matches `foo bar1`, `foo
  bar2`). The fork already passes both of its cases (checked 2026-11-26: #597's guard in
  `-ftb-unambiguous-safe` covers them, as the PR says), but has no test for them. Add the two
  ztst cases ("unambiguous prefix in unclosed quote string", with and without a suffix after the
  cursor); its one-line change to the fast-path check (compare with and without the closing quote)
  can wait for the merge.
  Done 2026-11-27 (1.3.0+nj.20): both cases, after #603's. Two checks in `-ftb-unambiguous-safe`
  catch the first (#597's typed-prefix check and #576's segment check); with the function forced
  to allow the fast path it fails, so the test is not trivially passing.

- [x] **Upstream PRs duplicate the fork's popup features.** (p3) [chore] (done 2026-11-27 00:21) #543 (`popup-max-height`,
  `popup-max-width`: the fork's names), #523 (`popup-smart-tab-bindings`: same name) and #542 (the
  `--style` height adjustment the fork has) are open upstream by other authors. If they merge,
  take upstream's versions in the next sync and drop the fork's copies. #582 adds `reverse` to
  `active-group-style` next to the fork's `italic`/`bold,italic`: align the token lists.
  Done 2026-11-27 (1.3.0+nj.20): #582's per-style loop adopted, with `italic`; the merge watch for
  all of them moved to the recurring upstream check above.

## Previews and groups (2026-12-03 rescan)

- [x] **CI fails on zsh 5.3.1 since nj.25.** (p1) [test] (done 2026-12-03 06:35) The Zsh workflow's 5.3.1 job (run
  47096110071) fails "preview-dump writes aliases, functions and parameters": the test does
  `autoload -Uz $ZTST_srcdir/../lib/-ftb-preview-dump`, and autoloading by absolute path is newer
  than 5.3 ("command not found: -ftb-preview-dump"); 5.4.2 to 5.9 pass. Use
  `fpath=($ZTST_srcdir/../lib $fpath); autoload -Uz -- -ftb-preview-dump` in the test's subshell,
  then see whether the function itself runs on 5.3.1 (`print -rN`, `for k v in`). The macOS run
  for nj.25 was cancelled after 15 minutes without a runner (no steps); its re-run passed.
  Done 2026-12-03: the test autoloads it by name from `fpath`; the suite passes on zsh 5.3.1
  (`zshusers/zsh:5.3.1` with CI's packages, 72 tests), so the function itself runs there.

- [x] **A word in several groups previews as the first group (upstream #263).** (p2) [bug] (done 2026-12-03 06:35)
  `lib/-ftb-preview.tpl` finds the row's context with `_ftb_compcap[(r)${(b)desc}$bs*]`, the
  first entry with that description, so `$group`, `$realpath` and `$word` come from the first
  group for every row of the same name. With `~/.shell`'s per-group previews this shows: `lsd`
  and `sudo` are both an alias and an external command at an empty prompt, and the command's row
  gets the alias preview. Reproduced 2026-12-03 with the template and two compcap entries (both
  rows report `group=[alias]`). Each row starts with its group id (`N\b`, kept by
  `-ftb-generate-complist` for group switching): read it in the template and take the entry whose
  `group` is that id, falling back to the first match. Guard an empty lookup too, which gives
  upstream #336's "bad set of key/value pairs for associative array". Test: two groups with the
  same word, the preview prints `$group` for each row. No upstream PR.
  Done 2026-12-03: the template takes the row's group id and the entry of that group (a NUL in
  the subscript pattern has to come through a parameter); a row with no entry leaves `ctxt`
  empty. Test "a word in two groups"; with the old template it gets group1 twice and the error.

- [x] **preview-dump advances `$RANDOM`.** (p3) [bug] (done 2026-12-03 06:36) `-ftb-preview-dump parameters` reads every
  parameter's value, and reading `RANDOM` (and `SRANDOM` on 5.9) steps the completing shell's
  generator, so a seeded sequence changes each time the list opens. Skip those two (their values
  mean nothing in a preview), and check the other specials read for side effects.
  Done 2026-12-03: both are written unread, with a note; the other specials a completion widget
  sees have no side effects on reading (the module hashes are associations, skipped already).
  Test: a sequence seeded with `RANDOM=42` goes on the same across a dump.

- [x] **No way back to every group after switching.** (p3) [feature] (added 2026-12-03) (done 2026-12-11 20:50) (done 2026-12-11 20:28, nj.39: all is a stop between the last group and the first) Once `switch-group` selects
  a group (`ftb-switch-group` writes `current-group.$$`), the list shows only that group until fzf
  closes. Upstream PR #591 (issue #590, mergeable upstream) adds `cancel-group` and
  `cancel-group-or-exit` bindings; it touches `lib/-ftb-fzf` and `lib/ftb-switch-group`, both
  reworked in the fork (nj.20-24), so take its idea rather than the patch: a key that removes
  `current-group.$$`, reloads every row and clears the header's active style.

## Deep scan (2026-12-11)

- [x] **The tmux popup matches nothing.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 17:58) `lib/ftb-tmux-popup:45-52` (fork
  commit 7592d63) appends `"--delimiter='\x00'"`, which reaches fzf with the quotes in it and overrides
  `-ftb-fzf`'s `--delimiter=\x00`: with `--nth=2` no query matches a row. Also forces `--multi --nth=2`
  on standalone use, breaking `fc -rl 1 | ftb-tmux-popup -n "2.."`. Verified with fzf 0.75. Fix: drop the
  block (`-ftb-fzf` passes these), or add unquoted defaults only when `IN_FZF_TAB` is unset. Test: run
  the popup's fzf arguments through real fzf (`--filter`), not only `test/popup-tmux`.
- [x] **fzf placeholders in the command line run in the preview.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 17:58)
  `lib/-ftb-fzf:38,153` (upstream too): `typeset -p words` goes into `--preview=`, where fzf replaces
  `{}`, `{q}`, `{1..3}`: `find . -exec ls {} \; <Tab>` turns `'{}'` into the row, unquoted, so a candidate
  named `x$(touch PWNED)` runs (verified). Fix: write the init (words dump included) to a file and have
  the preview source it, as the `{_FTB_INIT_}` bind does, so no command-line text reaches fzf's template.
- [x] **The popup's flag filter cuts any element containing --height or --layout.** (p2) [bug] (added
  2026-12-11) (done 2026-12-11 17:58) `lib/ftb-tmux-popup:44` (upstream too): `${${fzf_opts/--height*}/--layout*}` is unanchored,
  so `--preview=... eza --layout=x {}` and a preview whose words dump holds `--height` are truncated
  (verified). Fix: `fzf_opts=(${fzf_opts:#--(height|layout)(|=*)})`.
- [x] **Files with a backslash in their name insert nothing.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 20:50)
  `fzf-tab.zsh:118`: the carapace fix halves `\\` in every `compadd -Q` word, but `_path_files` adds
  already-quoted words with `-Qf`. Files `a\b` and `a\c`: `: dir/<Tab>`, pick one, the line stays
  `: dir/` (verified). Fix: unescape only words that are carapace's (not `-f`, or not equal to their
  `(Q)` form), not every `-Q`.
- [x] **Inside quotes the unambiguous prefix opens the picker.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 20:51)
  `fzf-tab.zsh:160` (`-ftb-unambiguous-safe`): `seg` keeps the opening quote, so `$word == *"$seg"*` fails:
  `tst "a<Tab>` with abc1 abc2 opens fzf instead of inserting `"abc` (verified). Fix: strip
  `$compstate[quote]` from `unamb` before taking `seg` and before the `(L)` comparison.
- [x] **Completion zstyles looked up without compsys's context shape.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 20:54)
  `lib/-ftb-generate-complist:17,88` use `":completion:$_ftb_curcontext"` (`${curcontext#:}`), which loses
  the empty function field and the tag: `zstyle ':completion:*:*:git-checkout:*' sort false` and tag or
  `*:default` list-colors are ignored (verified with `zstyle -T`). Fix: `":completion::$_ftb_curcontext:"`
  for `:completion:` styles; `:fzf-tab:` styles unchanged.
- [x] **tmux before 3.3 cannot open the popup.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 20:55) `lib/ftb-tmux-popup:142-145`
  always passes `-b`/`-S` (tmux 3.3+): on tmux 3.2a (Ubuntu 22.04) the popup fails, `result-$$` is
  missing, completion errors (from tmux's history, not run). Fix: pass them only when the zstyles are set,
  or when `tmux -V` is 3.3 or newer.

- [x] **CI never runs a real fzf.** (p2) [test] (added 2026-12-11) (done 2026-12-11 20:57) (done 2026-12-11 20:57: the Linux jobs install the latest fzf and a test runs fzf-tab's arguments and rows through `fzf --filter`; the popup's own command line is not covered) fzf is replaced by `test/select`
  everywhere, so a flag an fzf version rejects or misreads (the popup's quoted delimiter above,
  `--color=preview-fg`) passes CI. Add a job that installs a pinned fzf and a recent one and runs the
  generated command line through `fzf --filter` on the captured rows (upstream's workflow has
  "TODO: test fzf version?").
- [x] **Previews do not know which word is being completed.** (p3) [feature] (added 2026-12-11) (done 2026-12-11 21:32) The
  preview gets `$words` but not `CURRENT`, so with the cursor inside the line a preview cannot tell the
  current word from the ones after it (`~/.shell`'s help preview assumes the last). Export it as
  `$ftb_current` next to `$ftb_context`.
- [x] **Apply runs with the user's options.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 21:34) `_fzf-tab-apply` and
  `fzf-tab-complete` (`fzf-tab.zsh:317-331`) do not reset options; under `ksh_arrays` picking a candidate
  inserts nothing (verified). Fix: `setopt localoptions no_ksh_arrays no_sh_word_split` (not a full
  `emulate`, which would reset AUTO_PARAM_SLASH and the like).
- [x] **The C module and the zsh path build different rows.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 21:34)
  `modules/Src/fzftab.c:267` keeps an empty `-d` description and its newlines; the zsh loop
  (`fzf-tab.zsh:125-131`) falls back to the word and strips `\n`. `d=("" "two desc" $'x\ny'); compadd
  -d d -- one two three`: with the module, `one`'s row is empty and `three` splits into two dead rows
  (verified). Fix: normalize `__dscr` in zsh before calling the module (keeps upstream's C as it is).
- [x] **list-colors' fi colors regular files only with the C module.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 21:35)
  The zsh path's vendored zsh-ls-colors (`lib/zsh-ls-colors/ls-colors.zsh` `from-mode`) gives a regular
  file no mode color and falls back to its name, so `fi=` never applies (the C module applies it).
  The library is upstream's: fix it in `-ftb-colorize` (an empty REPLY for a regular file takes `fi`).
- [x] **Paths go unquoted into commands fzf and tmux run.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 21:37)
  `lib/-ftb-fzf:85,89`, `lib/ftb-tmux-popup:132-134,147`: `$tmp_dir`, `$FZF_TAB_HOME`,
  `$commands[fzf]`/`[zsh]` in the reload command, the init bind and the popup script; a TMPPREFIX or
  plugin path with a space or `)` breaks them (from the code). Fix: `${(q)...}` each.
- [x] **Popup width: perl assumed, hidden characters counted.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 21:38)
  `lib/ftb-tmux-popup:88-95`: above 500 rows it runs `perl` unchecked (none: the popup is
  `fzf-tmux-width-factor` wide); at 500 or fewer the zsh loop counts the NULs and the `N\b` group prefix
  (about 4 columns too wide). Fix: strip them in the loop and use it when perl is missing.
- [x] **CI runs the pure-zsh pass twice.** (p3) [chore] (added 2026-12-11) (done 2026-12-11 21:38) `.github/workflows/*.yaml`:
  "test completion" runs the suite without the module, then "test binary module" runs
  `runtests.zsh`, which with the module built runs both passes. Fix: run the second step with
  `FZF_TAB_NO_MODULE=0`, or drop the first.

## Deep scan (2026-12-11, second pass)

Measured on charon: an empty command-word Tab in `~/.shell` (12.3k rows, C module) took 3.1 s, 2.6 s of
it in `-ftb-generate-complist`.

- [x] **group-row-source has no time limit.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 23:24) `lib/-ftb-generate-complist`
  runs each COMMAND with `$(eval ...)` while the shell waits, so a slow lister hangs Tab (fzx's dirs module,
  run outside fzx, walks all of ~: over a minute). `~/.shell`'s `fzf-tab-rows` caps its own calls at 2s, but
  any other COMMAND is unbounded. Fix: a `group-row-source-timeout` zstyle (default 2s), the command run
  under `timeout` or killed with its process group after a zselect wait; on expiry the group keeps its
  rows. README and a test with a sleeping command.
- [x] **Ctrl-C leaves the list's own files until the next completion.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 23:28)
  After C-c while a split or float is open (nj.55 closes the pane), `-ftb-fzf`'s `completions.$$`,
  `compcap.$$`, `groups.$$`, `prompt.$$` and `ftb_preview_init.$$` stay in the tmp dir: the shell is still
  alive, so the stale sweep skips them; its next completion overwrites them. Seen in a live probe. Fix:
  remove them in an `always` block (or TRAPINT) around the fzf loop in `-ftb-fzf`.
- [x] **file-icon-command breaks every list without file rows (nj.53).** (p1) [bug] (added 2026-12-11) (done 2026-12-11 23:46)
  `lib/-ftb-generate-complist`'s icon loop splits `"${(@ps:\2:)${(@M)...realdir...}}"`; with no realdir row
  that is one empty word, so the loop runs once and `local -A v=("")` fails ("bad set of key/value
  pairs"): fzf-tab gives up on the list (`systemctl --user status <Tab>` falls back to zsh's own).
  Fix: collect the rows first and skip an empty list; a test with icons on and no file rows.
- [x] **file-icon-command and group-row-source make the row loop quadratic.** (p2) [perf] (added 2026-12-11) (done 2026-12-11 22:33)
  `lib/-ftb-generate-complist`: `(( $#row_display ))` / `(( $#file_icons ))` on every row, and every missed
  `$+file_icons[$key]` leaves an entry `$#` walks: 2.3-2.8 s of the 3.1 s above. Fix: the counts taken once
  before the loop; the realdir pass loops over the rows with a realdir only (150 ms on that list).
- [x] **-ftb-compadd's description pass is quadratic.** (p2) [perf] (added 2026-12-11) (done 2026-12-11 22:33) `fzf-tab.zsh` (nj.48)
  loops over indices with reads and writes: 95 ms at 5k, 346 ms at 10k, 1482 ms at 20k, on every compadd
  with -d. Fix: `${(@)__dscr//$'\n'}`, and a fill loop only when a description is empty or missing.
- [x] **-ftb-order-groups is O(groups x n^2) when it reorders.** (p2) [perf] (added 2026-12-11) (done 2026-12-11 22:33)
  `lib/-ftb-order-groups:60-70`: 166 ms at 2k, 588 ms at 4k, 1294 ms at 10k with 4 groups to reorder. Fix:
  one pass that renumbers each entry and prefixes a sort key, then one sort.
- [x] **Picks and the query prefix scan the list once per row.** (p3) [perf] (added 2026-12-11) (done 2026-12-11 22:33)
  `fzf-tab.zsh:344-347` (upstream's) finds each pick with `_ftb_compcap[(r)...]`: 2.6 ms a pick at 10k rows
  (toggle-all on 10k: about 26 s). `lib/-ftb-generate-query` builds keys with `keys+=` per row (99 ms at 12k
  against 8 ms vectorized). Fix: a dscr -> entry map past about 20 picks; the keys vectorized.
- [x] **Relaunch, toggle and cycle auto-pick a lone match under --select-1.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 22:34)
  `lib/-ftb-fzf`: a reopened list gets `--query=$query` and the user's fzf-flags, so `--select-1` (in
  `~/.shell`) accepts the one match left, and `--exit-0` closes on none. Verified live: `cat <Tab>`, `ga`,
  alt-^ inserts `cat gamma.txt`; the same on a resize. Fix: `--no-select-1 --no-exit-0` after the first pass.
- [x] **The resize relaunch needs fzf 0.66+ and breaks the popup on older fzf.** (p2) [bug] (done 2026-12-11 22:37) (added
  2026-12-11) `lib/ftb-tmux-popup` adds `--listen=...sock` whenever curl exists; fzf before 0.66 reads it as
  ADDR:PORT and exits ("invalid listen port"), so every popup fails there (Ubuntu 24.04: fzf 0.44).
  `result-final` (the cursor restore) is newer still. A FZF_API_KEY makes the unauthenticated POST fail.
  From the code and fzf's source. Fix: fzf's version read once per shell; --listen only at 0.66+; the cursor
  restored with a bind every supported fzf has; `x-api-key` when FZF_API_KEY is set; README states it.
- [x] **Ctrl-C in the completing pane orphans a split or float.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 22:37) (done 2026-12-11 22:37)
  `lib/ftb-tmux-popup`: SIGINT kills the waiting `$(...)` and `always` never runs; the split's fzf stays,
  its files stay, and with a float the resize hook stays too and can post to the orphan, whose
  relaunch file the next completion reads as a resize. Verified with split:down. Fix: a TRAPINT that kills
  the pane, and the relaunch file removed before the first fzf run.
- [x] **A group switch survives a relaunch, toggle or cycle.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 22:34)
  `lib/-ftb-fzf`: the reopened list shows every group, but `current-group.$$` stays, so the next switch key
  goes on from the old group and prompt-group-color colors as it. Verified live. Fix: remove the file
  before each relaunch.
- [x] **File icons only show for grouped rows.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 22:33)
  `lib/-ftb-generate-complist`: `group_id=${candidate%%$bs*}` is the whole row without an `N\b` prefix, so
  the icon key never matches. Verified with a harness. Fix: `${(M)candidate##<->$bs}`.
- [x] **A newline in a file name shifts every later icon.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 22:33)
  `lib/-ftb-generate-complist`: paths go to file-icon-command one per line, matched by line number.
  Verified. Fix: no icon for a name with a newline.
- [x] **Splits and floats use the popup's cursor-relative layout.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 22:34)
  `lib/ftb-tmux-popup:127-140` picks `--layout=default` and the smart-tab bindings when the cursor is in the
  lower half, for splits and floats too. Verified: split:down from a low prompt lists bottom-up. Fix: that
  block for popup only.
- [x] **placement-cycle from an unlisted placement skips the first entry.** (p3) [bug] (added 2026-12-11) (done 2026-12-11 22:34)
  `lib/-ftb-fzf`: `(ie)` gives `$#placements + 1` for a placement not in the list, and the step starts at
  entry 2. From the code. Fix: `(( at > $#placements )) && at=0`.

## Deep scan (2026-12-12)

Three read-only reviews (core code, the preview and config in `~/.shell`, features/docs/upstream), with
repros on a copy of the repo. Upstream: nothing new since 2026-12-11 (still 24105b1, 87 issues, 27 PRs).
Fixed at once in `~/.shell`: help previews ran for any `CMD-*` command (0.234.1), and the examples group
stopped a single match from completing (0.234.2).

### Core (`fzf-tab.zsh`, `lib/`)

- [x] **A non-default `description-prefix` breaks picking and previews.** (p1) [bug] (added 2026-12-12) (done 2026-12-12 09:16)
  `lib/-ftb-generate-complist` (around 265): the prefix changes the row's text, and apply and the preview look
  rows up by the old text. With `description-prefix '> '`, `_describe` rows insert nothing and preview an
  empty `$word`. Verified (a ztst repro). The test at `test/fzftab.ztst:929` expects the broken `{tst }`. Fix:
  record shown text -> own text in `_ftb_row_map`, as group-row-source does; fix that test.
- [x] **split-switches is slow on long lists even when nothing splits.** (p2) [perf] (added 2026-12-12) (done 2026-12-12 10:58)
  `lib/-ftb-split-switches:18-28` unpacks each row with `local -A`: 0.9 s at 12k command-word rows with no
  switches. Fix: return early when no row's word starts with `-`, then count per group with vectorized filters.
- [x] **Other per-row loops on large lists.** (p3) [perf] (added 2026-12-12) (done 2026-12-12 14:31) At 12k rows: `-ftb-order-groups`
  reordering 371 ms; prompt-group-color's loop (`lib/-ftb-fzf:160`) 111 ms (vectorized: 6 ms); the words file
  (`lib/-ftb-fzf:113-126`) 114 ms at 5000 rows, on every list with a preview, read or not; description style,
  prefix and second color add 370 ms to the pure-zsh display loop. Fix: vectorize; build the words file only
  when `preview-colors` or `group-color-map` is set.
  Done (nj.80), at 12k rows: reorder 448 -> 129 ms, prompt groups 111 -> 9 ms, words file (5000) 105 -> 31 ms,
  kept for every previewed list; description-prefix was 11 s, not 370 ms (its row map, one element per row),
  now 1.7 s with all three styles.
- [x] **The display loop's per-row string work.** (p3) [perf] (added 2026-12-12) (done 2026-12-12 15:32) `lib/-ftb-generate-complist`'s
  loop: 680 ms at 12k plain rows, 1.7 s with description-style, -prefix and a second color. Whole-array
  substitutions for the description split (name, ` -- `, rest) would take most of it; the file and icon
  branches stay per row.
  Done (nj.81): lists without file, icon or row-source rows are built and styled by whole-array
  substitutions, 12k rows plain 660 -> 370 ms, styled 1.7 -> 1.1 s, byte for byte the loop's output (26
  cases compared). Found on the way: zsh keeps an expansion's heap memory until the function returns, and
  each held 12k-row array slows the next expansion (4.7 s unwrapped); the steps run in anonymous functions.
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
- [x] **back-trigger splits quoted words and goes past `;`.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 10:55) `fzf-tab.zsh:471-477`
  splits on spaces and `/`: `git commit -m "fix the bug" --amen` becomes `git commit -m "fix the `, and
  `ls; cd foo` becomes `ls; ` (README: never past the command word). Verified. Fix: find the boundary with
  `${(z)LBUFFER}`, or store the cut point from `$words`/`CURRENT` in `-ftb-complete`.
- [x] **A field value `group` misplaces rows after a reorder.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 13:07)
  `lib/-ftb-order-groups:60` takes the first `\0group\0`, which can be a value (`PREFIX=group` for
  `tst group<Tab>`): those rows keep their old group number and color. Verified. Fix: anchor on the key
  position, as `-ftb-split-switches` does.
- [x] **Hidden groups reach group-log and group colors as `__hide__N`.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 13:11) With
  `show-group brief|none`, groups are renamed before `-ftb-log-groups` and `-ftb-group-colors`: group-log
  records nothing (verified), and the words file and prompt-group-color may miss `group-color-map` (from the
  code). Fix: keep the real names for those consumers and hide only in the display.
- [x] **The second color recolors file names with a space.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 13:26)
  `lib/-ftb-generate-complist:261`: `my file` shows `my <SEC>file`, over file-icon-command's colors too.
  Verified. Fix: skip rows with a `realdir` or a row-source display. Related: without `color` in
  `single-group`, `group_colors2` is not reset like `group_colors` (line 34).
- [x] **Standalone `ftb-tmux-popup` prints `REPLY=...` and leaks globals.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 13:09)
  `lib/ftb-tmux-popup:66` re-declares the local `REPLY` from line 25, which prints it without
  `typeset_silent`; `popup_border_style`, `popup_border_color`, `line` and `use_fzf_default_opts` leak.
  Verified with the stub. Fix: drop `REPLY` there, declare the rest local.
- [x] **No fallback when `TMUX_PANE` is set but tmux is unusable.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 13:28)
  `lib/ftb-tmux-popup:31` checks only `$+TMUX_PANE`: tmux off PATH gives three "command not found" and status
  127 (verified); an inherited pane with no server (`sudo -E`) likely the same. Fix: fall back to `ftb-fzf`
  when `command tmux display-message -p` fails.
- [x] **#601: carapace `ls dir/<Tab>` opens with query `dir/` and 0 matches.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 10:59)
  Carapace leaves `dir/` in PREFIX but not in `hpre`. `lib/-ftb-generate-query:35-42`: when no row starts with
  the query, drop up to the last `/`. From the issue and the code; `~/.shell` uses carapace adapters.
- [x] **Missing tests.** (p2) [test] (added 2026-12-12) (done 2026-12-12 13:11) back-trigger with quotes and separators, a `group` field
  value with reordering, standalone popup stdout, hidden groups in group-log; fix the description-prefix test.

### Preview and config (`~/.shell`: `scripts/fzf-tab-preview`, `zsh/plugin-configs/fzf-tab.zsh`)

- [x] **A preview runs 5 to 7 help processes per cursor move.** (p1) [perf] (added 2026-12-12) (done 2026-12-12 09:20)
  `fzf-tab-preview:667-711`: a value after a subcommand runs `CMD SUB WORD --help`, `CMD SUB --help`, two topic
  tries per word of the group name, then `CMD help WORD`, one after another, uncached: 1.3-2.8 s on musicman
  values, 5 s on `sleeve cache` providers (`sleeve help <unknown>` alone 1.2 s). Fix: cache `CMD [SUB] --help`
  per list (fzf-tab's tmp dir) or command, mtime and width; run `CMD SUB WORD --help` only for words in SUB's
  Commands; run the topic tries in parallel under a 300 ms budget.
- [x] **A value named like a subcommand previews that subcommand.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 10:53)
  `fzf-tab-preview:703-709`: playlist `play` under `musicman shuffle` shows `musicman play`'s help. Verified.
  Fix: try the bare `CMD help WORD` only for field/filter groups, or skip it for words in `CMD --help`'s Commands.
- [x] **A switch before the subcommand loses the subcommand path.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 10:53)
  `fzf-tab-preview:636-646` stops at the first word that isn't the next context part:
  `test-progress -C /tmp watch --follow` shows no entry. Verified. Fix: skip switches and their values before
  matching the parts in order.
- [x] **Switches in split-switches' `[switches]` group get no help entry.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 10:53)
  `fzf-tab-preview:649` tests only `*option*`. Verified with `musicman --version`. Fix:
  `(*option*|*switch*|*flag*)`, as group-color-map.
- [x] **Example rows preview only their description.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 11:07) A row in the examples
  group (`play chill`) goes to `CMD SUB WORD --help` as one word. Show the help of the deepest subcommand the
  example names, with that example's lines highlighted. From the code.
- [x] **rofi switch previews never find an entry.** (p3) [perf] (added 2026-12-12) (done 2026-12-12 14:31) `rofi --help` has no
  Switches section; its topic pages (`rofi help matching`) are never tried for switches. Fix: on no entry, try
  `CMD help ${w##-#}` with its line-1 check, and skip `--help` for rofi.
  Done in ~/.shell 0.241.1 (`fzf-tab-preview`): the topic page is the fallback for any command; `rofi --help`
  stays (29 ms, cached), so no command is special-cased.
- [x] **Apostrophes in help text color as a quoted string.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 13:33)
  `fzf-tab-preview:510-520`: "test-progress's version and the shell repo's" is green from `'s` to `repo'`.
  Verified. Fix: a quote opens only at a token start or after `=`/`(`, and closes at a word end.
- [x] **The examples cache misses releases behind a wrapper.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 13:54)
  `zsh/plugin-configs/fzf-tab.zsh:400-404` keys on `${commands[cmd]:A}`'s mtime: musicman's wrapper dates from
  2026-11-22, its code from today. Fix: add `CMD --version` to the key, or an age limit.
- [x] **The examples parser stops at a blank line and mislabels examples with no explanation.** (p3) [bug]
  (added 2026-12-12) (done 2026-12-12 13:33) `zsh/plugin-configs/fzf-tab.zsh:416-428`: `%%$'\n\n'*` cuts the extras file; the next line
  is taken as the description even when it's a command. Verified. Fix: no cut; a description only at indent 6.
- [x] **The colors file loader drops a last row with no newline, and sets empty values.** (p3) [bug]
  (added 2026-12-12) (done 2026-12-12 13:33) `zsh/plugin-configs/fzf-tab.zsh:37`; also a save within the same second is missed (mtime has
  1 s resolution, line 32). Verified. Fix: `read ... || [[ -n $kind ]]`, skip rows with no value, key on mtime,
  size and inode.
- [x] **Preview tests.** (p2) [test] (added 2026-12-12) (done 2026-12-12 13:33) `__ftb_colors_load` (odd rows, removed rows, reload),
  preview cost (process count under the 300 ms budget), a switch before the subcommand, `[switches]`, a value
  named like a command, apostrophes; examples with a partial PREFIX, a blank line, no explanation.

### Features, docs, consistency

- [x] **A spec of the fork's zstyles in the repo.** (p2) [refactor] (added 2026-12-12) (done 2026-12-12 11:46) `lib/zstyles.tsv` with
  NAME, KIND, VALUES, DEFAULT, SUMMARY; fzx's settings.tsv reads it (its copy has drifted: it calls
  split-switches "switches with several names in rows of their own"), README's table can come from it, and a
  test fails when a zstyle the code reads has no row.
- [x] **Color zstyles take two forms.** (p2) [refactor] (added 2026-12-12) (done 2026-12-12 11:46) `group-colors` and
  `group-colors-secondary` take escape sequences, the others style words (`~/.shell` calls the private
  `-ftb-color`). Accept style words there too: a value not starting with `\e` goes through `-ftb-color`
  (`lib/-ftb-group-colors:17-18`). Also `group-header-style` takes attributes only (`lib/-ftb-generate-header`).
- [x] **Pass the zsh tag to previews as `$ftb_tag`.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 11:03) Store `$curtag` per row
  beside `context` in `-ftb-compadd`; the preview now guesses subcommand/switch/field from group names. Check
  `$curtag` is set there.
- [x] **A key that jumps to the highlighted row's group.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 11:05) A third
  `switch-group` key: `ftb-switch-group` reads the row's id from `{n}`, as prompt-group-color does.
- [x] **#596: open the list after inserting the unambiguous prefix.** (p3) [feature] (added 2026-12-12) (done 2026-12-12 14:03) Opt-in
  `show-after-unambiguous` at the fast path (`fzf-tab.zsh:262-271`); help-format switches all share `-`.
- [x] **Show the focused row's group name.** (p3) [feature] (added 2026-12-12) (done 2026-12-12 14:02) `prompt-group-label` beside
  prompt-group-color, through fzf's `change-list-label` in the same focus bind (`lib/-ftb-fzf:156-166`).
  Done as a prefix to the prompt (`option > `): a list label needs a list border, which `--border=none`
  setups lack.
- [x] **Per-group counts in the header.** (p3) [feature] (added 2026-12-12) (done 2026-12-12 13:59) `group-header-count`: `commands 12`.
- [x] **Record rows with no description.** (p3) [feature] (added 2026-12-12) (done 2026-12-12 14:16) Per group and command in group-log
  (or a `missing-desc-log`), so tools missing completion data show up (fzx's seen mode).
- [x] **`*example*` last in the default group-order.** (p3) [feature] (added 2026-12-12) (done 2026-12-12 13:56)
  `lib/-ftb-order-groups:13`; `~/.shell` restates the whole default to do it. README says nothing on it.
- [x] **Two vocabularies for brackets, three list separators.** (p3) [refactor] (added 2026-12-12) (done 2026-12-12 14:24)
  `group-header-brackets always|focus|none` vs preset `brackets|focus-brackets|no-brackets`; lists by space or
  comma, dashes, ` | `. Accept both bracket forms. Done for the brackets; the separators stay, each documented
  where its zstyle is.
- [x] **`fzf-tmux-width-factor` adds cells and lacks the `popup-` prefix.** (p3) [refactor] (added 2026-12-12) (done 2026-12-12 14:24)
  Alias `popup-width-pad`, keep the old name; and `popup-max-height` counts rows while `popup-max-width` counts
  cells: say so in fzx's rows.
- [x] **Docs.** (p3) [docs] (added 2026-12-12) (done 2026-12-12 14:24) `lib/-ftb-color:4` says `default` is the terminal's color (fzf's
  `fg` per README); README doesn't say the words file is built on every previewed list.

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

- [x] **Edit zstyle settings and global colors in fzx's fzftab module.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 05:38)
  fzx 0.188.0: fzftab:colors (roles from `fzf-tab-preview --roles`), fzftab:settings, alt-e/alt-E
  second colors in groups and cycle.
  Done here (2026-12-12): the tsv format and ~/.shell's loader (shell 0.231.0), the seeded set and
  color rows, `fzf-tab-preview --roles`. Handed to the fzx session (fzx 0.187.x): the
  fzftab:colors and fzftab:settings modes and second-color editing; it confirmed the format.
  New `fzx -m fzftab:settings` and `fzftab:colors` modes over new row kinds in `fzf-tab-colors.tsv`
  (`set NAME VALUE`, `color ROLE STYLE`), loaded by `__ftb_colors_load` into zstyles. Settings: the
  simple scalar ones (description-prefix, description-style, prefix, show-group, single-group,
  group-header-*, popup-min-size, fzf-pad, ...); bindings and preview commands left out. Colors:
  description (gray), description_prefix (gray), program_name (bold white), arguments (dim yellow),
  quoted_string (light green), example_description (italic gray).
- [x] **description-prefix zstyle.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 05:12) The ` -- ` before a row's
  description as a setting (default `-- `), colored by its own role, apart from the description.
- [x] **A second color per assignment.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 05:12) map/cycle rows take an
  optional second STYLE: the first word of a multi-word name (`recommend` in `recommend add`, a
  switch before its sub-switches) in the first, the words after it in the second; rows, header and
  help previews.
- [x] **Help preview coloring by value.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 05:21) `scripts/fzf-tab-preview`:
  group items in the dim of their group's color (global roles stay full); the program name
  (program_name) in line 1, Usage and Examples; global roles by pattern (UPPERCASE arguments,
  quoted strings); group items by their value (`context:Study` a filter, `context=Study`,
  `context=+Study`, `context=-Study` an assignment: value plus a space or an optional suffix pattern).
- [x] **Descriptions and examples for every completion item.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 05:33)
  Done here (2026-12-12): the rule ("Completion data" in ~/.claude/CLAUDE.md's --help format) and
  the preview side (fzf-tab-preview shows `CMD help WORD` for a field). Handed to the musicman
  session: field summaries in its completion and `musicman help FIELD` pages, from one catalog.
  musicman 1.150.0 has them (cli/lib/fields/catalog.js; quoted `"~mood:Mellow"` forms colored by
  shell 0.231.3). The other tools follow through each repo's help-format TODO item.
  Data beyond --help: tag names' descriptions for filters and assignments (musicman `context --
  multi-value tags that describe activity or scenario`), and their previews repeat it with colored
  usage examples. A general rule for completion generation (each item a description and examples);
  where the rule is written (CLAUDE.md's --help format) is the user's call.
- [x] **Examples group.** (p3) [feature] (added 2026-12-12) (done 2026-12-12 05:33) A last group, `examples`, from the help
  and preview Examples, filtered by the words already typed (`musicman recommend <Tab>` lists
  `list`, `play chill` for `musicman recommend list`, `musicman recommend play chill`); each example
  needs its describing line. Extra examples from a file. Done in shell 0.232.0 (`_ftb_examples`,
  fzf-tab-examples), with nj.66 keeping the group out of split-switches.
- [x] **A back key: up one word and complete again.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 04:25) ctrl-backspace
  and alt-u in fzf: drop the last word (back to the previous space, or `/` in a path) and list the
  completions there (`musicman recommend <Space>` then back lists `musicman `'s).
- [x] **alt-? layouts flip too in a bottom-up popup.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 05:05) fzfrc's
  `change-preview-window(...)` (and fzf-tab's own binds) put `down` layouts under the prompt there;
  re-bind them with down turned to up, inside change-preview-window only.
- [x] **Preview above a bottom-up popup.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 04:19) `lib/ftb-tmux-popup`: a popup
  above the cursor lists bottom-up (`--layout=default`); a preview `down` (the `<40(down,...)`
  alternative too) then sits beside the prompt. Turn down into up there.
- [x] **docker's completion lists help text as commands.** (p3) [bug] (added 2026-12-12) (done 2026-12-12 05:24) The vendor
  `/usr/share/zsh/vendor-completions/_docker` (felixr, 2013) parses `docker`'s output from
  `Commands:` to the end, so Global Options' wrapped text becomes rows (`daemon`, `default`,
  `"/home/nicholas/.docker")`, `-c,` with `--context string ...` as its description). Fix in
  `~/.shell`: load docker's own cobra completion (`docker completion zsh`) ahead of it in fpath.
- [x] **Split switches from commands in a mixed group.** (p2) [feature] (added 2026-12-12) (done 2026-12-12 04:28) A group
  holding both subcommands and switches (`docker <Tab>`) splits into `commands` and `switches`,
  the rows starting with `-` going to switches; a group with no `-` rows stays as it is.
- [x] **alt-? reaches only fzfrc's layouts 1, 3 and 4.** (p2) [bug] (added 2026-12-12) (done 2026-12-12 04:21)
  Cause: change-preview-window keeps fzf-flags' `<40(down,50%)` alternative; fixed in fzfrc 0.4.2
  (each layout ends in `<1(right)`).
  `~/.config/fzf/fzfrc`'s `change-preview-window(...)` cycle in fzf-tab; find why 2, 5, 6, 7 show
  nothing new (`next,30%` is no position).
- [x] **The first next-group from all goes to group 2.** (p3) [feature] (added 2026-12-12) (done 2026-12-12 04:18)
  `lib/ftb-switch-group`: the all view lists group 1 first, so the first next key of a list skips
  to group 2; previous, and later next keys, keep the ring.

### Placements (completed 2026-12-11)

- [x] **Placements like fzx's.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 20:23) `placements` (inline, split:DIR,SIZE,
  popup, float:SPEC) cycled by `placement-cycle` (ctrl-^ in ~/.shell); a popup or float reopens at the
  window's new size after a resize, with its query and cursor.

### Loading (completed 2026-11-22)

- [x] **zinit loads the local `upstream` branch, not `master`.** (p1) [chore] (done 2026-11-22 03:10) The checkout was
  switched to `upstream` (upstream's code, 24105b1) on 2026-10-22, so none of the fork's features
  (popup options, `use-fzf-default-opts`, the space continuous trigger) run in new shells, and
  `~/.shell`'s zstyles for them do nothing. `master` now has upstream's code merged in. Switch the
  checkout to `master` (`git switch master`), then open a few shells and try completions (paths,
  git, a tmux popup) before relying on it. With `master` loaded, set
  `zstyle ':fzf-tab:*' active-group-style bold,italic` in `~/.shell` to keep the old header look.
  Done 2026-11-22: the checkout is on `master` (1.3.0+nj.2), `~/.shell` 0.125.1 sets
  `active-group-style bold,italic` and the two-key `continuous-trigger`; paths, git and systemctl
  completions checked in fresh shells under tmux.

### Performance (completed 2026-11-22)

- [x] **util.zsh forks `date` at every shell start.** (p2) [perf] (done 2026-11-22 03:32) `__START_TIME=$(date +%s)` runs
  when fzf-tab.plugin.zsh sources util.zsh; use `$EPOCHSECONDS` (zsh/datetime) or drop it. The
  `date` calls inside `__util_log` fork per log line too.
  Done 2026-11-22 (1.3.0+nj.3): `$EPOCHSECONDS` and `strftime`; it was also re-sourced by
  `lib/-ftb-fzf` at every completion, which no longer happens. Test: "util.zsh ... runs no date".
- [x] **ftb-tmux-popup sources util.zsh on every popup.** (p3) [perf] (done 2026-11-22 03:32) Only for logging helpers
  that are commented out at their call sites.
  Done 2026-11-22 (1.3.0+nj.3): no longer sourced there; its logging calls stay commented out.

### Tests (completed 2026-11-22)

- [x] **No tests for the fork's popup options.** (p3) [test] (done 2026-11-22 03:46) `test/fzftab.ztst` covers
  completion, not `lib/ftb-tmux-popup` (it needs tmux); a test with a stub `tmux` that records the
  `display-popup` arguments would cover the size and border options.
  Done 2026-11-22 (1.3.0+nj.4): `test/popup-tmux` plus three cases. The end-to-end one found
  that the popup ran by path in a separate zsh and ignored every popup zstyle (fixed).

### Upstream fixes for this setup (completed 2026-11-22)
- [x] **Tab inside a word does nothing with `complete_in_word` (upstream #603).** (p2) [bug] (done 2026-11-22 04:44)
  `ls ab|x` with two matches never opens fzf, and Tab again repeats the no-op. `~/.shell` sets
  `COMPLETE_IN_WORD`. Conflicts with master in `fzf-tab.zsh`.
  Done 2026-11-22 (1.3.0+nj.8): #603's comparison and its test.
- [x] **Case-insensitive matches insert one case-twin (upstream #589, PR #600).** (p2) [bug] (done 2026-11-22 04:43) With
  `m:{a-z}={A-Z}` (in `~/.shell`'s `matcher-list`), `Foo` and `foo` both matching makes zsh report
  one as unambiguous and fzf-tab inserts it without the picker. Conflicts in `fzf-tab.zsh`.
  Done 2026-11-22 (1.3.0+nj.7): `-ftb-unambiguous-safe` combines #597, #576 and #600, with their tests.
- [x] **Subsequence matchers bias toward one candidate (upstream #560, PR #576).** (p2) [bug] (done 2026-11-22 04:43)
  `~/.shell`'s last `matcher-list` entries (`r:[[:ascii:]]||[[:ascii:]]=**`) produce a
  `compstate[unambiguous]` that is not a substring of every candidate; fzf-tab inserts it instead
  of showing the picker. Conflicts in `fzf-tab.zsh`; take it with #597 below, same code.
  Done 2026-11-22 (1.3.0+nj.7): `-ftb-unambiguous-safe` combines #597, #576 and #600, with their tests.
- [x] **The unambiguous fast path can rewrite the word destructively (upstream PR #597).** (p2) (done 2026-11-22 04:43)
  [bug] Two guards on the fast path in `-ftb-complete` (unambiguous shorter than the word, or not
  a prefix of it). Same block as #576 and #600: merge the three together.
  Done 2026-11-22 (1.3.0+nj.7): `-ftb-unambiguous-safe` combines #597, #576 and #600, with their tests.
- [x] **Carapace's pre-quoted words get a literal double backslash (upstream #503, PR #584).** (done 2026-11-22 04:31)
  (p2) [bug] `path\\ file` lands on the command line for completions that come through carapace
  (`~/.shell`'s zsh-complete caches carapace gap adapters). Merges cleanly. Related: #601, a
  carapace file completion inside a directory starts with query `dir/` and shows 0/N (no PR).
  Done 2026-11-22 (1.3.0+nj.5): #584 cherry-picked, plus a test (`-Q` words with a doubled
  backslash). `~/.shell`'s carapace adapter ran its completer in a subshell and completed nothing
  until 0.126.2, which is why this never showed here.
- [x] **Carapace's common prefix still gets a double backslash.** (p2) [bug] (done 2026-11-22 04:43) With a partial
  unquoted word (`dockerd --config-file my<Tab>`, files `my file.json` and `my other.json`), zsh
  itself reports `compstate[unambiguous]` as `my\\ ` (carapace's doubly quoted words), and
  fzf-tab's fast path inserts it; plain zsh inserts `my\ `. #584 only fixes the words fzf-tab
  stores. Compare how plain zsh arrives at one backslash, then either fix the fast path's
  unambiguous string the same way or skip the fast path for `-Q` words with `\\`. An empty word
  works (both give `my\ `).
  Done 2026-11-22 (1.3.0+nj.7): #597's check (the string must start a candidate) covers it, since
  #584 stores the words with one backslash; test "carapace's doubly quoted words".
- [x] **fzf reads `FZF_DEFAULT_OPTS_FILE` inside fzf-tab (upstream PR #505).** (p2) [bug] (done 2026-11-22 04:47) fzf-tab
  clears `FZF_DEFAULT_OPTS` but fzf still reads the file, and `~/.config/fzf/fzfrc` sets
  `--preview="fzf-preview {}"` (fzf-tab's `{}` is its NUL-separated line, not a path) and
  `--history=...` (completion queries end up in fzf's search history). Ignore the file unless
  `use-fzf-default-opts` is yes, as #505 does, and decide whether `~/.shell` should keep
  `use-fzf-default-opts yes` or pass only the bindings it wants through `fzf-flags`. Conflicts in
  `lib/-ftb-fzf` and `lib/ftb-tmux-popup`.
  Done 2026-11-22 (1.3.0+nj.9): the file follows `use-fzf-default-opts`; with it, `--no-history`
  and `--no-preview` (where no fzf-preview) on the command line. `~/.shell` keeps
  `use-fzf-default-opts yes`, so fzfrc's colors and bindings stay.

### Upstream fixes, other (completed 2026-11-22)
- [x] **`autoload ... --` registers a function named `--` (upstream #593, PR #598).** (p3) [bug] (done 2026-11-22 04:57)
  `fzf-tab.zsh:440`. Not visible in this shell (no `--` function after loading), but the line is
  wrong as written. Merges cleanly.
  Done 2026-11-22 (1.3.0+nj.10): #598 cherry-picked.
- [x] **`compadd -x` inserts the message as a match (upstream PR #592).** (p3) [bug] (done 2026-11-22 05:01) `zparseopts`
  keeps `-x` in `$_mesg`, so `builtin compadd -x $_mesg` passes the option twice. Conflicts in
  `lib/ftb-tmux-popup`.
  Done 2026-11-22 (1.3.0+nj.11): quoted as `${_mesg[-x]}`; the PR's `$_mesg[2]` drops the message
  (the existing WARN case caught it).
- [x] **Messages from `_message` and `compadd -x` disappear (upstream #604).** (p3) [bug] (done 2026-11-22 06:35) When the
  widget returns 0 without candidates, zsh's message is wiped. No PR yet.
  Done 2026-11-22 (1.3.0+nj.14): the issue's fix; no test of its own (it needs Tab bound to a
  wrapper before fzf-tab loads, and this file loads fzf-tab once for all cases).
- [x] **Group switching with identical group colors (upstream #581, PR #585).** (p3) [bug] (done 2026-11-22 05:01) The
  switch filters by color, so two groups with the same color switch together. Conflicts in
  `test/fzftab.ztst` only.
  Done 2026-11-22 (1.3.0+nj.11): cherry-picked with its tests.
- [x] **`$realpath` empty in execute bindings (upstream #575, PR #577).** (p3) [bug] (done 2026-11-22 04:57) Bindings like
  `ctrl-e:become(nvim $realpath)` get nothing. Merges cleanly.
  Done 2026-11-22 (1.3.0+nj.10): #577 cherry-picked.
- [x] **External `sort -u` only with GNU sort (upstream #602, PR #595).** (p3) [bug] (done 2026-11-22 04:57) BSD sort
  drops CJK-only differences; harmless on Linux, but the fix is small. Merges cleanly.
  Done 2026-11-22 (1.3.0+nj.10): #595 cherry-picked.
- [x] **`builtin cd` in the module build (upstream PR #594).** (p3) [bug] (done 2026-11-22 04:57) A `cd` function
  (zoxide) breaks `build-fzf-tab-module`. Merges cleanly.
  Done 2026-11-22 (1.3.0+nj.10): #594 cherry-picked.
- [x] **Nested popup with `--tmux`/`--popup` in fzf's options (upstream #587, PR #588).** (p3) (done 2026-11-22 05:01)
  [bug] Not in `fzfrc` today; matters once the popup is used with `use-fzf-default-opts`.
  Conflicts in `.gitignore` and `lib/ftb-tmux-popup`.
  Done 2026-11-22 (1.3.0+nj.11): `--no-tmux` when the defaults (variable or file) have one.
- [x] **Extra space before the completion with a right prompt (upstream #535).** (p3) [bug] (done 2026-11-22 06:35) Seen
  with starship's left and right prompts; check with p10k's right prompt here before anything else.
  Not reproduced 2026-11-22: the report needs oh-my-zsh and starship's right prompt; dozens of
  completions in tmux captures with p10k's right prompt today left the line in place.
- [x] **Continuous trigger on `pass` entries (upstream #367).** (p3) [test] (done 2026-11-22 06:35) `pass` paths are not
  real directories (no realdir), so `/` is query input and space accepts; confirm that is what
  `pass <Tab>` should do now that space continues.
  Checked 2026-11-22: `_pass` completes entries with `_values` (no realdir), so `/` stays query
  input (narrow with `email/`) and space accepts the entry, which is what #367 asks for.

- [x] **Temporary files left when a shell dies mid-completion.** (p3) [bug] (done 2026-11-22 06:35) `lib/-ftb-fzf`
  removes `$tmp_dir/*.$$` after fzf returns, so a shell killed while fzf is open (a closed
  terminal, a killed tmux server) leaves its `compcap`/`completions`/`groups`/`ftb_preview_init`
  files in `${TMPPREFIX:-/tmp/zsh}-fzf-tab-$USER` (4 from 2026-11-14 there). Remove files of
  PIDs that no longer exist when the directory is next used.
  Done 2026-11-22 (1.3.0+nj.14): removed when the directory is next used; test.

### CI and build (completed 2026-11-25)
- [x] **CI has never run on the fork.** (p2) [test] (done 2026-11-25 16:19) Actions is enabled for `njhoffman/fzf-tab`,
  but no workflow run exists: GitHub holds workflows on forks until they are enabled in the
  repository's Actions tab (a one-time click; needs the web UI). The workflows run the suite on
  Ubuntu and Arch, with and without the binary module.
  2026-11-22: enabled in the Actions tab (Linux, macOS and Zsh workflows active); tick after the
  first run on a push to master.
  Done 2026-11-25: the fork consent in the Actions tab; first runs on 1.3.0+nj.16 (f1c1950):
  Linux, Zsh and macOS all passed, with and without the C module.
- [x] **Build the binary module on the hosts.** (p3) [perf] (done 2026-11-25 16:03) `FZF_TAB_MODULE_VERSION` is unset
  here, so list-colors go through the pure-zsh zsh-ls-colors. `build-fzf-tab-module` builds
  0.2.2 from the fork's (reformatted) source and the suite passes with it (checked 2026-11-22 in a
  scratch worktree). Have zinit build it (`atclone`/`atpull'build-fzf-tab-module'` on the plugin
  in `~/.shell`'s `widgets.zsh`), so new hosts get it too; it clones zsh's source (network).
  Done 2026-11-25: `~/.shell` 0.131.0 builds it on zinit clone and update (`atclone`/`atpull`);
  built on charon by hand (its plugin directory is this checkout). Building it found the gap
  fixed in 1.3.0+nj.16.

### Cleanup (completed 2026-11-25)
- [x] **A custom `fzf-command` is ignored.** (p3) [bug] (done 2026-11-22 06:02) `lib/-ftb-fzf` replaces any
  `fzf-command` other than `ftb-tmux-popup` with `ftb-fzf` (`$commands[fzf]`), so upstream's
  `zstyle ':fzf-tab:*' fzf-command sk` (or an fzf with flags) no longer works. Run the configured
  command, and fall back to `ftb-fzf` only for the default.
  Done 2026-11-22 (1.3.0+nj.12): only `fzf` becomes `ftb-fzf`; test with a stub command.
- [x] **Debug log path.** (p3) [bug] (done 2026-11-22 03:46) `__LOGDIR='/tmp/fzf-tab/'` makes the trace file
  `/tmp/fzf-tab/-PID-fzf-tab-N.log` (a leading dash, a directory that may not exist); upstream used
  `${TMPPREFIX:-/tmp/zsh}-PID-fzf-tab-N.log`. Pick one and create the directory.
  Done 2026-11-22 (1.3.0+nj.4): `${TMPPREFIX:-/tmp/zsh}-fzf-tab-$USER/debug-PID-N.log`, the
  directory created with mode 700.
- [x] **Unfinished stubs and TODO comments.** (p3) [refactor] (done 2026-11-22 06:56) `fzf-tab-complete-popup() { }` is an
  empty widget ("if TMUX available force popup"); `__util_log` is half commented out; the
  `# __log_*` call sites in `lib/ftb-tmux-popup` and `fzf-tab.zsh` do nothing. Finish or remove.
  Done 2026-11-22 (1.3.0+nj.15): removed (`util.zsh`, the stub widget, the dead log calls);
  upstream's own TODO comments stay.
- [x] **Generated `README` man page.** (p3) [docs] (done 2026-11-22 03:46) zinit's z-a-man writes `README` (ronn output,
  September 2023) next to `README.md`; it is stale. Stop committing it (`.gitignore`) or
  regenerate it with each release.
  Done 2026-11-22 (1.3.0+nj.4): untracked and ignored; z-a-man still writes it locally.
- [x] **Document the fork's zstyles in README.md.** (p3) [docs] (done 2026-11-22 03:46) The popup options,
  `use-fzf-default-opts`, `fzf-tmux-width-factor` and the multi-key `continuous-trigger` are only
  in the code and CHANGELOG.md.
  Done 2026-11-22 (1.3.0+nj.4): README.md "Fork additions".

### Robustness (completed 2026-11-26)

- [x] **Focus events type I or O on a tmux pane switch.** (p2) [bug] (done 2026-11-26 23:04) `ftb-fzf` runs
  `$commands[fzf]`, past fzx's `fzf` function that turned focus reporting off, so `\e[I`/`\e[O`
  reached fzf (or, with the popup, the command line). `-ftb-fzf` now turns it off around fzf;
  `focus-reporting restore` turns it on after (1.3.0+nj.17).

- [x] **Sourcing fzf-tab again with the C module loaded asks to rebuild it.** (p2) [bug] (done 2026-11-26 23:33)
  `fzf-tab.zsh:586` unsets `FZF_TAB_MODULE_VERSION` unconditionally, right above upstream's #559
  guard that keeps it when the module is already loaded (the nj.6 re-merge kept both). A second
  `source` (a `source ~/.zshrc`, a plugin reload) then finds the version empty, prints
  "parameter `FZF_TAB_MODULE_VERSION' already deleted" from `zmodload -u`, prompts "fzftab module
  needs to be rebuild" (`read -q`) and sources zsh-ls-colors too. Reproduced 2026-11-26 with the
  module built here. Drop line 586; test: source twice, the version stays `0.2.2`, no prompt.
  Done 2026-11-26 (1.3.0+nj.18): the unconditional unset is gone; test "sourcing fzf-tab again".
- [x] **The temporary directory is trusted without checking who owns it.** (p2) [bug] (done 2026-11-26 23:33)
  `lib/-ftb-fzf:11` uses `${TMPPREFIX:-/tmp/zsh}-fzf-tab-$USER` if it exists (`[[ -d ]]`),
  else `mkdir` with the umask (775 here); `lib/ftb-tmux-popup:53` the same. Files in it are
  sourced: `ftb_preview_init.$$` by every preview and binding, `fzf-$$` by the popup. On a
  multi-user host another user can create that predictable path first and swap those files
  (code runs as you). Upstream has the same code. `mkdir -p -m 700`, then require `-O` and not a
  symlink (else stop with a message, or fall back to `$XDG_RUNTIME_DIR`); `-p` also covers a
  `TMPPREFIX` whose parent does not exist yet.
  Done 2026-11-26 (1.3.0+nj.18): `-ftb-tmp-dir` (700, owned, no symlink; else
  `$XDG_RUNTIME_DIR/fzf-tab` with a notice; a loose own directory is made 700), also for
  fzf-tab-debug's logs.
- [x] **The tmux popup ignores a one-line status bar at the top.** (p3) [bug] (done 2026-11-26 23:33)
  `lib/ftb-tmux-popup:43-49` adds `#{status}` to the cursor row when `status-position` is `top`,
  but tmux reports `on` (not 1) for a one-line status; in arithmetic `on` is an unset parameter, so
  the offset is 0 and the popup's row and height bound are one line off (upstream #270 assumed a
  number). This tmux has `status on`, `status-position top`; not visible now since `~/.shell`
  uses `fzf-command fzf`. Map `on`→1, `off`→0, numbers as they are; test with
  `POPUP_SCREEN='... on top'` (all popup tests use `on bottom`).
  Done 2026-11-26 (1.3.0+nj.18): `on` is 1, numbers as they are; tests with `on top` and `2 top`.
- [x] **`fzf-tmux-width-factor` is 0 when `ftb-tmux-popup` runs on its own.** (p3) [bug] (done 2026-11-26 23:33) The
  popup reads `fzf_tmux_width_factor` from `-ftb-fzf`'s scope (`lib/-ftb-fzf:55`), so
  `ls | ftb-tmux-popup` gets 0, not the documented default 5. Read the zstyle in
  `ftb-tmux-popup` itself, as it does for the other popup options.
  Done 2026-11-26 (1.3.0+nj.18): the popup reads the zstyle itself.
- [x] **`disable-fzf-tab` leaves fzf-tab bound in other keymaps.** (p3) [bug] (done 2026-11-26 23:33) Enabling binds `^I`
  and `^X.` in both `emacs` and `viins`; disabling rebinds `^I` only in the current main keymap and
  leaves `^X.` on `fzf-tab-debug`, so the other keymap's Tab calls `fzf-tab-complete` with
  `_ftb_orig_widget` unset. `fzf-tab.zsh:428` also unsets `_ftb_orig_list_groupded` (typo, the
  variable stays). Upstream's code; restore both keymaps and fix the name.
  Done 2026-11-26 (1.3.0+nj.18): enable records `^I` and `^X.` per keymap (`_ftb_orig_binds`),
  disable puts each back; the name is fixed.
- [x] **No fzf installed gives "command not found: --ansi".** (p3) [bug] (done 2026-11-26 23:33) `lib/ftb-fzf` runs
  `$commands[fzf] $@`, and `lib/ftb-tmux-popup:121` writes `$commands[fzf]` into the popup's
  command: with no fzf on `PATH` both are empty and the first fzf option becomes the command. Print
  a clear message (and return non-zero) when `$+commands[fzf]` is 0.
  Done 2026-11-26 (1.3.0+nj.18): Tab falls back to zsh's completion with a notice once; ftb-fzf
  and the popup say "fzf not found on PATH" and return 127.

### Docs (completed 2026-11-26)

- [x] **README.md misdescribes or omits some fork behavior.** (p3) [docs] (done 2026-11-26 23:48) "Fork additions" calls
  `popup-max-height`/`popup-max-width` "upper bounds for the popup, in cells", but the height bounds
  the list rows (the popup gets 4 more: max-height 3 gives `-h 7` in the tests). It does not say
  that `use-fzf-default-opts` also governs `FZF_DEFAULT_OPTS_FILE`, or that `--no-history` (and
  `--no-preview` without an `fzf-preview`) are always passed. The badges and Install section point
  at Aloxaf's repository and CI, not the fork's; decide whether the fork's README says so.
  Done 2026-11-26 (1.3.0+nj.19): the popup bounds and the defaults' handling are described;
  a note under the title says it is the fork, and the badges point at the fork.

### Tests and upkeep (completed 2026-11-26)

- [x] **The local suite only exercises the C module.** (p3) [test] (done 2026-11-26 23:48) With
  `modules/Src/aloxaf/fzftab.so` built (charon, since `~/.shell` 0.131.0), `fzf-tab.zsh` loads it
  in the tests too, so local runs never cover the pure-zsh `-ftb-compadd` loop and zsh-ls-colors;
  only CI's first step does, after a push (nj.16's bug was the reverse case). Add a switch (an
  environment variable the init checks, or a runner option that hides the `.so`) and run both
  locally.
  Done 2026-11-26 (1.3.0+nj.19): `FZF_TAB_NO_MODULE=1` skips the module; `runtests.zsh` runs
  each file without and then with it when it is built.
- [x] **Workflows use `actions/checkout@v1`.** (p3) [chore] (done 2026-11-26 23:48) All three workflows pin v1 (a
  deprecated Node runtime); move to `actions/checkout@v4`. The macOS workflow still runs no tests
  (upstream's FIXME, the test steps commented out); try enabling them now that CI runs on the fork.
  Done 2026-11-26 (1.3.0+nj.19): `actions/checkout@v5` (Node 24); the macOS test steps are on.
- [x] **`modules/Src/fzftab.c` is reformatted against upstream.** (p3) [refactor] (done 2026-11-26 23:48) Commit 8a8d275
  ("misc fixes", 2025-10) reflowed the whole file (811 lines changed, 99 with `-w`, apparently
  formatting only), so any upstream change to the module will conflict on merge. Restore
  upstream's formatting (`git checkout upstream/master -- modules/Src/fzftab.c`, after confirming
  no functional difference), as with the blank lines added to `fzf-tab.plugin.zsh` and
  `lib/-ftb-generate-header`.
  Done 2026-11-26 (1.3.0+nj.19): upstream's file restored (identical once whitespace is
  removed); the module builds and the suite passes with it.
- [x] **`~/.shell`'s fzf-tab config has dead entries.** (p3) [chore] (done 2026-11-26 23:48) In
  `~/.shell/zsh/plugin-configs/fzf-tab.zsh`: `FTB_POPUP_DEV` points at
  `~/.zinit/plugins/Aloxaf/fzf-tab/ftb-tmux-popup` (no such plugin; the script is in `lib/` and
  must be called by name), `FZF_BIN=${}` is unused, and `zstyle ':fzf-tab:*' multi-group` is read
  by neither the fork nor upstream. The change belongs in `~/.shell`.
  Done 2026-11-26 (`~/.shell` 0.138.7): the three entries are gone.

### CI (completed 2026-11-27)

- [x] **macOS CI fails the "case-insensitive twins" test.** (p2) [test] (done 2026-11-27 00:06) The first macOS test run
  (2026-11-26, run 45948195066, after nj.19 turned the steps on) fails `test/fzftab.ztst`'s
  "case-insensitive twins open the picker": macOS's default filesystem ignores case, so
  `touch xaaa Xaaa` makes one file, zsh completes it directly (`: xaaa `) and no picker opens.
  A filesystem difference, not a fzf-tab bug; Linux and every zsh version pass. Make the
  candidates with `compadd xaaa Xaaa` in a `_tst` (as the other matcher tests do) so the test
  does not depend on the filesystem, then see whether macOS passes the rest of the suite.
  Done 2026-11-27: candidates from compadd through `_description` (matcher-list needs its
  options); all three workflows pass, macOS with and without the module (run 45949398264).

### Tests (completed 2026-11-27)

- [x] **No test isolates the case-twins guard (upstream #600).** (p3) [test] (done 2026-11-27 00:21) With the
  `${(L)word} == ${(L)unamb}` check in `-ftb-unambiguous-safe` disabled, the whole suite still
  passes (checked 2026-11-27, with the file-based twins test and the compadd one alike): another
  fast-path check stops the insert first in "case-insensitive twins open the picker". Find a case
  only that check catches (#600's own report), or note which check makes it redundant.
  Done 2026-11-27 (1.3.0+nj.20): the tests ran with `menu true` left by earlier cases, so zsh
  never inserted and no fast-path check ran. With `menu` unset, the flat twins (`xaaa`, `Xaaa`)
  are caught by either the twins check or #576's segment check; the new case `A/xaaa`, `a/xaaa`
  (zsh's string `a/xaaa`, whose last segment is in both) only by the twins check.

### Preview context (completed 2026-12-11)

- [x] **Previews cannot tell where they complete.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 15:53) A preview
  gets `$word`, `$desc`, `$group` and `$realpath`, but not the completion context, so a group
  named `command` (`_describe -t commands command`, musicman's subcommands) looks the same as the
  command word's external commands, and `~/.shell/scripts/fzf-tab-preview` shows `view`'s man page
  for `musicman view`. Store each match's `$curcontext` in its compcap entry (`context`) and export
  it to the preview as `$ftb_context` (`complete:-command-:`, `complete:musicman:argument-rest`,
  `complete:musicman:options`). Test: the preview of a command word and of an option.

### Display and placement (2026-12-11) (completed 2026-12-11)

- [x] **Style a row's description apart from its name.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 18:11) A zstyle for the
  ` -- description` part of each row (default none; `~/.shell`: gray italic), applied after the group color.
- [x] **Group colors by name.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 18:11) `group-color-map PATTERN STYLE ...` (`command`
  `#00d7af`, `option` `#005fff`), ahead of the positional `group-colors`; exported to previews as
  `$ftb_color_map`, so a preview can use the same colors.
- [x] **Prompt in the highlighted row's group color.** (p3) [feature] (added 2026-12-11) (done 2026-12-11 18:11) A `focus` bind that
  recolors the prompt (fzf's own symbol kept) with the color of the focused row's group.
- [x] **Switch between inline fzf and the tmux popup while the list is open.** (p2) [feature] (added
  2026-12-11) (done 2026-12-11 18:11) A key (alt-^, as fzx) that closes fzf and reopens the same list, with the query, in the other
  placement; the next completion uses the configured `fzf-command` again. Plus a way to pick the placement for
  one completion (a widget argument or variable), for `~/.shell`'s ctrl-space (inline) and alt-n (popup).
- [x] **Popup preview layout.** (p3) [feature] (added 2026-12-11) (done 2026-12-11 18:11) `popup-layout horizontal|vertical`: the
  preview beside or below the list in the popup only.
- [x] **Group order by kind.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 18:11) `group-order PATTERN ...`, by
  default commands, options, the rest, files last, when nothing sets an order.
- [x] **The C module drops the last group's color.** (p2) [bug] (added 2026-12-11) (done 2026-12-11 18:11)
  `modules/Src/fzftab.c:471` compared the group index with `>=`: with as many groups as `group-colors`, the
  last one showed none (upstream has it too).

### File icons (completed 2026-12-11)

- [x] **File rows with icons.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 18:36) `file-icon-command`, run once
  per list over the file rows' paths (`~/.shell`: prettypath), the icon before each name.
- [x] **File names in the icon command's colors.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 18:54) `ICON<TAB>NAME`
  lines from `file-icon-command`; without them file rows fell back to fzf's own fg (red with `fg:1`).
- [x] **Directories in file lists: icon and color.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 19:43) Folder icon
  (a / on the path for the icon command); the / after a colored name no longer in fzf's red.
- [x] **Icons on same-named rows of other groups.** (p1) [bug] (added 2026-12-11) (done 2026-12-11 20:00) Keyed by
  group and name: the builtin `.` no longer shows the local directory's folder icon.

### Row sources (2026-12-11) (completed 2026-12-11)

- [x] **Rows and previews from fzx for known groups.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 18:46) `group-row-source PATTERN
  COMMAND`: COMMAND prints `WORD<TAB>DISPLAY` lines (an optional `<TAB>HEADER` first); the group's rows show
  DISPLAY, picked rows map back to their match, the header line shows HEADER for a lone group, and the preview
  gets `$ftb_row_source`. For `~/.shell`'s ps, systemd, docker, git, ssh, tmux, man and package lists through
  `fzx rows`.

### Header presets (completed 2026-12-11)

- [x] **Named header decorations.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 19:34) `group-header-preset`
  (`focus-brackets-bold`, `underline-brackets-bold`, ...), with `group-header-brackets` to override.

### Color editor (2026-12-11) (completed 2026-12-11)

- [x] **Record the group names completion meets.** (p2) [feature] (added 2026-12-11) (done 2026-12-11 19:36) `group-log FILE`: each
  new group name with its command, for `~/.shell`'s color editor (fzx module) to list the names to assign.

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
