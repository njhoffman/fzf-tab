#include "fzftab.mdh"
#include "fzftab.pro"
#include <stdarg.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>
#include <wchar.h>
#include <wctype.h>

const char* get_color(char* file, const struct stat* sb);
const char* colorize_from_mode(char* file, const struct stat* sb);
const char* colorize_from_name(char* file);
static const char* colorize_from_alias(char* file);
int compile_patterns(char* nam, char** list_colors);
char* ftb_strcat(char* dst, int n, ...);

/* Indixes into the terminal string arrays. */
#define COL_NO 0
#define COL_FI 1
#define COL_DI 2
#define COL_LN 3
#define COL_PI 4
#define COL_SO 5
#define COL_BD 6
#define COL_CD 7
#define COL_OR 8
#define COL_MI 9
#define COL_SU 10
#define COL_SG 11
#define COL_TW 12
#define COL_OW 13
#define COL_ST 14
#define COL_EX 15
#define COL_LC 16
#define COL_RC 17
#define COL_EC 18
#define COL_TC 19
#define COL_SP 20
#define COL_MA 21
#define COL_HI 22
#define COL_DU 23
#define COL_SA 24

#define NUM_COLS 25

/* Names of the terminal strings. */
static char* colnames[] = { "no", "fi", "di", "ln", "pi", "so", "bd", "cd", "or", "mi", "su", "sg",
    "tw", "ow", "st", "ex", "lc", "rc", "ec", "tc", "sp", "ma", "hi", "du", "sa", NULL };

/* Default values. */
static char* defcols[]
    = { "0", "0", "1;31", "1;36", "33", "1;35", "1;33", "1;33", NULL, NULL, "37;41", "30;43",
          "30;42", "34;42", "37;44", "1;32", "\033[", "m", NULL, "0", "0", "7", NULL, NULL, "0" };

static char* fzf_tab_module_version;

struct pattern {
    Patprog pat;
    char* color; /* (fork) as long as it is: two truecolors are 40 characters */
    int path; /* (fork) the pattern has a /: matched against the path */
};

/* The name patterns that are a plain "*.EXT" (fork): looked up by the file's extensions, sorted by
 * EXT, the first in the list kept for each; the other name patterns are tried in list order up to
 * the first extension match. The same pattern wins as when each is tried in turn, without trying
 * hundreds of them against every file (5,000 files, 615 patterns: 680 -> 40 ms). */
struct ext_color {
    char* ext;
    int idx;
};
static struct ext_color* ext_colors = NULL;
static int ext_cnt = 0;
static int* other_idx = NULL;
static int other_cnt = 0;

static int ext_color_cmp(const void* a, const void* b)
{
    const struct ext_color *x = a, *y = b;
    int c = strcmp(x->ext, y->ext);
    return c ? c : x->idx - y->idx;
}

static int ext_name_cmp(const void* a, const void* b)
{
    return strcmp(((const struct ext_color*)a)->ext, ((const struct ext_color*)b)->ext);
}

/* "*.EXT" with EXT of plain ASCII characters, none special in a pattern */
static int is_ext_pattern(const char* pat)
{
    const char* p;
    if (pat[0] != '*' || pat[1] != '.' || pat[2] == '\0')
        return 0;
    for (p = pat + 2; *p; p++) {
        if ((unsigned char)*p < 0x20 || (unsigned char)*p > 0x7e || strchr("*?[]<>()|#~^\\/=", *p))
            return 0;
    }
    return 1;
}

/* (fork) the =PATTERN=COLOR entries, tried before the type colors: indexes into name_color */
static int* first_idx = NULL;
static int first_cnt = 0;

/* The end of the pattern in "PATTERN=COLOR[=COLOR...]": the first = outside ( ), as zsh's own list reads it */
static char* pattern_end(char* s)
{
    int nesting = 0;
    for (; *s && (nesting || *s != '='); s++) {
        if (*s == '\\' && s[1])
            s++;
        else if (*s == '(')
            nesting++;
        else if (*s == ')')
            nesting--;
    }
    return *s ? s : NULL;
}

