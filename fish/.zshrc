# ~/.config/.cfg/fish/.zshrc
#
# zsh port of the fish config in this directory (minimal / high-traffic stuff only).
# Layout: instant-prompt + framework -> env/path -> options -> aliases -> tool init
#         -> keybinds -> FUNCTIONS (bottom).  Keybind widgets are registered up top
#         but their bodies live at the bottom (zle resolves them lazily).
#
# Lines marked [existing] come from the previous ~/.zshrc; [fish] are ported from fish.

# ------------------------------------------------------------------------------
# Instant prompt + framework [existing]
# ------------------------------------------------------------------------------

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

source /usr/share/cachyos-zsh-config/cachyos-config.zsh

# defines `hp` (bhop wrapper)
. "/home/shane/.config/bhop/scripts/runner.zsh"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ------------------------------------------------------------------------------
# Env + PATH
# ------------------------------------------------------------------------------

typeset -U path PATH   # [fish] keep PATH free of duplicates (fish_add_path does this)

export PATH="/usr/local/sbin:$PATH:$HOME/.cargo/bin:$HOME/.fzf/bin:$HOME/.local/bin"   # [existing]

# [fish] dir layout vars (fish: _source_once)
export CONFIG_DIRECTORY="$HOME/.config"
export CFG_DIRECTORY="$CONFIG_DIRECTORY/.cfg"
export SCRIPTS_DIRECTORY="$CONFIG_DIRECTORY/scripts"
export NVIM_DIRECTORY="$CONFIG_DIRECTORY/nvim"
export PYTHON_VENV_DIR="$HOME/.local/venvs"
export CLI_NOTES="$CONFIG_DIRECTORY/notes/cmd_examples.txt"
export BAT_THEME=gruvbox-light

# [fish] first available editor (replaces the old, non-functional `alias EDITOR='nvim'`)
for _e in nvim vim vi; do
    command -v $_e >/dev/null 2>&1 && { export EDITOR=$_e; break; }
done
unset _e
command -v zen-browser >/dev/null 2>&1 && export BROWSER=zen-browser

# [fish] extra PATH dirs (only added if they exist; prepended like fish_add_path)
for _d in "$CFG_DIRECTORY/bin" "$HOME/.modular/bin" "$HOME/.config/scripts" "$HOME/.go/bin" "$HOME/go/bin" "$HOME/.opencode/bin" /opt/homebrew/bin; do
    [[ -d $_d ]] && path=($_d $path)
done
unset _d
[[ -x /home/linuxbrew/.linuxbrew/bin/brew ]] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
[[ -f $HOME/.elan/env ]] && source "$HOME/.elan/env"

# ------------------------------------------------------------------------------
# Options [existing + fish]
# ------------------------------------------------------------------------------

export KEYTIMEOUT=1      # [existing]
bindkey -v               # [existing] vi mode (fish_vi_key_bindings)
stty -ixon 2>/dev/null   # [fish] free up ctrl-s (it is bound below) from terminal flow control

# ------------------------------------------------------------------------------
# Aliases
# ------------------------------------------------------------------------------

alias ls='ls --color=auto'      # [existing]
alias grep='grep --color=auto'  # [existing]

# --- git [existing] (fish uses abbrs; zsh has no abbrs so these are aliases)
alias git='git --no-pager'
alias gap='git add -p'
alias gau='git add -u'
alias gaa='git add .'
alias ga='git add'
alias gcm='git commit -m'
alias gb='git branch --show-current'   # NOTE: fish's `gb` is plain `git branch` (see `gbl*` below + summary)
alias gm='git merge'
alias gpo='git push origin'
alias gpu='git pull origin'
alias gco='git checkout'
alias gs='git status'
alias gcb='git checkout -b'
alias gwt='git worktree'
alias gd='git diff'
# gpob / gpub are now functions (bottom): the old aliases used fish `(...)` substitution syntax

# --- git [fish]
alias gsp='git status --porcelain .'
alias gl='git log'
alias gbc='git branch --show-current'
alias gbll='git branch -l'
alias gbl='git branch -a'
alias gwtl='git worktree list'
alias gwta='git worktree add'
alias gwtr='git worktree remove'
if command -v nvim >/dev/null 2>&1; then
    alias merge='git mergetool --tool=nvimdiff2' gmt='git mergetool --tool=nvimdiff2'
