function rainbow --description "Print text in all colors on all background colors"
    set text (string join " " $argv)
    if test -z "$text"
        set text "Sample text"
    end

    set colors black red green yellow blue magenta cyan white
    set bright_colors brblack brred brgreen bryellow brblue brmagenta brcyan brwhite

    set all_colors $colors $bright_colors

    for fg in $all_colors
        for bg in $all_colors
            set_color -b $bg $fg
            printf "%-20s on %-20s | %s\n" $fg $bg $text
            set_color normal
        end
        echo
    end
end