static int opt_list_type = OPT_INVALID;
static int pat_cnt = 0;
static struct pattern* name_color = NULL;
static char* mode_color[NUM_COLS]; /* (fork) allocated, as pattern.color */

static void set_color(char** dst, const char* color)
{
    char* dup = ztrdup(color);
    zsfree(*dst);
    *dst = dup;
}

// TODO: use ZLS_COLORS ?
int compile_patterns(char* nam, char** list_colors)
{
    int i, j;
    // clean the extension index (fork)
    for (i = 0; i < ext_cnt; i++) {
        zsfree(ext_colors[i].ext);
    }
    free(ext_colors);
    free(other_idx);
    free(first_idx);
    ext_colors = NULL;
    other_idx = first_idx = NULL;
    ext_cnt = other_cnt = first_cnt = 0;
    // clean old name_color and set pat_cnt = 0
    if (pat_cnt != 0) {
        while (pat_cnt--) {
            // (fork) the first one too, and the colors
            if (name_color[pat_cnt].pat) {
                freepatprog(name_color[pat_cnt].pat);
            }
            zsfree(name_color[pat_cnt].color);
        }
        pat_cnt = 0;
        free(name_color);
        name_color = NULL;
    }
    // initialize mode_color with default value
    for (i = 0; i < NUM_COLS; i++) {
        if (defcols[i]) {
            set_color(&mode_color[i], defcols[i]);
        } else {
            // (fork) no default: nothing from an earlier list-colors
            set_color(&mode_color[i], "");
        }
    }
    // empty array, just return
    if (list_colors == NULL) {
        return 0;
    }

    // how many pattens?
    while (list_colors[pat_cnt] != NULL) {
        pat_cnt++;
    }
    name_color = zshcalloc(pat_cnt * sizeof(struct pattern));
    ext_colors = zshcalloc((pat_cnt + 1) * sizeof(struct ext_color));
    other_idx = zshcalloc((pat_cnt + 1) * sizeof(int));
    first_idx = zshcalloc((pat_cnt + 1) * sizeof(int));

    for (i = 0; i < pat_cnt; i++) {
        // (fork) =PATTERN=COLOR[=COLOR...]: the first color is the whole name's, the others are for the pattern's
        // ( ) parts and not used; one with an empty first color is left out
        if (list_colors[i][0] == '=') {
            char* pat = ztrdup(list_colors[i] + 1);
            char* color = pattern_end(pat);
            if (color) {
                *color++ = '\0';
                color[strcspn(color, "=")] = '\0';
                if (*color) {
                    char* dup = ztrdup(color);
                    tokenize(pat);
                    remnulargs(pat);
                    if ((name_color[i].pat = patcompile(pat, PAT_ZDUP, NULL))) {
                        name_color[i].color = dup;
                        first_idx[first_cnt++] = i;
                    } else {
                        zsfree(dup);
                    }
                }
            }
            // (its length changed: not zsfree, which some builds give a size)
            free(pat);
            continue;
        }
        char* pat = ztrdup(list_colors[i]);
        char* color = strrchr(pat, '=');
        if (color == NULL) {
            zsfree(pat);
            continue;
        }
        *color = '\0';
        // (fork) dircolors' "*~" and "*#", backup files: the characters, as zsh's own list takes them
        bool literal = pat[0] == '*' && pat[1] && strchr("#~", color[-1]) && !strpbrk(pat + 1, "*?[]<>()|^\\/");
        tokenize(pat);
        if (literal) {
            for (char* s = pat; *s; s++) {
                *s = *s == Pound ? '#' : *s == Tilde ? '~' : *s;
            }
        }
        remnulargs(pat);

        // mode=color
        bool skip = false;
        for (j = 0; j < NUM_COLS; j++) {
            // (fork) the whole name: node_modules*=31 is no "no", dist=33 no "di"
            if (strpfx(colnames[j], list_colors[i]) && list_colors[i][2] == '=') {
                set_color(&mode_color[j], color + 1);
                name_color[i].pat = NULL;
                skip = true;
            }
        }
        if (skip) {
            zsfree(pat);
            continue;
        }

        // name=color
        if ((name_color[i].pat = patcompile(pat, PAT_ZDUP, NULL))) {
            name_color[i].color = ztrdup(color + 1);
            // the extension index (fork): the pattern as written, before its '='
            char* raw = ztrdup(list_colors[i]);
            *strrchr(raw, '=') = '\0';
            if (is_ext_pattern(raw)) {
                ext_colors[ext_cnt].ext = ztrdup(raw + 2);
                ext_colors[ext_cnt++].idx = i;
            } else {
                name_color[i].path = strchr(raw, '/') != NULL;
                other_idx[other_cnt++] = i;
            }
            zsfree(raw);
        }

        free(pat);
    }
    // sorted by extension, the first in the list kept for each
    if (ext_cnt > 1) {
        qsort(ext_colors, ext_cnt, sizeof(struct ext_color), ext_color_cmp);
        for (i = 1, j = 0; i < ext_cnt; i++) {
            if (strcmp(ext_colors[i].ext, ext_colors[j].ext) == 0) {
                zsfree(ext_colors[i].ext);
            } else {
                ext_colors[++j] = ext_colors[i];
            }
        }
        ext_cnt = j + 1;
    }
    // a broken symlink with no or: ln's color, as zsh's own list (complist) (fork)
    if (mode_color[COL_OR][0] == '\0') {
        set_color(&mode_color[COL_OR],
            strcmp(mode_color[COL_LN], "target") == 0 ? defcols[COL_LN] : mode_color[COL_LN]);
    }
    return 0;
}