elif command -v vim >/dev/null 2>&1; then
    alias merge='git mergetool --tool=vimdiff2' gmt='git mergetool --tool=vimdiff2'
else
    alias merge='git mergetool' gmt='git mergetool'
fi
# also functions (bottom): gpob gpub gdob gwtrm gdf gcp worktree

# --- misc [fish]
case "$(uname)" in
    Linux)  alias limited='systemd-run --user --scope --quiet -p CPUQuota=200% -p MemoryHigh=2G -p MemoryMax=4G' ;;
    Darwin) alias limited='taskpolicy -b' ;;
esac
command -v rust-parallel >/dev/null 2>&1 && alias rp=rust-parallel
command -v fselect       >/dev/null 2>&1 && alias fs=fselect
command -v coreutils     >/dev/null 2>&1 && alias cu=coreutils
command -v vex           >/dev/null 2>&1 && alias vx='vex -t solarized-light'

# --- databricks [fish] (trimmed: only the commonly useful subcommands; guarded)
if command -v databricks >/dev/null 2>&1; then
    source <(databricks completion zsh 2>/dev/null) 2>/dev/null
    alias dx='databricks' dxapi='databricks api' dxa='databricks account' dxauth='databricks auth'
    alias dxapp='databricks apps' dxb='databricks bundle' dxc='databricks clusters' dxj='databricks jobs'
    alias dxfs='databricks fs' dxw='databricks workspace' dxs='databricks sync' dxcats='databricks catalogs'
    alias dxsc='databricks schemas' dxtbl='databricks tables' dxv='databricks volumes' dxwh='databricks warehouses'
    alias dxperms='databricks permissions' dxsp='databricks service-principals' dxg='databricks groups' dxu='databricks users'
    alias dxp="databricks auth profiles | grep -E '(YES|Valid)'"
    # `dp` / `dxps` (profile pickers) are functions at the bottom
fi

# ------------------------------------------------------------------------------
# Tool init
# ------------------------------------------------------------------------------

# [existing] fzf shell integration (ctrl-r / ctrl-t / alt-c)
if command -v fzf 2>&1 >/dev/null; then
    eval "$(fzf --zsh)"
fi
# [existing, fixed] was `alias fzf=fzf --bind ...` (unquoted => broken, and used skim-only `toggle+out` syntax).
# Defined after the init above so it can't affect fzf's own integration.
alias fzf='fzf --bind ctrl-l:toggle-out,ctrl-h:toggle-in,ctrl-space:toggle'

# ------------------------------------------------------------------------------
# Keybinds / widgets
# ------------------------------------------------------------------------------

# [existing] cursor shape per vi mode
zle -N zle-keymap-select

# [existing] vi yank/put go through the system clipboard
zle -N vi-yank-clip
bindkey -M vicmd 'y' vi-yank-clip
zle -N vi-put-clip
bindkey -M vicmd 'p' vi-put-clip

autoload -Uz bracketed-paste-magic     # [existing]
zle -N bracketed-paste bracketed-paste-magic

# [fish] insert-mode binds (same keys as fish's _custom_keybinds)
zle -N _w_expand_dots;   bindkey -M viins '.'  _w_expand_dots   # ... -> ../..
zle -N _w_yazi;          bindkey -M viins '^Y' _w_yazi          # yazi, cd on exit
zle -N _w_fuzzy_grep;    bindkey -M viins '^S' _w_fuzzy_grep    # live ripgrep -> open in $EDITOR
zle -N _w_history_clip;  bindkey -M viins '^H' _w_history_clip  # pick a history entry -> clipboard
zle -N _w_hp_fuzzy;      bindkey -M viins '^G' _w_hp_fuzzy      # fuzzy bhop shortcuts -> cd
zle -N _w_fg;            bindkey -M viins '^B' _w_fg            # resume most recent job
zle -N _w_fg_select;     bindkey -M viins '^J' _w_fg_select     # pick a job to resume
bindkey -M viins '^L' forward-word                              # also accepts autosuggestion word-by-word
if [[ -n $WEZTERM_PANE ]] && command -v wezterm >/dev/null 2>&1; then
    zle -N _w_wez_workspace; bindkey -M viins '^W' _w_wez_workspace   # bhop shortcut -> cd + rename wezterm workspace
