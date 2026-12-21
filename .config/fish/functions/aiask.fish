# Examples of calling aiask:
# aiask "how to find out which package installed a dependency pacakge yay/pacman" fdgg.fish
#
# aiask "how does this function work?" fdgg .fish
#
# aiask "how does this function work?" functions/ fdgg.fish
#
# NOTICE:
# Because fdgg constructs the search pattern as "**/$argv[1]$argv[2]", you can call aiask in three ways:
#
#  1 Filename or glob pattern only (leaving $argv[3] empty): Matches fdgg.fish anywhere in the current directory
#    tree.
#  2 File stem and extension split across arguments: $argv[2] as the prefix and $argv[3] as the suffix/extension.
#  3 Subdirectory and filename: $argv[2] as a directory prefix (e.g., functions/) and $argv[3] as the filename or
#    pattern.
#
# Any remaining arguments ($argv[4..-1]) are forwarded directly to aider.
#
function aiask --wraps='aider --message' --description='Ask a question to the AI assistant using aider' --argument-names question additional_arguments
    aider --subtree-only --aiderignore ~/.aider/.aiderignore --no-git --no-gitignore --no-add-gitignore-files --no-auto-commits --skip-sanity-check-repo --no-auto-lint --no-show-model-warnings --no-analytics --no-check-update --message "/ask $argv[1]" --watch-files (fdgg $argv[2] $argv[3]) $argv[4..-1]
end
