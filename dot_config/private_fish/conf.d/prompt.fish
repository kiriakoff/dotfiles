function fish_prompt
    if set -q VIRTUAL_ENV
        set_color cyan
        set_color -b normal
        echo -n ''
    end
    set_color -b cyan
    set_color -o black
    if ! set -q VIRTUAL_ENV
        echo -n ' '
    end
    echo -n (prompt_pwd)
    set_color cyan
    set_color -b normal
    echo -n ' '
    set_color normal
end
