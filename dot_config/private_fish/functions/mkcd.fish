function mkcd
    if test (count $argv) -eq 0
        echo "usage: mkcd <dir>"
        return 1
    end

    mkdir -p -- $argv[1]; and cd -- $argv[1]
end