fi

# ------------------------------------------------------------------------------
# Hooks
# ------------------------------------------------------------------------------

# [fish] auto-activate a venv found one level down (fish overrides `cd`; a chpwd hook also covers hp / yazi / widgets)
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _activate_local_venv

# ==============================================================================
# FUNCTIONS
# ==============================================================================

# names below that clash with oh-my-zsh / cachyos aliases (l, gcp, ...) must be unaliased first
for _n in l y gcp gdf open clip copy cap py pyv worktree sx sfx rgf gpob gpub gdob gwtrm fz dp dxps; do
    unalias $_n 2>/dev/null
done
unset _n

# --- clipboard -----------------------------------------------------------------

# [existing] copy (newlines stripped) from args-as-files or stdin
function __clip() {
    local input

    if [ "$#" -gt 0 ]; then
        input="$(cat "$@")"
    else
        input="$(cat)"
    fi

    input="$(printf "%s" "$input" | tr -d '\n')"

    case "$(uname)" in
        Linux)
            if command -v wl-copy >/dev/null 2>&1; then
                printf "%s" "$input" | wl-copy
            elif command -v xclip >/dev/null 2>&1; then
                printf "%s" "$input" | xclip -selection clipboard
            elif command -v xsel >/dev/null 2>&1; then
                printf "%s" "$input" | xsel --clipboard --input
            else
                echo "Unable to copy: wl-copy, xclip, or xsel not found"
                return 1
            fi
            ;;
        Darwin)
            printf "%s" "$input" | pbcopy
            ;;
        *)
            printf "%s" "$input" | clip
            ;;
    esac
}

# [existing] paste to stdout, or into the file given as an argument
function __paste() {
    local output

    case "$(uname)" in
        Linux)
            if command -v wl-paste >/dev/null 2>&1; then
                output="$(wl-paste)"
            elif command -v xclip >/dev/null 2>&1; then
                output="$(xclip -selection clipboard -o)"
            elif command -v xsel >/dev/null 2>&1; then
                output="$(xsel --clipboard --output)"
            else
                echo "Unable to paste: wl-paste, xclip, or xsel not found"
                return 1
            fi
            ;;
        Darwin)
            output="$(pbpaste)"
            ;;
        *)
            output="$(powershell.exe Get-Clipboard 2>/dev/null | tr -d '\r')"
            ;;
    esac

    if [ "$#" -gt 0 ]; then
        printf "%s" "$output" > "$@"
    else
        printf "%s" "$output"
    fi
}

# [fish] `cmd | clip` -- stdin to clipboard, untouched
clip() {
    case "$(uname)" in
        Linux)
            if   command -v wl-copy >/dev/null 2>&1; then wl-copy
            elif command -v xclip   >/dev/null 2>&1; then xclip -selection clipboard
            elif command -v xsel    >/dev/null 2>&1; then xsel --clipboard --input
            else echo "Unable to copy: wl-copy, xclip, or xsel not found"; return 1
            fi ;;
        Darwin) pbcopy ;;
    esac
}

# [fish] `copy file...` / `cmd | copy` -- same as clip but strips newlines (just wraps the existing __clip)
copy() { __clip "$@"; }

# [fish] cap <cmd...>: run a command, copy "$ cmd" + its output to the clipboard, and still print the output
cap() {
    local out
    out="$(eval "$*" 2>&1)"
    printf '%s\n%s' "\$ $*" "$out" | clip
    printf '%s\n' "$out"
}

# --- navigation / files --------------------------------------------------------

# [fish] faster list: coreutils > eza > lsd > ls
l() {
    if   command -v coreutils >/dev/null 2>&1; then coreutils ls --color=auto "$@"
    elif command -v eza       >/dev/null 2>&1; then eza "$@"
    elif command -v lsd       >/dev/null 2>&1; then lsd "$@"
    else command ls --color=auto "$@"
    fi
}

