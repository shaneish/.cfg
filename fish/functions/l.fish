function l -d "faster list"
    if type -q coreutils
        coreutils ls --color=auto $argv[1..]
    else if type -q eza
        eza $argv[1..]
    else if type -q lsd
        lsd $argv[1..]
    else
        ls $argv[1..]
    end
end