static char get_suffix(char* file, const struct stat* sb)
{
    struct stat sb2;
    mode_t filemode = sb->st_mode;

    if (S_ISLNK(filemode))
        if (strcmp(mode_color[COL_LN], "target") == 0) {
            if (stat(file, &sb2) == -1) {
                return '@';
            }
            return get_suffix(file, &sb2);
        } else {
            return '@';
        }
    else {
        // a plain file: no suffix (zsh's own list shows a space, to line its columns up) (fork)
        char c = file_type(filemode);
        return c == ' ' ? '\0' : c;
    }
}

const char* get_color(char* file, const struct stat* sb)
{
    // no list-colors, return NULL
    if (pat_cnt == 0) {
        return NULL;
    }
    const char* ret;
    if ((ret = colorize_from_mode(file, sb)) || (ret = colorize_from_name(file))
        || (ret = colorize_from_alias(file))) {
        return ret;
    }
    return mode_color[COL_FI];
}

// (fork) FILE's name, metafied, as patterns and the suffix alias table take it (FILE is not)
static char* meta_name(char* file)
{
    char* name = strrchr(file, '/');
    return metafy(name && name[1] ? name + 1 : file, -1, META_HEAPDUP);
}

// (fork) the color of the first =PATTERN=COLOR entry that matches the name
static const char* colorize_first(char* file)
{
    if (!first_cnt) {
        return NULL;
    }
    char* name = meta_name(file);
    for (int i = 0; i < first_cnt; i++) {
        if (pattry(name_color[first_idx[i]].pat, name)) {
            return name_color[first_idx[i]].color;
        }
    }
    return NULL;
}

// (fork) sa, for a name with a suffix alias: after the name patterns, as in zsh's own list
static const char* colorize_from_alias(char* file)
{
    if (!sufaliastab->ct) {
        return NULL;
    }
    char* name = meta_name(file);
    char* dot = strrchr(name, '.');
    return dot && dot > name && dot[1] && sufaliastab->getnode(sufaliastab, dot + 1) ? mode_color[COL_SA] : NULL;
}