# [fish] yazi, and cd to wherever you were when you quit
y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [[ -n $cwd && $cwd != $PWD ]]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# [fish] macos-style `open` for linux (detached file manager)
if [[ $(uname) == Linux ]]; then
    open() {
        local fm
        for fm in nautilus pcmanfm dolphin; do
            command -v $fm >/dev/null 2>&1 && { (nohup $fm "${@:-.}" >/dev/null 2>&1 &); return; }
        done
        echo "open: no file manager found (nautilus, pcmanfm, dolphin)"; return 1
    }
fi

# --- search --------------------------------------------------------------------

# [fish] fzf wrapper with the extra multi-select binds
fz() { command fzf --bind 'ctrl-l:toggle-out,ctrl-h:toggle-in,ctrl-space:toggle' "$@"; }

# [fish] sx <pat>: open every file containing <pat> in nvim, jumped to the first match
sx() {
    local f
    f="$(rg -il -- "$*")" || return
    nvim -c "/$*" -- ${(f)f}
}

# [fish] sfx <pat>: like sx, but pick the files with fzf first (tab = multi-select)
sfx() {
    local f
    f="$(rg -i --line-number --color=always -- "$*" | fzf --ansi -m | cut -d: -f1 | sort -u)" || return
    [[ -n $f ]] && nvim -c "/$*" -- ${(f)f}
}

