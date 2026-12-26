function claude-other
    set -lx CLAUDE_CONFIG_DIR "$HOME/.claude-other"
    claude $argv
end