const char* colorize_from_name(char* file)
{
    int i, best = pat_cnt;
    if (!name_color) {
        return NULL;
    }
    // the first "*.EXT" in the list matching one of the name's extensions (fork)
    if (ext_cnt) {
        const char* base = strrchr(file, '/');
        const char* p;
        for (p = strchr(base ? base : file, '.'); p; p = strchr(p + 1, '.')) {
            struct ext_color key = { (char*)p + 1, 0 };
            struct ext_color* hit
                = bsearch(&key, ext_colors, ext_cnt, sizeof(struct ext_color), ext_name_cmp);
            if (hit && hit->idx < best) {
                best = hit->idx;
            }
        }
    }
    // the other patterns, in list order, before it: against the name, as zsh's own list has it,
    // one with a / against the path
    // (metafied: a byte 0x83, as in the UTF-8 of some letters, is the escape of zsh's own strings)
    char* path = other_cnt ? metafy(file, -1, META_HEAPDUP) : NULL;
    char* name = other_cnt ? meta_name(file) : NULL;
    for (i = 0; i < other_cnt && other_idx[i] < best; i++) {
        if (pattry(name_color[other_idx[i]].pat, name_color[other_idx[i]].path ? path : name)) {
            best = other_idx[i];
            break;
        }
    }
    return best < pat_cnt ? name_color[best].color : NULL;
}

const char* colorize_from_mode(char* file, const struct stat* sb)
{
    struct stat sb2;

    switch (sb->st_mode & S_IFMT) {
    case S_IFDIR: // (fork) by its permissions, as zsh's own list
        if (sb->st_mode & S_IWOTH) {
            return mode_color[(sb->st_mode & S_ISVTX) ? COL_TW : COL_OW];
        }
        return mode_color[(sb->st_mode & S_ISVTX) ? COL_ST : COL_DI];
    case S_IFLNK: {
        if (strcmp(mode_color[COL_LN], "target") == 0) {
            if (stat(file, &sb2) == -1) {
                return mode_color[COL_OR];
            }
            return get_color(file, &sb2);
        } else {
          // a broken link: or, as zsh's own list (fork)
          if (stat(file, &sb2) == -1) {
              return mode_color[COL_OR];
          }
          return mode_color[COL_LN];
        }
    }
    case S_IFIFO:
        return mode_color[COL_PI];
    case S_IFSOCK:
        return mode_color[COL_SO];
    case S_IFBLK:
        return mode_color[COL_BD];
    case S_IFCHR:
        return mode_color[COL_CD];
    default:
        break;
    }

    if (sb->st_mode & S_ISUID) {
        return mode_color[COL_SU];
    } else if (sb->st_mode & S_ISGID) {
        return mode_color[COL_SG];
    } else if (sb->st_mode & (S_IXUSR | S_IXGRP | S_IXOTH)) { // (fork) any of them
        return mode_color[COL_EX];
    }

    return NULL;
}

struct {
    char** array;
    size_t len;
    size_t size;
} ftb_compcap;