# [fish] rgf [query]: live ripgrep in fzf; <enter> opens $EDITOR at that line  (bound to ctrl-s)
rgf() {
    local rg='rg --column --line-number --no-heading --color=always --smart-case' sel file rest
    sel="$(: | fzf --ansi --disabled --query "$1" --delimiter : \
        --bind "start:reload:$rg {q} || true" \
        --bind "change:reload:$rg {q} || true")" || return
    [[ -n $sel ]] || return
    file=${sel%%:*}; rest=${sel#*:}
    ${EDITOR:-nvim} "+${rest%%:*}" "$file"
}

# --- git -----------------------------------------------------------------------

gpob() { git push origin "$(git branch --show-current)" "$@"; }   # push current branch to origin
gpub() { git pull origin "$(git branch --show-current)" "$@"; }   # pull current branch from origin
gdob() { git diff "origin/$(git branch --show-current)" "$@"; }   # diff local branch vs its origin branch

# [fish] pick a worktree with fzf and remove it (no -f: git refuses if it has local changes)
gwtrm() {
    local wt
    wt="$(git worktree list | fz | awk '{print $1}')" || return
    [[ -n $wt ]] && git worktree remove "$wt"
}

# [fish] pretty git diff (dunk > delta > plain)
gdf() {
    if   command -v dunk  >/dev/null 2>&1; then git diff "$@" | dunk
    elif command -v delta >/dev/null 2>&1; then git diff "$@" | delta
    else git diff "$@"
    fi
}

# [fish] gcp "message" [add-flag]: show diff, `git add -i` (or the given flag), commit, push
gcp() {
    gdf
    git add "${2:--i}"
    git commit -m "$1"
    git push origin
}

# [fish] worktree [git-worktree-add args...] <branch>: add a worktree under <repo>/.worktrees and cd into it
worktree() {
    local git_dir wt_root short last branch_dir
    git_dir="$(git rev-parse --show-toplevel)" || return
    grep -qs '\.worktrees' "$git_dir/.gitignore" || echo ".worktrees" >> "$git_dir/.gitignore"
    wt_root="$git_dir/.worktrees"
    short="$(git rev-parse --short HEAD)"
    for last; do :; done   # last arg = branch/commit
    branch_dir="$wt_root/${last}__$short"
    mkdir -p "$wt_root"
    [[ -e $branch_dir ]] && branch_dir="${branch_dir}__$(date +%Y%m%d-%H%M%S)"
    git worktree add "$branch_dir" "$@"
    if [[ -e $branch_dir ]]; then
        echo "new git worktree created at $branch_dir..."
        cd "$branch_dir"
    else
        echo "error creating git worktree for branch $last at $branch_dir ..."
        return 1
    fi
}

# --- python venvs --------------------------------------------------------------

# first venv dir (one level down, containing pyvenv.cfg) of the cwd, if any
_local_venv_dir() {
    local cfg
    for cfg in ./*/pyvenv.cfg(N) ./.[^.]*/pyvenv.cfg(N); do
        print -r -- "${cfg:h:A}"
        return 0
    done
    return 1
}

# chpwd hook: activate a venv that lives in the directory we just entered
_activate_local_venv() {
    local dir
    dir="$(_local_venv_dir)" || return 0
    [[ -f $dir/bin/activate && $VIRTUAL_ENV != $dir ]] || return 0
    export PYTHON_VENV="$dir"
    source "$dir/bin/activate"
}

# pyv                -> activate local venv, else $PYTHON_VENV, else the last venv in $PYTHON_VENV_DIR
# pyv <name>         -> activate $PYTHON_VENV_DIR/<name>
# pyv ls [filter]    -> list venvs
# pyv new <name> [py version]   |   pyv rm <name>
pyv() {
    local n ver name
    case "$1" in
        ls)
            for n in $(command ls -1 "$PYTHON_VENV_DIR" 2>/dev/null | grep -i -- "$2"); do
                [[ -f $PYTHON_VENV_DIR/$n/bin/activate ]] && print -r -- "$n"
            done
            ;;
        new)
            name="$2"
            if [[ -z $name ]]; then
                echo "Usage: pyv new <venv_name> [python_version]   (ex: pyv new myvenv 3.14)"; return 1
            fi
            ver="${3:-$(python3 --version | awk '{split($2, v, "."); print v[1] "." v[2]}')}"
            if command -v uv >/dev/null 2>&1; then
                uv venv "$PYTHON_VENV_DIR/$name" --python "$ver"
            else
                [[ -n $3 ]] && echo "Warning: uv is not installed, using default python"
                python3 -m venv "$PYTHON_VENV_DIR/$name"
            fi
            export PYTHON_VENV="$PYTHON_VENV_DIR/$name"
            source "$PYTHON_VENV/bin/activate"
            python -m ensurepip && python -m pip install ipython
            ;;
        rm)
            name="$2"
            if [[ -z $name ]]; then echo "Usage: pyv rm <venv_name>"; return 1; fi
            if [[ ! -e $PYTHON_VENV_DIR/$name ]]; then echo "Error: Virtual environment '$name' does not exist."; return 1; fi
            # NOTE: cachyos aliases `rip` to an expac query, so look for the real binary
            if [[ -n $(whence -p rip) ]]; then command rip "$PYTHON_VENV_DIR/$name"; else rm -rf "$PYTHON_VENV_DIR/$name"; fi
            echo "Removed virtual environment: $name"
            ;;
        "")
            local dir
            if dir="$(_local_venv_dir)" && [[ -f $dir/bin/activate ]]; then
                source "$dir/bin/activate"
            elif [[ -n $PYTHON_VENV && -f $PYTHON_VENV/bin/activate ]]; then
                source "$PYTHON_VENV/bin/activate"
            else
                n="$(pyv ls | tail -n 1)"
                [[ -n $n ]] || { echo "pyv: no venvs in $PYTHON_VENV_DIR"; return 1; }
                export PYTHON_VENV="$PYTHON_VENV_DIR/$n"
                source "$PYTHON_VENV/bin/activate"
            fi
            ;;
        *)
            if [[ -f $PYTHON_VENV_DIR/$1/bin/activate ]]; then
                export PYTHON_VENV="$PYTHON_VENV_DIR/$1"
                source "$PYTHON_VENV/bin/activate"
            else
                echo "pyv: no such venv '$1' (try: pyv ls)"; return 1
            fi
            ;;
    esac
}

# py [venv-name] args...: run python from the named venv, or system python3 if the first arg isn't a venv
py() {
    if [[ -n $1 && -x $PYTHON_VENV_DIR/$1/bin/python3 ]]; then
        "$PYTHON_VENV_DIR/$1/bin/python3" "${@:2}"
    else
        python3 "$@"
    fi
}

# --- databricks ----------------------------------------------------------------

# pick a profile with fzf and pin it for this shell (_dx_profile [grep-pattern])
_dx_profile() {
    local p
    p="$(databricks auth profiles | sed 1d | grep -E "${1:-.}" | sed -E 's/YES$//' | fzf --tiebreak=begin | awk '{print $1}')"
    [[ -n $p ]] || return
    export DATABRICKS_CONFIG_PROFILE="$p"
    echo "Using Databricks profile: $p"
}
dp()   { _dx_profile; }        # any profile
dxps() { _dx_profile YES; }    # only valid ones

