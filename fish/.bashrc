#
# ~/.config/.cfg/fish/.bashrc
#
# bash port of the fish config in this directory (minimal / high-traffic stuff only).
# Layout: existing basics -> env/path -> options -> aliases -> tool init -> keybinds
#         -> FUNCTIONS (bottom).  Key bindings reference functions by name, so they
#         can be registered above the function definitions.
#
# Lines marked [existing] come from the previous ~/.bashrc; [fish] are ported from fish.
#

# If not running interactively, don't do anything [existing]
[[ $- != *i* ]] && return

# ------------------------------------------------------------------------------
# Existing basics
# ------------------------------------------------------------------------------

alias ls='ls --color=auto'      # [existing]
alias grep='grep --color=auto'  # [existing]
PS1='[\u@\h \W]\$ '             # [existing] (replaced by starship below if starship is installed)
. "$HOME/.cargo/env"            # [existing]

# defines `hp` (bhop wrapper) [existing]
. "/home/shane/.config/bhop/scripts/runner.sh"

# ------------------------------------------------------------------------------
# Helpers needed before the functions section (called at load time below)
# ------------------------------------------------------------------------------

_path_prepend() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) [[ -d $1 ]] && PATH="$1:$PATH" ;;
    esac
}

# _bind_run <letter> '<command>': ctrl-<letter> (vi insert mode) runs <command> as if typed
_bind_run() {
    bind -m vi-insert -x "\"\\C-x\\C-$1\": READLINE_LINE=' $2'"
    bind -m vi-insert "\"\\C-$1\": \"\\C-x\\C-$1\\C-m\""
}

# ------------------------------------------------------------------------------
# Env + PATH
# ------------------------------------------------------------------------------

# [fish] dir layout vars (fish: _source_once)
export CONFIG_DIRECTORY="$HOME/.config"
export CFG_DIRECTORY="$CONFIG_DIRECTORY/.cfg"
export SCRIPTS_DIRECTORY="$CONFIG_DIRECTORY/scripts"
export NVIM_DIRECTORY="$CONFIG_DIRECTORY/nvim"
export PYTHON_VENV_DIR="$HOME/.local/venvs"
export CLI_NOTES="$CONFIG_DIRECTORY/notes/cmd_examples.txt"
export BAT_THEME=gruvbox-light

# [fish] first available editor
for _e in nvim vim vi; do
    command -v "$_e" >/dev/null 2>&1 && { export EDITOR=$_e; break; }
done
unset _e
command -v zen-browser >/dev/null 2>&1 && export BROWSER=zen-browser

# [fish] PATH additions (only if the dir exists, never duplicated)
for _d in "$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/.modular/bin" "$HOME/.config/scripts" "$HOME/.go/bin" "$HOME/go/bin" "$HOME/.opencode/bin" "$CFG_DIRECTORY/bin" /opt/homebrew/bin; do
    _path_prepend "$_d"
done
unset _d
export PATH
[[ -x /home/linuxbrew/.linuxbrew/bin/brew ]] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
[[ -f $HOME/.elan/env ]] && . "$HOME/.elan/env"

# ------------------------------------------------------------------------------
# Options
# ------------------------------------------------------------------------------

set -o vi                                  # [fish] fish_vi_key_bindings (same as the zsh setup)
stty -ixon 2>/dev/null                     # [fish] free up ctrl-s (bound below) from terminal flow control

# history: bigger, shared across sessions, ignore dups / leading-space commands (the ctrl-g/ctrl-s... binds use the latter)
HISTCONTROL=ignoreboth
HISTSIZE=50000
HISTFILESIZE=100000
shopt -s histappend

# readline: fish-ish completion + vi-mode cursor shapes (same escapes the zsh config uses: block=normal, beam=insert)
bind 'set keyseq-timeout 10'               # zsh: KEYTIMEOUT=1 (fast <esc>)
bind 'set show-all-if-ambiguous on'
bind 'set completion-ignore-case on'
bind 'set show-mode-in-prompt on'
bind 'set vi-ins-mode-string \1\e[5 q\2'
bind 'set vi-cmd-mode-string \1\e[2 q\2'