// Usage:
// initialize               fzf-tab-generate-compcap -i
// output to _ftb_compcap   fzf-tab-generate-compcap -o
// add a entry              fzf-tab-generate-compcap word desc opts
static int bin_fzf_tab_compcap_generate(char* nam, char** args, Options ops, UNUSED(int func))
{
    int i;

    if (OPT_ISSET(ops, 'o')) {
        // write final result to _ftb_compcap
        setaparam("_ftb_compcap", ftb_compcap.array);
        ftb_compcap.array = NULL;
        return 0;
    } else if (OPT_ISSET(ops, 'i')) {
        // init
        if (ftb_compcap.array)
            freearray(ftb_compcap.array);
        ftb_compcap.array = zshcalloc(1024 * sizeof(char*));
        ftb_compcap.len = 0, ftb_compcap.size = 1024;
        return 0;
    }
    if (ftb_compcap.array == NULL) {
        zwarnnam(nam, "please initialize it first");
        return 1;
    }

    // get paramaters
    char **words = getaparam(args[0]), **dscrs = getaparam(args[1]), *opts = getsparam(args[2]);
    if (!words || !dscrs || !opts) {
        zwarnnam(nam, "wrong argument");
        return 1;
    }

    char *bs = metafy("\2", 1, META_DUP), *nul = metafy("\0word\0", 6, META_DUP);
    size_t dscrs_cnt = arrlen(dscrs);

    for (i = 0; words[i]; i++) {
        // TODO: replace '\n'
        char* dscr = i < dscrs_cnt ? dscrs[i] : words[i];
        char *buffer = ftb_strcat(NULL, 5, dscr, bs, opts, nul, words[i]);
        ftb_compcap.array[ftb_compcap.len++] = buffer;

        if (ftb_compcap.len == ftb_compcap.size) {
            ftb_compcap.array
                = zrealloc(ftb_compcap.array, (1024 + ftb_compcap.size) * sizeof(char*));
            ftb_compcap.size += 1024;
            memset(ftb_compcap.array + ftb_compcap.size - 1024, 0, 1024 * sizeof(char*));
        }
    }

    zsfree(bs);
    zsfree(nul);

    return 0;
}

// cat n string, return the pointer to the new string
// dst will be reallocated if is not big enough
// if dst is NULL, it will be allocated
char* ftb_strcat(char* dst, int n, ...)
{
    int i, idx;

    va_list valist;
    va_start(valist, n);

    char* final = dst ? zrealloc(dst, 128) : zalloc(128);
    size_t size = 128, max_len = 128 - 1;
    dst = final;

    for (i = 0, idx = 0; i < n; i++) {
        char* src = va_arg(valist, char*);
        if (src == NULL)
            continue;
        for (; *src != '\0'; dst++, src++, idx++) {
            if (idx == max_len) {
                size += size / 2;
                final = zrealloc(final, size);
                max_len = size - 1;
                dst = &final[idx];
            }
            *dst = *src;
        }
    }
    *dst = '\0';
    va_end(valist);

    return final;
}

struct file_color {
    char *fc_begin;
    char *fc_end;
    char *sc;
    char *suffix;
};

// accept an
static struct file_color* fzf_tab_colorize(char* file)
{
    file = unmeta(file);

    struct stat sb;
    if (lstat(file, &sb) == -1) {
        return NULL;
    }
    struct file_color *fc = zalloc(sizeof(struct file_color));

    char suffix[2] = {0};
    if (isset(opt_list_type)) {
        suffix[0] = get_suffix(file, &sb);
    }
    const char* color = colorize_first(file);
    if (!color) {
        color = get_color(file, &sb);
    }

    char* symlink = NULL;
    const char* symcolor = "";
    if ((sb.st_mode & S_IFMT) == S_IFLNK) {
        symlink = zshcalloc(PATH_MAX);
        // (fork) -1 when the link went away since the lstat: an empty target
        ssize_t end = readlink(file, symlink, PATH_MAX - 1);
        symlink[end < 0 ? 0 : end] = '\0';
        // (fork) no list-colors: no color; a missing target in or; else the colors of what the link
        // leads to, then the target's own name (not the link's)
        if (pat_cnt == 0) {
            symcolor = NULL;
        } else if (stat(file, &sb) == -1) {
            symcolor = mode_color[COL_OR];
        } else {
            symcolor = get_color(symlink, &sb);
        }
        // (fork) a control character in the target as ^X: a newline would end the row
        for (char* s = symlink; *s; s++) {
            if ((unsigned char)*s < 32 || *s == 127) {
                char* meta = metafy(symlink, -1, META_DUP);
                char* nice = ztrdup(nicedupstring(meta));
                zsfree(meta);
                free(symlink);
                symlink = unmetafy(nice, NULL);
                break;
            }
        }
    }

