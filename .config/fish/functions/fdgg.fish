function fdgg --wraps='fd -i --glob' --description 'fd -i --glob with glob pattern built from arguments'
    set -l pattern (string replace -r '^\./' '' -- "$argv[1]$argv[2]")
    fd -i --full-path --hidden --glob "**/$pattern" $argv[3..-1]
end
