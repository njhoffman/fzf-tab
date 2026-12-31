# fzf-tab

[![Zsh compability](https://github.com/njhoffman/fzf-tab/actions/workflows/zsh.yaml/badge.svg)](https://github.com/njhoffman/fzf-tab/actions/workflows/zsh.yaml)
[![GitHub license](https://img.shields.io/github/license/njhoffman/fzf-tab)](https://github.com/njhoffman/fzf-tab/blob/master/LICENSE)

> [!NOTE]
>
> This is [njhoffman/fzf-tab](https://github.com/njhoffman/fzf-tab), a fork of
> [Aloxaf/fzf-tab](https://github.com/Aloxaf/fzf-tab) that follows upstream and adds the zstyles in
> [Fork additions](#fork-additions); [CHANGELOG.md](CHANGELOG.md) lists the fork's changes. The
> install instructions below are upstream's: use `njhoffman/fzf-tab` in place of `Aloxaf/fzf-tab`
> for the fork.

Replace zsh's default completion selection menu with fzf!

[![fzf-tab demo](https://github.com/user-attachments/assets/09b06c8b-cf5b-4885-8020-441843f43909)](https://asciinema.org/a/293849)

<!-- markdown-toc start - Don't edit this section. Run M-x markdown-toc-refresh-toc -->

**Table of Contents**

- [fzf-tab](#fzf-tab)
- [Install](#install)
  - [Manual](#manual)
  - [Antigen](#antigen)
  - [Zinit](#zinit)
  - [Oh-My-Zsh](#oh-my-zsh)
  - [Prezto](#prezto)
- [Usage](#usage)
  - [Configure](#configure)
  - [Tmux](#tmux)
  - [Binary module](#binary-module)
- [Difference from other plugins](#difference-from-other-plugins)
- [Compatibility with other plugins](#compatibility-with-other-plugins)
- [Related projects](#related-projects)

<!-- markdown-toc end -->

# Install

> [!IMPORTANT]
>
> 1. make sure [fzf](https://github.com/junegunn/fzf) is installed
> 2. fzf-tab needs to be loaded after `compinit`, but before plugins which will wrap widgets, such as [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) or [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting)
> 3. Completions should be configured before `compinit`, as stated in the [zsh-completions manual installation guide](https://github.com/zsh-users/zsh-completions#manual-installation).

fzf-tab is continuously tested on selected Zsh releases; this fork's tests start from 5.3.1.

### Manual

First, clone this repository.

```zsh
git clone https://github.com/Aloxaf/fzf-tab ~/somewhere
```

Then add the following line to your `~/.zshrc`.

```zsh
autoload -U compinit; compinit
source ~/somewhere/fzf-tab.plugin.zsh
```

### Antigen

```zsh
antigen bundle Aloxaf/fzf-tab
```

### Zinit

```zsh
zinit light Aloxaf/fzf-tab
```

### Oh-My-Zsh

Clone this repository to your custom directory and then add `fzf-tab` to your plugin list.

```zsh
git clone https://github.com/Aloxaf/fzf-tab ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/fzf-tab
```

### Prezto

Clone this repository to your contrib directory and then add `fzf-tab` to your module list in `.zpreztorc`.

```zsh
git clone https://github.com/Aloxaf/fzf-tab $ZPREZTODIR/contrib/fzf-tab
```

# Usage

Just press <kbd>Tab</kbd> as usual~

Available keybindings:

- <kbd>Ctrl</kdb>+<kdb>Space</kbd>: select multiple results, can be configured by `fzf-bindings` tag

- <kbd>F1</kbd>/<kbd>F2</kbd>: switch between groups, can be configured by `switch-group` tag (fork: `all`,
  the first name in the header, is every group's rows, as the list opens, and a stop between the last
  group and the first; `group-all no` takes it out)

- <kbd>Alt</kbd>+<kbd>Enter</kbd>: insert the query instead of a match, can be configured by `print-query` tag

- <kbd>/</kbd>: trigger continuous completion (useful when completing a deep path), can be configured by `continuous-trigger` tag (one key or several; a space accepts the selection as an argument and completes the next one)

Available commands:

- `disable-fzf-tab`: disable fzf-tab and fallback to compsys

- `enable-fzf-tab`: enable fzf-tab

- `toggle-fzf-tab`: toggle the state of fzf-tab. This is also a zle widget.

## Configure

A common configuration is:

```zsh
# disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
# set descriptions format to enable group support
# NOTE: don't use escape sequences (like '%F{red}%d%f') here, fzf-tab will ignore them
zstyle ':completion:*:descriptions' format '[%d]'
# set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
# force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no
# preview directory's content with eza when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
# custom fzf flags
# NOTE: fzf-tab does not follow FZF_DEFAULT_OPTS by default
zstyle ':fzf-tab:*' fzf-flags --color=fg:1,fg+:2 --bind=tab:accept
# To make fzf-tab follow FZF_DEFAULT_OPTS, and the file FZF_DEFAULT_OPTS_FILE names
# (without it, both are cleared for fzf-tab's fzf).
# NOTE: This may lead to unexpected behavior since some flags break this plugin. See Aloxaf/fzf-tab#455.
# Two of their options are always turned off (fzf-flags can turn them on again): --history
# (completion queries would fill fzf's search history) and --preview, unless fzf-preview gives
# one (fzf-tab's rows are not paths).
zstyle ':fzf-tab:*' use-fzf-default-opts yes
# switch group using `<` and `>`; a third key (fork) goes to the highlighted row's group, and
# from a group back to all of them. Default: F1 F2, no third
zstyle ':fzf-tab:*' switch-group '<' '>' '^'
```

## Tmux

If you're using tmux >= 3.2, we provide a script `ftb-tmux-popup` to make full use of it's "popup" feature.

```zsh
zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
```

BTW, you can also use this script outside the fzf-tab.

```zsh
ls | ftb-tmux-popup
```

In this fork the public scripts are in `scripts/`, and run as commands too (`just install` links
them into `~/.local/bin`, with their completions and man pages; `just uninstall` takes them out):

- `ftb-fzf`: the fzf program, past any function or alias of that name. Used as `fzf` is.
- `ftb-tmux-popup`: the same in a popup. With nothing piped in, it lists the files under the
  directory (or what `FZF_DEFAULT_COMMAND` prints) as fzf does, in a popup of 80% by 70%. On its own
  it honors `FZF_DEFAULT_OPTS`.
- `ftb-zstyles`: checks the `:fzf-tab:` and `:completion:` zstyles a fresh shell sets, and prints the
  file and line of unknown styles, wrong values, invalid patterns, contexts that match nothing and
  assignments that a later one replaces. `ftb-zstyles FILE` checks one file (it sources it, with every program it calls by name left out), `zstyle -L |
  ftb-zstyles -` the current shell. It exits 1 on errors, with `--strict` on warnings too.

`man fzf-tab` lists the scripts, commands and every zstyle.

[![fzf-tab tmux popup demo](https://github.com/user-attachments/assets/151ff6a2-a637-4255-9e17-988a7416a0b3)](https://asciinema.org/a/367471)

For more information, please see [Wiki#Configuration](https://github.com/Aloxaf/fzf-tab/wiki/Configuration).

## Fork additions

This fork (`njhoffman/fzf-tab`) adds these zstyles to upstream's; see CHANGELOG.md for when.
`data/zstyles.tsv` lists every zstyle fzf-tab reads, upstream's and the fork's, with its kind,
values, default and a summary (fzx's settings mode reads it; a test keeps it complete). `man fzf-tab` describes
them all, also upstream's that have no example here (`query-string`, `show-group`, `disabled-on`, ...).

Continuous completion:

```zsh
# several keys: / goes on into a directory, a space accepts the selection as an argument
# and completes the next one (after a directory it adds the space; a lone next candidate
# is not inserted). One key, as upstream, still works. Default: /
zstyle ':fzf-tab:*' continuous-trigger / ' '
# when the matches share a longer prefix than the word typed, fzf-tab inserts it and stops, as zsh
# does; with this it then opens the list of the matches (upstream #596). Esc keeps the prefix.
# Default: no
zstyle ':fzf-tab:*' show-after-unambiguous yes
# list a lone match too after a / (not after a space): without it a / goes on through every directory with one
# entry, and can end in a file (upstream #304). Default: no
zstyle ':fzf-tab:*' show-single-after-trigger yes
# fewer matches than this are listed by zsh itself, below the line; the next Tab opens fzf-tab's list (upstream #96).
# Default: fzf-tab's list always
zstyle ':fzf-tab:*' min-candidates 4
# no space after a picked match, for a command or all (upstream #521). What a completer adds, a / or a =, stays,
# and so does the space of a match picked with one. Default: yes
zstyle ':fzf-tab:complete:abbr:*' accept-suffix no
# keys that go back a word instead: the list closes with nothing inserted, the command line
# loses the word being completed and the one before it, as the shell splits words (a quoted
# word goes whole), or in a path its last two segments (`cmd sub arg` -> `cmd `, `a/b/c` ->
# `a/`), and completion lists there. Never past the command word, the first after a `;`, `&&`,
# `|` and the like. Default: none
zstyle ':fzf-tab:*' back-trigger ctrl-bspace alt-u
```

The prefix (the part of the command line whose completions are listed):

```zsh
# word: complete the line without the word being typed, which is only the query: `git com` lists all of
# git's subcommands with the query com, and taking com out shows them. A path loses its last segment only
# (`src/co` lists src/), a switch keeps its dash, and a match that alone starts with the word is
# inserted as before. Looked up by the command (':fzf-tab:complete:git:*'). Default: default
zstyle ':fzf-tab:*' prefix-mode word
# a key that lists again in the other mode, with the query as it is. Default: none
zstyle ':fzf-tab:*' prefix-mode-key alt-w
# show the prefix after the prompt, and change it there: Backspace with an empty query turns the prompt into
# `edit prefix`, where typing changes the command and filters nothing. Enter lists its completions, Esc goes
# back to the list; closing the list with nothing picked leaves the command line as it was, and print-query's key
# (Alt-Enter) closes it with the edited one. Default: no
# (fzf 0.53 or newer. Backspace with an empty query closes the list otherwise)
# The list closes and opens again for each new prefix; in the popup, keys typed in that moment go to the shell,
# so there only enter does it unless prefix-edit-delay is set.
zstyle ':fzf-tab:*' prefix-edit yes
# milliseconds without a key after which the edited prefix is completed, still editing; no: only by enter.
# Default: 2000 in the terminal, no in the popup, a split or a float (fzf 0.65 or newer; an older one waits for
# enter)
zstyle ':fzf-tab:*' prefix-edit-delay 2000
# the key that edits the prefix. fzf does not tell where the cursor is in the query, so it is when the query is
# empty; a key with no use in a text (alt-e) does it with a query too. Default: backspace
zstyle ':fzf-tab:*' prefix-edit-key backspace
```

Group headers:

```zsh
# the selected group's header once you switch groups: bold (default), underline, none, and here
# any combination of bold, italic, underline and reverse (upstream PR #582's reverse and
# per-style combining, with italic), as separate words (bold italic, upstream's form) or
# comma-separated (bold,italic); none wins over the others
zstyle ':fzf-tab:*' active-group-style bold,italic
# the name all, first in the header and active as the list opens: every group's rows, a stop of its own
# for switch-group (default: yes). no: no such name, and the keys go around the groups only; the list
# still opens with every row, so its first switch by the next key goes to the second group
zstyle ':fzf-tab:*' group-all no
# the header line's layout: columns (default), each name in a column as wide as the longest,
# or compact, one space on each side of each name
zstyle ':fzf-tab:*' group-header-layout compact
# each name followed by how many rows its group has, dim (`commands 12`). Default: no
zstyle ':fzf-tab:*' group-header-count yes
# attributes for every name in the header line, not the rows (bold, dim, italic, underline,
# reverse); the active group's name drops dim when you switch groups, so dim sets the others
# off. Terminals may dim only truecolor or the 16 named colors (alacritty), not 256-color
# indexes: use 38;2;R;G;B group-colors for dim to show
zstyle ':fzf-tab:*' group-header-style dim
# with columns, each name left (default) or centered in its column
zstyle ':fzf-tab:*' group-header-align center
# the header's decorations as one name of dash-separated words: brackets (on every name),
# focus-brackets (on the active name only; the others keep a space on each side, so no name moves
# when you switch groups) or no-brackets, and the active name's styles bold, italic, underline,
# reverse. The descriptions format's own [ ] come off when a bracket word is given.
# underline-brackets-bold: [name] everywhere, the active one bold and underlined;
# focus-brackets-bold: only the active name in brackets, bold
zstyle ':fzf-tab:*' group-header-preset focus-brackets-bold
# either part on its own, over the preset: always, focus or none (or the preset's brackets,
# focus-brackets, no-brackets; a preset takes always, focus and none too); and the active style
zstyle ':fzf-tab:*' group-header-brackets focus
```

Sorting: a group is listed in the order its completer asks for (`compadd -V` and `-o nosort` keep the
completer's own, `-o match`, `numeric` and `reverse` say how to sort), which is also how a `sort` zstyle for one
tag arrives. The `sort` zstyle without a tag does the rest: `false` keeps the whole list as it came.
In a locale that skips symbols (`en_US.UTF-8` compares `git:log` as `gitlog`) a symbol inside a name counts
here all the same: `git`, `git:log`, `github`.

```zsh
zstyle ':completion:*:git-log:*:commits' sort false
zstyle ':completion:*:*:make:*' sort numeric
```

Height:

```zsh
# the most lines the list takes in the terminal: a number, or a part of the terminal's height. Default: two
# thirds, as upstream. A shorter list takes only what it needs, border, group lines and a preview below counted
# in, and a list that did not fit grows with the terminal (a pane made taller)
zstyle ':fzf-tab:*' fzf-max-height 80%
```

Group order and colors, and the description:

```zsh
# the order of the groups: patterns matched against each group's name (its header without
# colors, brackets or spaces, lowercased), each group in the place of the first pattern it
# matches; a lone * places every group no other pattern matches. Default: commands, then
# options, then the rest in the order they came, then files and directories, and examples last:
zstyle ':fzf-tab:*' group-order '*command*' '(*option*|*switch*|*flag*)' '*' '(*file*|*director*|*path*)' '*example*'
# a group that holds both switches (words starting with -) and other words, such as a command's
# subcommands with its global switches in one list, gives its switches to a group of their own:
# an options group already in the list, else a new one, switches, in the same format. Groups with
# no switch stay as they are, and so do a group of examples (*example*) and commands at the command
# word, whatever their names start with. Default: no
zstyle ':fzf-tab:*' split-switches yes
# a switch's short and long forms with the same description in one row (`-h, --help  -- show help`):
# long (the row inserts --help; the default with split-switches), short (it inserts -h) or no (the
# default without). Only when no other short or long switch of the group has that description
zstyle ':fzf-tab:*' combine-switches long
# colors by group name, over group-colors' colors by place: PATTERN STYLE pairs, each group
# taking the first pattern its name matches. A style is words: a color (#rrggbb, a 256-color
# index, black red green yellow blue magenta cyan white gray, bright-NAME (not of default), or SGR parameters
# like 38;5;80) and attributes (bold dim italic underline reverse). A color a pattern assigns
# leaves group-colors' cycle, so no other group repeats it; the cycle starts over past its end
zstyle ':fzf-tab:*' group-color-map '*command*' '#00d7af' '(*option*|*switch*)' '#005fff' file blue
# a second color: a name of several words (`recommend add` in a row, `docker command` in the
# header) has its words after the first in it, not after a word ending in a comma (`-c, --ctx`).
# In group-color-map as "STYLE | STYLE2"; for group-colors' cycle, group-colors-secondary by
# place, or "STYLE | STYLE2" in group-colors itself. group-colors and group-colors-secondary take
# a style (one entry per group: 'bold red') or an escape sequence, as upstream's group-colors does
zstyle ':fzf-tab:*' group-color-map '*command*' '#00d7af | #5f87af'
# the pattern `all` colors the header's name all. A color a pattern gives a group
# in the list is left out of the cycle there, so no other group repeats it
zstyle ':fzf-tab:*' group-color-map all '#87afff' '*command*' '#00d7af'
zstyle ':fzf-tab:*' group-colors-secondary '38;5;67' '#87afd7'
zstyle ':fzf-tab:*' group-colors 'red' '#5fafff | yellow' $'\e[32m'
# the description after a candidate's " -- " in its own style (default: the group's color)
zstyle ':fzf-tab:*' description-style gray italic
# every group's descriptions in one column (zsh aligns each group by itself): yes, or a number, the column's
# limit (yes: a third of the terminal, at most 40). A longer name pushes its own description out only.
# Default: no
zstyle ':fzf-tab:*' align-descriptions yes
# the text that stands for zsh's "-- " before a description (default: "-- "; '' for none), and its
# style (default: description-style)
zstyle ':fzf-tab:*' description-prefix '· '
zstyle ':fzf-tab:*' description-prefix-style gray
# the prompt (fzf's own symbol and text) in the color of the highlighted row's group
zstyle ':fzf-tab:*' prompt-group-color yes
# the highlighted row's group name before the prompt (`option > `): in the group's color with
# prompt-group-color, else dim. Default: no
zstyle ':fzf-tab:*' prompt-group-label yes
# a command that reads paths, one per line, and prints an icon for each: run once per list over
# the file rows, each icon before its row's name (not part of what the query matches). A line
# ICON<TAB>NAME colors the name too (and a directory's / after it), NAME being the file's name in
# the command's colors
zstyle ':fzf-tab:*' file-icon-command prettypath $'--format=%icon% \t%name%'
```

Rows from another lister (fzx, for one) for groups it knows:

```zsh
# PATTERN COMMAND pairs: a group whose name matches PATTERN shows the rows COMMAND prints. COMMAND is
# shell code, run once per list with $ftb_group set to the group's name, and prints an optional
# <TAB>HEADER line, then one WORD<TAB>DISPLAY line per item. A row whose match inserts WORD shows
# DISPLAY (colors and all, any columns); picking it still inserts its own match. With the group
# alone in the list, the header line shows HEADER (column titles). Rows COMMAND does not name keep
# their text. The preview gets the COMMAND of the row's group as $ftb_row_source.
zstyle ':fzf-tab:*' group-row-source '*process*' 'fzx rows ps:user' '*unit*' 'fzx rows systemd:system'
# the shell waits for COMMAND: one that runs longer than this many seconds (fractions allowed; 0: no
# limit) is killed with every process it started, and its group keeps its own rows. Default: 2
zstyle ':fzf-tab:*' group-row-source-timeout 2
```

Every group name met, for a tool that assigns colors to them (met when the list is built: a Tab
that only inserts an unambiguous prefix builds none):

```zsh
# each new NAME<TAB>COMMAND<TAB>DATE (the group's plain name, the command completed) appended to
# FILE; read once per shell, so a list that opens again costs a lookup
zstyle ':fzf-tab:*' group-log ~/.local/state/fzf-tab/groups.tsv
# a file that gets, once per group and command, the group's rows that have no description:
# GROUP, COMMAND, MISSING/TOTAL, up to 5 of the words, DATE (tab-separated). A row is described
# when it shows more than its word; files and directories are left out. Shows the tools whose
# completions lack their data. Default: none
zstyle ':fzf-tab:*' desc-log ~/.local/state/fzf-tab/descs.tsv
# a function of yours that keeps finished lists, for completions that take long. Default: none
zstyle ':fzf-tab:*' list-cache my-list-cache
# the C module, once built, when it is out of date (see Binary module): auto, ask or no. Set it
# before fzf-tab loads. Default: auto
zstyle ':fzf-tab:' module-rebuild auto
```

`list-cache` runs `FUNCTION get` in the completion's context (`$words`, `$CURRENT`, `$PREFIX`)
before anything completes. When it loads a list with `-ftb-list-load FILE` and returns 0, no
completer runs and the list opens as it was saved; any other status completes as usual, and then
`FUNCTION put` can save the new list with `-ftb-list-save FILE`. Which lines are kept, where, and
for how long is the function's to decide:

```zsh
my-list-cache() {
  [[ "$words" == 'apt show ' ]] || return 1
  case $1 in
    get) -ftb-list-load ~/.cache/apt-show.list ;;
    put) -ftb-list-save ~/.cache/apt-show.list ;;
  esac
}
```

`default` in a style is the default foreground, which inside fzf is fzf's own `fg` color, not
the terminal's: use `white` (or a `#rrggbb`) for the terminal's white.

A preview gets `group-color-map` as `$ftb_color_map`, one `PATTERN<TAB>STYLE` line per pair, and
`description-style` as `$ftb_description_style`, to color its own text to match. `preview-colors`
(ROLE STYLE pairs, roles of the preview's own: `program_name`, `arguments`, ...) comes as
`$ftb_preview_colors`, `ROLE<TAB>STYLE` lines. `$ftb_list_words` names a file of the list's
words, `WORD<TAB>COLOR<TAB>SECOND<TAB>GROUP` lines (escape sequences: the word's group colors;
the group's plain name), for a
preview that colors those words by value (lists of up to 5000 rows). The file is written every
time a list with a preview opens, whether the preview reads it or not.

```zsh
zstyle ':fzf-tab:*' preview-colors program_name 'bold white' quoted_string bright-green
```

Focus reporting:

```zsh
# fzf-tab turns the terminal's focus reporting (\e[?1004h) off while fzf runs, so a tmux pane
# switch puts no \e[I / \e[O (an I or O) in the query or on the command line. With restore, for
# a shell that keeps it on at the prompt (fzf-tab cannot ask the terminal whether it was on), it
# is off from the Tab press, so also while the list is built, and on again when the completion is
# done; set it for ':fzf-tab:*' (for one context only, it is off just while fzf runs). Default:
# off (left off after fzf)
zstyle ':fzf-tab:*' focus-reporting restore
```

Where the preview is: besides upstream's `$word`, `$desc`, `$group`, `$realpath` and `$words`,
fzf-preview gets `$ftb_context`, the completion context the row's match was added in (without
`:completion:`): `complete:-command-:` for the command word, `complete:git:argument-1`,
`complete:git:options`, or what a completion function set (`complete:musicman-view:argument-rest`).
`$ftb_tag` is the zsh tag the match was added under (`commands`, `options`, `values`, `files`, ...: a
subcommand, a switch and a value told apart without reading the group's name). A row with no match
behind it (the header line) leaves both empty. `$ftb_current` is the index in
`$words` of the word being completed (zsh's `CURRENT`), which is not always the last: the cursor
can be in the middle of the line.

```zsh
# subcommands get their help, the command word its man page
zstyle ':fzf-tab:complete:*' fzf-preview \
  '[[ $ftb_context == complete:-command-:* ]] && man $word || print -r -- $desc'
```

Preview of the shell's own definitions:

```zsh
# fzf-preview runs in a zsh of its own, without this shell's aliases, functions or unexported
# parameters. preview-dump writes those it names to fzf-tab's temporary directory when the list
# opens (removed when it closes) and exports their files to the preview: $ftb_dump_aliases,
# $ftb_dump_functions with $ftb_dump_functions_source and $ftb_dump_fpath, $ftb_dump_parameters.
# Each is NUL-separated records: aliases name, kind (alias, global, suffix), value; functions
# name, body; functions_source name, file; parameters name, type, value (cut to 300 characters
# or 100 elements; none for typeset -H). lib/helpers/-ftb-preview-dump has the details. About 60ms with
# 8000 functions and 1700 parameters. Default: none
zstyle ':fzf-tab:complete:-command-:*' preview-dump aliases functions parameters
zstyle ':fzf-tab:complete:-command-:*' fzf-preview \
  'local -a r=("${(@0)"$(<$ftb_dump_functions)"}"); print -r -- ${r[${r[(ie)$word]}+1]}'
```

tmux popup (`fzf-command ftb-tmux-popup`), next to upstream's `popup-pad`, `popup-min-size` and
`popup-smart-tab`:

```zsh
# the popup's border, as tmux display-popup -b and -S take them
zstyle ':fzf-tab:*' popup-border-style rounded      # default rounded
zstyle ':fzf-tab:*' popup-border-color fg=black     # default fg=black
# upper bounds (default: the window's size): the list's rows, to which the popup adds 4 for its
# border and fzf's own lines (max-height 3 gives a popup 7 high), and the popup's width in cells
zstyle ':fzf-tab:*' popup-max-height 20
zstyle ':fzf-tab:*' popup-max-width 100
# cells added to the widest candidate to size the popup (default 5; fzf-tmux-width-factor, its
# old name, still works)
zstyle ':fzf-tab:*' popup-width-pad 25
# the bindings popup-smart-tab adds when the popup opens above the cursor, where the list
# is upside down (default tab:up btab:down)
zstyle ':fzf-tab:*' popup-smart-tab-bindings 'tab:toggle+up' 'btab:toggle+down'
# use-fzf-default-opts (upstream's) also applies to the popup
zstyle ':fzf-tab:*' use-fzf-default-opts yes
```

Where the list opens:

```zsh
# the popup's preview beside the list (horizontal, or right/left) or below it (vertical, or
# down/up); inline fzf keeps fzf-flags' --preview-window (default: fzf's own). A popup above the
# cursor lists bottom-up, its prompt last: there a preview below (down) goes above instead (up),
# and so do the down layouts of keys that change it (change-preview-window, fzf's defaults' too)
zstyle ':fzf-tab:*' popup-layout horizontal
# a key that closes the list and opens it again, with its query, in the other place: the
# popup or fzf in the terminal (this list only: the next completion uses fzf-command)
zstyle ':fzf-tab:*' placement-toggle alt-^
# a key that opens the list again, with its query, in the next of placements (default: inline
# popup): inline, popup, split:DIR[,SIZE] (a tmux pane beside this one: DIR down up right left,
# SIZE as split-window -l, 40% by default) or float[:SPEC] (a floating tmux pane, tmux's
# new-pane: SPEC in fzf's --popup syntax, [center|top|bottom|left|right][,W[%]][,H[%]], by default
# center,80%,70%). Entries that cannot run are skipped: all but inline outside tmux, float
# without new-pane
zstyle ':fzf-tab:*' placement-cycle ctrl-^
zstyle ':fzf-tab:*' placements inline split:down,40% popup float
```

```zsh
# the preview's `<N(...)` alternative in fzf-flags also when the names in the group line would not
# fit on one line beside the preview: here right, or below in a list under 80 columns or with a long
# group line. For a preview sized in percent; fzf reads the rule again on every resize. Default: no
zstyle ':fzf-tab:*' fzf-flags '--preview-window=right,50%,<40(down,30%)'
zstyle ':fzf-tab:*' preview-fit-header yes
# keys that show a page in the preview window, and the row's preview again: the keys in force that are not
# fzf's defaults (a comment above a --bind in fzf's options file describes it), and what the list was made
# from: the row's match, context, groups, the zstyles set for it, fzf's state (and as text, for a bug report:
# the page's last line names the file)
# F1 and F2 are switch-group's default keys: to use them here, give switch-group others
zstyle ':fzf-tab:*' help-key f1
zstyle ':fzf-tab:*' debug-key f2
# no preview when every match has one of these completion tags (patterns; untagged for matches without one). Default: none
zstyle ':fzf-tab:*' preview-disabled-tags options '*-options' untagged
# a function that says which rows have a preview worth showing: it puts their entries of _ftb_compcap in
# reply. On the other rows the preview hides; the next row that has one shows it again, in the layout it
# had, unless you hid it yourself. Needs fzf 0.53
files-only() { reply=("${(@M)_ftb_compcap:#*realdir*}") }
zstyle ':fzf-tab:*' preview-plain files-only
```

A popup or a float keeps its size when the tmux window changes, so while one is open a
`window-resized` hook on the window waits until the size has held for 300 ms, then has fzf (over
`--listen`, with curl) close and leave its query and cursor; the list opens again in the same
place, sized for the window, with both. Inline fzf and splits follow a resize by themselves (from fzf
0.71 the group line too: its names wrap again for the new width, the query, cursor and marked rows kept), and
fzf reads `--preview-window`'s `<N(...)` alternative again each time. This needs fzf 0.66 or later
(`--listen` on a Unix socket; before it a popup just keeps its size), and puts the cursor back once
every row is read from 0.74 (`result-final`; before it on the first result). A list reopened this
way, or by placement-toggle or placement-cycle, never picks its lone match itself (`--select-1`)
and shows every group again. A preview hidden by hand stays
hidden, and one that was shown is shown.

`FZF_TAB_PLACEMENT=popup` or `inline` (or any placements entry) picks the place for one completion over `fzf-command`,
for a widget of its own on another key:

```zsh
fzf-tab-popup() { local FZF_TAB_PLACEMENT=popup; zle fzf-tab-complete }
zle -N fzf-tab-popup && bindkey '^[n' fzf-tab-popup
```

With fzf's key bindings loaded first, Tab was `fzf-completion` when fzf-tab took it over: a word
ending in fzf's trigger (`$FZF_COMPLETION_TRIGGER`, `**` by default) still goes to it and fzf's own
finder; any other word runs the builtin widget fzf would have run (`$fzf_default_completion`),
without `fzf-completion` and the widgets other plugins wrap around it. An empty trigger keeps
every word on `fzf-completion`.

## Binary module

By default, fzf-tab applies the colors of the `list-colors` tag with zsh code, part of it from [zsh-ls-colors](https://github.com/xPMo/zsh-ls-colors).

However, that is slow if you have too many files to colorize.
fzf-tab is shipped with a binary module to speed up this process.
In this fork it sorts the list too: 10,000 rows in about 70 ms, where the zsh code takes over a second.

To build it, you need a C compiler, `make`, `autoconf`, `git`, and a terminal library such as ncurses with its development headers.
(The patches zsh 5.9 needs are in this fork, under `modules/patches`.)

Run `build-fzf-tab-module`, then restart zsh to enable the module automatically.

In this fork, `FZF_TAB_NO_MODULE=1` (set before fzf-tab loads) keeps the built module unloaded, for the pure zsh path; the test runner uses it to run the suite both ways.

Once built, the module keeps itself up to date. When a new shell finds it older than its source (after an
update) or built for another zsh (after an upgrade), that shell starts one build in the background, and
the next shell loads the result. It takes seconds; the first one for a new zsh version downloads and
compiles zsh, which takes minutes. Until then lists work without the module, or with the old one if it
still fits. A build that fails is reported once, with its log (`modules/Src/aloxaf/build.log`), and not
tried again until the source or zsh changes. `zstyle ':fzf-tab:' module-rebuild ask` asks instead, and
`no` leaves the module as it is.

Both ways show a file row the same:

- **Suffix**: with `LIST_TYPES` set, the type's character after the name, as zsh's own list shows
  it (`/` `*` `@` `|` `=` `#` `%`). A plain file gets none.
- **Symlink target**: a symlink is followed by ` -> TARGET`, with or without `list-colors`.
- **Colors**, with `list-colors` set, as zsh's own list takes them:
  - The type's color, then the first name pattern in the list that matches, then `sa` for a name with a
    suffix alias (`alias -s`), then `fi`.
  - A `=PATTERN=COLOR` entry comes before them all. Of several colors (`=(#b)(a)*=31=32`) the first is used, for
    the whole name; an entry whose first is empty, which only colors parts of the name, is left out.
  - Colors for types the list leaves out come from complist's defaults.
  - A symlink's name is in `ln`; a broken one is in `or`, which falls back to `ln`'s color.
  - With `ln=target`, a symlink is colored as its target.
  - The target after the arrow is in the colors of what the link leads to, then its own name.
    A missing target is in `or`.

# Difference from other plugins

fzf-tab doesn't do "complete", it just shows you the results of the default completion system.

So it works EVERYWHERE (variables, function names, directory stack, in-word completion, etc.).
And most of your configuration for default completion system is still valid.

# Compatibility with other plugins

Some plugins may also bind "^I" to their custom widget, like [fzf/shell/completion.zsh](https://github.com/junegunn/fzf/blob/master/shell/completion.zsh) or [ohmyzsh/lib/completion.zsh](https://github.com/ohmyzsh/ohmyzsh/blob/master/lib/completion.zsh#L61-L73).

By default, fzf-tab will call the widget previously bound to "^I" to get the completion list. So there is no problem in most cases, unless fzf-tab is initialized before a plugin which doesn't handle the previous binding properly.

So if you find your fzf-tab doesn't work properly, **please make sure it is the last plugin to bind "^I"** (If you don't know what I mean, just put it to the end of your plugin list).

# Related projects

- https://github.com/lincheney/fzf-tab-completion (fzf tab completion for zsh, bash and GNU readline apps)
