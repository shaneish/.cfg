set -l certs_file $FISH_CONFIG_DIRECTORY/certs.fish
if test -e $certs_file
    source $certs_file
end

if status is-interactive
    _source_local # source machine-specific config (machine is id'd by the _machine_id function and $MACHINE_ID env var

    # tool-specific configs
    if set -q STY
        function fish_prompt
            echo -n (prompt_pwd) '$ '
        end

        fish_config theme choose "Tomorrow Night"
        set_color --bold
        set fish_greeting "> you've been sucked into gnu screen portal $STY"
        set_color normal
    else
        _custom_keybinds # obvious what this is
        fish_vi_key_bindings
        _dependent_configs

        # set python venv
        pyv
    end
end

# wasmer
if type -q wasmer
    export WASMER_DIR="$HOME/.wasmer"
    [ -s "$WASMER_DIR/wasmer.sh" ] && source "$WASMER_DIR/wasmer.sh"
end

# brew
if type -q /home/linuxbrew/.linuxbrew/bin/brew
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv fish)"
end


# Added by Antigravity CLI installer
set -gx PATH "/home/shane/.local/bin" $PATH