    if (color != NULL) {
        fc->fc_begin = ftb_strcat(NULL, 3, mode_color[COL_LC], color, mode_color[COL_RC]);
        fc->fc_end = ftb_strcat(NULL, 3, mode_color[COL_LC], "0", mode_color[COL_RC]);
    } else {
        fc->fc_begin = ztrdup("");
        fc->fc_end = ztrdup("");
    }

    fc->suffix = ztrdup(suffix);

    if (symlink != NULL && symcolor == NULL) {
        fc->sc = ztrdup(symlink);
        free(symlink);
    } else if (symlink != NULL) {
        fc->sc = ftb_strcat(NULL, 7, mode_color[COL_LC], symcolor, mode_color[COL_RC],
                              symlink, mode_color[COL_LC], "0", mode_color[COL_RC]);
        free(symlink);
    } else {
        fc->sc = ztrdup("");
    }

    fc->fc_begin = metafy(fc->fc_begin, -1, META_REALLOC);
    fc->fc_end = metafy(fc->fc_end, -1, META_REALLOC);
    fc->sc = metafy(fc->sc, -1, META_REALLOC);
    fc->suffix = metafy(fc->suffix, -1, META_REALLOC);

    return fc;
}

static int bin_fzf_tab_candidates_generate(char* nam, char** args, Options ops, UNUSED(int func))
{
    int i, j;

    if (OPT_ISSET(ops, 'i')) {
        // compile list_colors pattern
        if (*args == NULL) {
            zwarnnam(nam, "please specify an array");
            return 1;
        } else {
            char** array = getaparam(*args);
            return compile_patterns(nam, array);
        }
    }

    char **ftb_compcap = getaparam("_ftb_compcap"), **group_colors = getaparam("group_colors"),
         *default_color = getsparam("default_color"), *prefix = getsparam("prefix");

    size_t group_colors_len = arrlen(group_colors);
    size_t ftb_compcap_len = arrlen(ftb_compcap);

    char *bs = metafy("\b", 1, META_DUP), *nul = metafy("\0", 1, META_DUP),
         *soh = metafy("\2", 1, META_DUP);

    char **candidates = zshcalloc(sizeof(char*) * (ftb_compcap_len + 1)),
         *filepath = zshcalloc(PATH_MAX * sizeof(char)), *dpre = zshcalloc(128),
         *dsuf = zshcalloc(128);

    char* first_word = NULL;
    int same_word = 1;

    for (i = 0; i < ftb_compcap_len; i++) {
        char *word = "", *group = NULL, *realdir = NULL;
        strcpy(dpre, "");
        strcpy(dsuf, "");

        // extract all the variables what we need
        char** compcap = sepsplit(ftb_compcap[i], soh, 1, 0);
        char* desc = compcap[0];
        // (fork) an entry cut short by a \2 in its text: no fields, or half of a pair at the end
        char** info = sepsplit(compcap[0] && compcap[1] ? compcap[1] : "", nul, 1, 0);
        if (!desc)
            desc = "";

        for (j = 0; info[j] && info[j + 1]; j += 2) {
            if (!strcmp(info[j], "word")) {
                word = info[j + 1];
                // unquote word
                // (fork) as zsh's (Q) flag: a lone quote is no error
                int old_errflag = errflag, old_noerrs = noerrs, old_noaliases = noaliases;
                noerrs = 1;
                // (fork) zsh reads a $(...) in it as code and would expand an alias there: the text then
                // outgrows its memory, which zsh can only enlarge when it is on its heap (a crash)
                noaliases = 1;
                word = dupstring(word);
                parse_subst_string(word);
                noaliases = old_noaliases;
                noerrs = old_noerrs;
                errflag = old_errflag | (errflag & ERRFLAG_INT);
                remnulargs(word);
                untokenize(word);
            } else if (!strcmp(info[j], "group")) {
                group = info[j + 1];
            } else if (!strcmp(info[j], "realdir")) {
                realdir = info[j + 1];
            }
        }

        // check if all the words are the same
        if (first_word == NULL) {
            first_word = ztrdup(word);
        } else if (same_word && strcmp(word, first_word) != 0) {
            same_word = 0;
        }

        // add character and color to describe the type of the files
        if (realdir) {
            filepath = ftb_strcat(filepath, 2, realdir, word);
            struct file_color *fc = fzf_tab_colorize(filepath);
            if (fc != NULL) {
                dpre = ftb_strcat(dpre, 2, fc->fc_end, fc->fc_begin);
                if (fc->sc[0] != '\0') {
                    dsuf = ftb_strcat(dsuf, 4, fc->fc_end, fc->suffix, " -> ", fc->sc);
                } else {
                    dsuf = ftb_strcat(dsuf, 2, fc->fc_end, fc->suffix);
                }
                if (dpre[0] != '\0') {
                    setiparam("colorful", 1);
                }
                zsfree(fc->fc_begin);
                zsfree(fc->fc_end);
                zsfree(fc->sc);
                zsfree(fc->suffix);
                free(fc);
            }
        }

        char* result = zshcalloc(256 * sizeof(char));

        // add color to description if they have group index
        if (group) {
            // use strtol ?
            int group_index = atoi(group);
            char* color = group_index > group_colors_len ? "" : group_colors[group_index - 1];
            // add prefix
            result = ftb_strcat(
                result, 11, group, bs, color, prefix, dpre, nul, group, bs, desc, nul, dsuf);
        } else {
            result = ftb_strcat(result, 6, default_color, dpre, nul, desc, nul, dsuf);
        }
        // quotedzputs(result, stdout);
        // putchar('\n');
        candidates[i] = result;

        freearray(info);
        freearray(compcap);
    }

    setaparam("tcandidates", candidates);
    setiparam("same_word", same_word);
    zsfree(dpre);
    zsfree(dsuf);
    zsfree(filepath);
    zsfree(first_word);

    return 0;
}

