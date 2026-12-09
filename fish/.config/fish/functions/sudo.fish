function sudo --wraps sudo --description 'sudo that sends a desktop notification when it needs a password'
    # If credentials aren't cached, sudo will prompt, so ping the desktop first.
    if not command sudo -n true 2>/dev/null
        notify-send --urgency=critical --app-name=sudo --icon=dialog-password \
            "sudo needs your password" "sudo $argv" 2>/dev/null &
        disown 2>/dev/null
    end
    command sudo $argv
end