[[ -r /usr/share/bash-completion/bash_completion ]] && . /usr/share/bash-completion/bash_completion

# ------------------------------------------------------------------------------
# Aliases (fish abbrs -> aliases)
# ------------------------------------------------------------------------------

# --- git (same names as the zsh config)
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
    source <(databricks completion bash 2>/dev/null) 2>/dev/null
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

command -v fzf >/dev/null 2>&1 && eval "$(fzf --bash)"        # ctrl-r / ctrl-t / alt-c
command -v starship >/dev/null 2>&1 && eval "$(starship init bash)"   # [fish] prompt; keeps the PS1 above if starship is missing

# ------------------------------------------------------------------------------
# Keybinds (vi insert mode; same keys as fish's _custom_keybinds)
# ------------------------------------------------------------------------------
# Readline can't run a program and then redraw a changed prompt, so keys that run
# something (or cd) type ` <cmd>` + Enter for you (leading space => not in history).
# NOTE: that replaces whatever you had typed on the line.   See _bind_run (above).

_bind_run g '_hp_fuzzy_cd'          # ctrl-g  fuzzy bhop shortcuts -> cd
_bind_run y 'y'                     # ctrl-y  yazi, cd on exit
_bind_run s 'rgf'                   # ctrl-s  live ripgrep -> open in $EDITOR
_bind_run b 'fg 2>/dev/null'        # ctrl-b  resume most recent job
_bind_run j '_fg_select'            # ctrl-j  pick a job to resume
if [[ -n $WEZTERM_PANE ]] && command -v wezterm >/dev/null 2>&1; then
    _bind_run w '_wez_workspace'    # ctrl-w  bhop shortcut -> cd + rename wezterm workspace
fi
bind -m vi-insert -x '"\C-h": _history_clip'     # pick a history entry -> clipboard
bind -m vi-insert -x '".": _expand_dots'         # ... -> ../..
bind -m vi-insert '"\C-l": forward-word'

# ==============================================================================
# FUNCTIONS
# ==============================================================================

# --- clipboard -------------------------------------------------------------------

# `cmd | clip` -- stdin to clipboard, untouched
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

# `copy file...` / `cmd | copy` -- same, but strips newlines (like the zsh __clip)
copy() { cat "$@" | tr -d '\n' | clip; }

# cap <cmd...>: run a command, copy "$ cmd" + its output to the clipboard, and still print the output
cap() {
    local out
    out="$(eval "$*" 2>&1)"
    printf '%s\n%s' "\$ $*" "$out" | clip
    printf '%s\n' "$out"
}

# --- navigation / files ----------------------------------------------------------

# faster list: coreutils > eza > lsd > ls
l() {
    if   command -v coreutils >/dev/null 2>&1; then coreutils ls --color=auto "$@"
    elif command -v eza       >/dev/null 2>&1; then eza "$@"
    elif command -v lsd       >/dev/null 2>&1; then lsd "$@"
    else command ls --color=auto "$@"
    fi
}

# cd that also activates a venv found in the new directory (fish overrides `cd` the same way)
cd() {
    builtin cd "$@" || return
    _activate_local_venv
    return 0
}

# yazi, and cd to wherever you were when you quit
y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [[ -n $cwd && $cwd != "$PWD" ]]; then
        cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# macos-style `open` for linux (detached file manager)
if [[ $(uname) == Linux ]]; then
    open() {
        local fm
        for fm in nautilus pcmanfm dolphin; do
            command -v "$fm" >/dev/null 2>&1 && { (nohup "$fm" "${@:-.}" >/dev/null 2>&1 &); return; }
        done
        echo "open: no file manager found (nautilus, pcmanfm, dolphin)"; return 1
    }
fi

# --- search ----------------------------------------------------------------------