/* (fork) A row for fzf-tab-sort-rows: what it is compared by, in this order. */
struct sort_row {
    long group;
    char* name; /* strxfrm's key of the name, its symbols as digits */
    char* text; /* and of the whole text without -ftb-mark-same's marks */
    unsigned long mark; /* their number */
    int idx; /* its place in the list */
    char* row;
};
static int sort_rows_dir = 1;

static int sort_row_cmp(const void* a, const void* b)
{
    const struct sort_row *x = a, *y = b;
    int cmp = (x->group > y->group) - (x->group < y->group);
    if (!cmp)
        cmp = strcmp(x->name, y->name);
    if (!cmp)
        cmp = strcmp(x->text, y->text);
    if (!cmp)
        cmp = (x->mark > y->mark) - (x->mark < y->mark);
    return cmp ? cmp * sort_rows_dir : x->idx - y->idx;
}

static char* collation_key(const char* s)
{
    size_t size = strlen(s) * 4 + 32, len;
    char* key = zalloc(size);
    while ((len = strxfrm(key, s, size)) >= size) {
        size = len + 1;
        key = zrealloc(key, size);
    }
    return key;
}

/* (fork) fzf-tab-sort-rows [-r] [-s] ARRAY: what -ftb-sort-rows does (see there), with one key a row where zsh
 * asks the locale at every comparison. A row's text is its first field, with -s its second (NUL parts them) */
