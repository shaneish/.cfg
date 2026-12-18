function open --description "macos-style open command"
    if type -q nautilus
        nohup nautilus "$argv" >/dev/null 2>&1 &
    else if type -q pcmanfm
        nohup pcmanfm "$argv" >/dev/null 2>&1 &
    else if type -q dolphin
        nohup dolphin "$argv" >/dev/null 2>&1 &
        disown
    end
end