# fzf wrapper with the extra multi-select binds
fz() { command fzf --bind 'ctrl-l:toggle-out,ctrl-h:toggle-in,ctrl-space:toggle' "$@"; }

# sx <pat>: open every file containing <pat> in nvim, jumped to the first match
sx() {
    local f
    f="$(rg -il -- "$*")" || return
    mapfile -t f <<< "$f"
    nvim -c "/$*" -- "${f[@]}"
}

# sfx <pat>: like sx, but pick the files with fzf first (tab = multi-select)
sfx() {
    local f
    f="$(rg -i --line-number --color=always -- "$*" | fzf --ansi -m | cut -d: -f1 | sort -u)" || return
    [[ -n $f ]] || return
    mapfile -t f <<< "$f"
    nvim -c "/$*" -- "${f[@]}"
}

# rgf [query]: live ripgrep in fzf; <enter> opens $EDITOR at that line  (bound to ctrl-s)
rgf() {
    local rg='rg --column --line-number --no-heading --color=always --smart-case' sel file rest
    sel="$(: | fzf --ansi --disabled --query "$1" --delimiter : \
        --bind "start:reload:$rg {q} || true" \
        --bind "change:reload:$rg {q} || true")" || return
    [[ -n $sel ]] || return
    file=${sel%%:*}; rest=${sel#*:}
    ${EDITOR:-nvim} "+${rest%%:*}" "$file"
}

# --- git -------------------------------------------------------------------------

gpob() { git push origin "$(git branch --show-current)" "$@"; }   # push current branch to origin
gpub() { git pull origin "$(git branch --show-current)" "$@"; }   # pull current branch from origin
gdob() { git diff "origin/$(git branch --show-current)" "$@"; }   # diff local branch vs its origin branch

# pick a worktree with fzf and remove it (no -f: git refuses if it has local changes)
gwtrm() {
    local wt
    wt="$(git worktree list | fz | awk '{print $1}')" || return
    [[ -n $wt ]] && git worktree remove "$wt"
}

# pretty git diff (dunk > delta > plain)
gdf() {
    if   command -v dunk  >/dev/null 2>&1; then git diff "$@" | dunk
    elif command -v delta >/dev/null 2>&1; then git diff "$@" | delta
    else git diff "$@"
    fi
}

# gcp "message" [add-flag]: show diff, `git add -i` (or the given flag), commit, push
gcp() {
    gdf
    git add "${2:--i}"
    git commit -m "$1"
    git push origin
}

# worktree [git-worktree-add args...] <branch>: add a worktree under <repo>/.worktrees and cd into it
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

# --- python venvs ----------------------------------------------------------------

# first venv dir (one level down, containing pyvenv.cfg) of the cwd, if any
_local_venv_dir() {
    local cfg
    for cfg in ./*/pyvenv.cfg ./.[!.]*/pyvenv.cfg; do
        [[ -f $cfg ]] && { (cd "$(dirname "$cfg")" && pwd); return 0; }
    done
    return 1
}

# called by cd: activate a venv that lives in the directory we just entered
_activate_local_venv() {
    local dir
    dir="$(_local_venv_dir)" || return 0
    [[ -f $dir/bin/activate && $VIRTUAL_ENV != "$dir" ]] || return 0
    export PYTHON_VENV="$dir"
    . "$dir/bin/activate"
}

# pyv                -> activate local venv, else $PYTHON_VENV, else the last venv in $PYTHON_VENV_DIR
# pyv <name>         -> activate $PYTHON_VENV_DIR/<name>
# pyv ls [filter]    -> list venvs
# pyv new <name> [py version]   |   pyv rm <name>
pyv() {
    local n ver name dir
    case "$1" in
        ls)
            for n in $(command ls -1 "$PYTHON_VENV_DIR" 2>/dev/null | grep -i -- "$2"); do
                [[ -f $PYTHON_VENV_DIR/$n/bin/activate ]] && echo "$n"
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
            . "$PYTHON_VENV/bin/activate"
            python -m ensurepip && python -m pip install ipython
            ;;
        rm)
            name="$2"
            if [[ -z $name ]]; then echo "Usage: pyv rm <venv_name>"; return 1; fi
            if [[ ! -e $PYTHON_VENV_DIR/$name ]]; then echo "Error: Virtual environment '$name' does not exist."; return 1; fi
            if [[ -n $(type -P rip) ]]; then command rip "$PYTHON_VENV_DIR/$name"; else rm -rf "$PYTHON_VENV_DIR/$name"; fi
            echo "Removed virtual environment: $name"
            ;;
        "")
            if dir="$(_local_venv_dir)" && [[ -f $dir/bin/activate ]]; then
                . "$dir/bin/activate"
            elif [[ -n $PYTHON_VENV && -f $PYTHON_VENV/bin/activate ]]; then
                . "$PYTHON_VENV/bin/activate"
            else
                n="$(pyv ls | tail -n 1)"
                [[ -n $n ]] || { echo "pyv: no venvs in $PYTHON_VENV_DIR"; return 1; }
                export PYTHON_VENV="$PYTHON_VENV_DIR/$n"
                . "$PYTHON_VENV/bin/activate"
            fi
            ;;
        *)
            if [[ -f $PYTHON_VENV_DIR/$1/bin/activate ]]; then
                export PYTHON_VENV="$PYTHON_VENV_DIR/$1"
                . "$PYTHON_VENV/bin/activate"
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

