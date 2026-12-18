function _dependent_configs
    switch (uname)
        case Linux
            abbr -a limited systemd-run --user --scope --quiet -p CPUQuota=200% -p MemoryHigh=2G -p MemoryMax=4G
        case Darwin
            abbr -a limited taskpolicy -b
    end
    if type -q starship
        starship init fish | source
    end

    if type -q sk
        skim_key_bindings
        alias fz="sk --bind 'ctrl-l:toggle+out,ctrl-h:toggle+in,ctrl-space:toggle'"
    end
    if type -q fzf
        fzf --fish | source
        alias fz="fzf --bind 'ctrl-l:toggle-out,ctrl-h:toggle-in,ctrl-space:toggle'"
    end
    if type -q rust-parallel
        abbr -a rp rust-parallel
    end
    if type -q fselect
        abbr -a fs fselect
    end
    if type -q coreutils
        abbr -a cu coreutils
    end
    if type -q databricks
        source $FISH_CONFIG_DIRECTORY/databricks.fish
    end
    if type -q git
        source $FISH_CONFIG_DIRECTORY/git.fish
    end
    if type -q "bhop"
        alias _hp_fz_fixed="bhop __bhop_list__ | fnk filter -f 'f -> \":\" not in f' | fz -m | fnk map -f 'f -> f.split()[-1]' | xargs"
        alias _hp_fz="bhop __bhop_list__ | rg '\->' | fz -m | awk -F'->' '{print $2}' | xargs"
        alias hg="cd (_hp_fz_fixed)"
        alias ho="_hp_fz_fixed $EDITOR"
    end
    if test -d "$HOME/.elan"
        source "$HOME/.elan/env"
    end
    if type -q vex
        # alias vx="vex -t solarized-light"
        abbr vx vex -t solarized-light
    end
end