# --- zle widgets ---------------------------------------------------------------

# same trick fzf uses: run precmd hooks (so p10k notices the new dir) then redraw
_redraw_prompt() {
    local f
    for f in $precmd_functions; do $f; done
    zle reset-prompt
}

# [existing] block cursor in normal mode, beam in insert mode
function _set_cursor() {
    if [[ $TMUX = '' ]]; then
        echo -ne $1
    else
        echo -ne "\ePtmux;\e\e$1\e\\"
    fi
}

function _set_block_cursor() { _set_cursor '\e[2 q' }
function _set_beam_cursor() { _set_cursor '\e[5 q' }

function zle-keymap-select {
    if [[ ${KEYMAP} == vicmd ]] || [[ $1 = 'block' ]]; then
        _set_block_cursor
    else
        _set_beam_cursor
    fi
}

# [existing] yank / put via the system clipboard
function vi-yank-clip {
    zle vi-yank
    echo -n "$CUTBUFFER" | __clip
}

function vi-put-clip {
    CUTBUFFER=$(__paste)
    zle vi-put-after
}

# [fish] `..` then `.` -> `../..` (only when the current word is already a chain of `..`)
_w_expand_dots() {
    local w=${LBUFFER##*[[:space:]]}
    if [[ $w =~ '^(\.\./)*\.\.$' ]]; then LBUFFER+=/..; else LBUFFER+=.; fi
}

_w_yazi() {
    zle -I
    y </dev/tty
    _redraw_prompt
}

_w_fuzzy_grep() {
    zle -I
    rgf </dev/tty
    zle reset-prompt
}

# [fish] fzf_search_history -s, reduced to its one non-duplicate use: copy to clipboard (ctrl-r already inserts)
_w_history_clip() {
    local sel
    sel="$(fc -rl 1 | sed -E 's/^ *[0-9]+\*? +//' | awk '!seen[$0]++' | fz --tiebreak=index)" || { zle redisplay; return; }
    if [[ -n $sel ]]; then
        printf '%s' "$sel" | clip
        zle -M "copied to clipboard: $sel"
    fi
    zle redisplay
}

# [fish] hp ls -> fuzzy pick -> cd
_w_hp_fuzzy() {
    local sel dir
    sel="$(hp ls | grep -- ' -> ' | fz)" || { zle redisplay; return; }
    dir="$(print -r -- "$sel" | sed -E 's/^.* -> //; s/[[:space:]]+$//')"
    [[ -d $dir ]] && builtin cd -- "$dir"
    _redraw_prompt
}

# [fish] same, plus renames the current wezterm workspace
_w_wez_workspace() {
    local sel dir name
    sel="$(hp ls | grep -- ' -> ' | fz)" || { zle redisplay; return; }
    dir="$(print -r -- "$sel" | sed -E 's/^.* -> //; s/[[:space:]]+$//')"
    name="$(print -r -- "$sel" | sed -E 's/ -> .*$//; s/[[:space:]]+$//')"
    if [[ -d $dir ]]; then
        builtin cd -- "$dir"
        wezterm cli rename-workspace "$name" 2>/dev/null
    fi
    _redraw_prompt
}

# [fish] resume the most recent job (current line is saved and comes back after)
_w_fg() {
    (( $#jobstates )) || return
    zle push-input
    BUFFER=fg
    zle accept-line
}

_w_fg_select() {
    (( $#jobstates )) || return
    local sel k v
    sel="$(for k v in ${(kv)jobtexts}; do print -r -- "$k  $v"; done | fz)" || { zle redisplay; return; }
    [[ -n $sel ]] || { zle redisplay; return; }
    zle push-input
    BUFFER="fg %${sel%% *}"
    zle accept-line
}

# ------------------------------------------------------------------------------
# Startup actions (need the functions above)
# ------------------------------------------------------------------------------

# [fish] default python venv (fish runs `pyv` on startup). Remove if you don't want a venv active everywhere.
[[ -d $PYTHON_VENV_DIR ]] && pyv >/dev/null 2>&1

export PATH="/home/shane/.local/bin:$PATH"   # [existing] (Antigravity CLI installer)