# --- databricks ------------------------------------------------------------------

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

# --- key binding helpers -----------------------------------------------------------

# `..` then `.` -> `../..` (only when the current word is already a chain of `..`)
_expand_dots() {
    local left=${READLINE_LINE:0:READLINE_POINT} ins=. re='^(\.\./)*\.\.$'
    [[ ${left##*[[:space:]]} =~ $re ]] && ins=/..
    READLINE_LINE="${left}${ins}${READLINE_LINE:READLINE_POINT}"
    READLINE_POINT=$(( READLINE_POINT + ${#ins} ))
}

# fzf_search_history -s, reduced to its one non-duplicate use: copy to clipboard (ctrl-r already inserts)
_history_clip() {
    local sel
    sel="$(history | sed -E 's/^ *[0-9]+\*? +//' | tac | awk '!seen[$0]++' | fz --tiebreak=index --height=40% --reverse)" || return
    [[ -n $sel ]] && printf '%s' "$sel" | clip
}

# hp ls -> fuzzy pick -> cd
_hp_fuzzy_cd() {
    local sel dir
    sel="$(hp ls | grep -- ' -> ' | fz)" || return
    dir="$(sed -E 's/^.* -> //; s/[[:space:]]+$//' <<< "$sel")"
    [[ -d $dir ]] && cd -- "$dir"
}

# same, plus renames the current wezterm workspace
_wez_workspace() {
    local sel dir name
    sel="$(hp ls | grep -- ' -> ' | fz)" || return
    dir="$(sed -E 's/^.* -> //; s/[[:space:]]+$//' <<< "$sel")"
    name="$(sed -E 's/ -> .*$//; s/[[:space:]]+$//' <<< "$sel")"
    if [[ -d $dir ]]; then
        cd -- "$dir"
        wezterm cli rename-workspace "$name" 2>/dev/null
    fi
}

# pick a job with fzf and resume it
_fg_select() {
    local sel
    sel="$(jobs | fz | sed -E 's/^\[([0-9]+)\].*/\1/')"
    [[ -n $sel ]] && fg "%$sel"
}

# ------------------------------------------------------------------------------
# Startup actions (need the functions above)
# ------------------------------------------------------------------------------

# [fish] default python venv (fish runs `pyv` on startup). Remove if you don't want a venv active everywhere.
[[ -d $PYTHON_VENV_DIR ]] && pyv >/dev/null 2>&1

# Added by Antigravity CLI installer [existing]
export PATH="/home/shane/.local/bin:$PATH"