static int bin_fzf_tab_sort_rows(char* nam, char** args, Options ops, UNUSED(int func))
{
    char** array = getaparam(args[0]);
    if (!array) {
        zwarnnam(nam, "please specify an array");
        return 1;
    }
    int i, n = arrlen(array);
    struct sort_row* rows = zshcalloc((n + 1) * sizeof(struct sort_row));

    for (i = 0; i < n; i++) {
        int len;
        char *copy = ztrdup(array[i]), *s = unmetafy(copy, &len);
        size_t alloc = strlen(array[i]) + 1;
        rows[i].idx = i;
        rows[i].row = ztrdup(array[i]);
        if (OPT_ISSET(ops, 's') && (int)strlen(s) < len) {
            s += strlen(s) + 1;
        }
        char* end = s + strspn(s, "0123456789");
        if (end > s && *end == '\b') {
            rows[i].group = strtol(s, NULL, 10);
            s = end + 1;
        }

        // the text without the marks: U+200C is 0, U+2060 is 1
        char *text = ztrdup(s), *to = text, *from;
        for (from = s; *from;) {
            int bit = !strncmp(from, "\xe2\x80\x8c", 3) ? 0 : !strncmp(from, "\xe2\x81\xa0", 3) ? 1 : -1;
            if (bit < 0) {
                *to++ = *from++;
            } else {
                rows[i].mark = rows[i].mark * 2 + bit;
                from += 3;
            }
        }
        *to = '\0';
        rows[i].text = collation_key(text);

        // the name: from its first letter or digit to the first space, 0 and a number of three digits or more for a
        // symbol, 00 at its end
        size_t size = strlen(text) * 12 + 3, left = strlen(text);
        char *name = zalloc(size), *out = name;
        int started = 0;
        mbstate_t mbs;
        memset(&mbs, 0, sizeof(mbs));
        for (from = text; left;) {
            wchar_t wc;
            size_t w = mbrtowc(&wc, from, left, &mbs);
            if (w == (size_t)-1 || w == (size_t)-2 || w == 0) {
                memset(&mbs, 0, sizeof(mbs));
                w = 1, wc = 0;
            }
            if (wc && iswspace(wc))
                break;
            if (wc && iswalnum(wc))
                started = 1;
            if (started) {
                if (wc && iswpunct(wc)) {
                    out += sprintf(out, "0%ld", (long)wc + 100);
                } else {
                    memcpy(out, from, w);
                    out += w;
                }
            }
            from += w, left -= w;
        }
        strcpy(out, "00");
        rows[i].name = collation_key(name);
        zfree(name, size);
        zsfree(text);
        zfree(copy, alloc);
    }

    sort_rows_dir = OPT_ISSET(ops, 'r') ? -1 : 1;
    qsort(rows, n, sizeof(struct sort_row), sort_row_cmp);

    char** sorted = zshcalloc((n + 1) * sizeof(char*));
    for (i = 0; i < n; i++) {
        sorted[i] = rows[i].row;
        free(rows[i].name);
        free(rows[i].text);
    }
    free(rows);
    setaparam(args[0], sorted);
    return 0;
}

static struct builtin bintab[] = {
    BUILTIN("fzf-tab-sort-rows", 0, bin_fzf_tab_sort_rows, 1, 1, 0, "rs", NULL),
    BUILTIN("fzf-tab-compcap-generate", 0, bin_fzf_tab_compcap_generate, 0, -1, 0, "io", NULL),
    BUILTIN("fzf-tab-candidates-generate", 0, bin_fzf_tab_candidates_generate, 0, -1, 0, "i", NULL),
};

static struct paramdef patab[] = {
    STRPARAMDEF("FZF_TAB_MODULE_VERSION", &fzf_tab_module_version),
};

// clang-format off
static struct features module_features = {
    bintab, sizeof(bintab) / sizeof(*bintab),
    NULL, 0,
    NULL, 0,
    patab, sizeof(patab) / sizeof(*patab),
    0,
};
// clang-format on

int setup_(UNUSED(Module m)) { return 0; }

int features_(Module m, char*** features)
{
    *features = featuresarray(m, &module_features);
    return 0;
}

int enables_(Module m, int** enables) { return handlefeatures(m, &module_features, enables); }

int boot_(UNUSED(Module m))
{
    fzf_tab_module_version = ztrdup("0.2.4");
    // different zsh version may have different value of list_type's index
    // so query it dynamically
    opt_list_type = optlookup("list_types");
    return 0;
}

int cleanup_(UNUSED(Module m)) { return setfeatureenables(m, &module_features, NULL); }

int finish_(UNUSED(Module m))
{
    printf("fzf-tab module unloaded.\n");
    fflush(stdout);
    return 0;
}
