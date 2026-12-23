# ~/.config/fish/conf.d/platform.fish
# Arch Linux
# Shared steps (__upup_step, upup_tools, upup_apps) live in conf.d/upup.fish
function upup
    __upup_step dotfiles upup_dotfiles
    __upup_step paru paru -Syu --devel --sudoloop --noconfirm
    __upup_step orphans paru --clean --sudoloop --noconfirm
    type -q npm; and __upup_step npm sudo npm update -g
    type -q fwupdmgr; and __upup_step firmware __upup_fwupd
    upup_tools
    upup_apps
    __upup_step completions comp
    __upup_pacnew
    __upup_reboot_needed; and echo "upup: reboot to finish the kernel update"
    __upup_summary
end

# Runs from upup.timer: pulls the dotfiles, updates the user-level tools, then
# notifies about pending system updates, failures, or a needed reboot. Clicking
# "Run upup" opens Ghostty with the full interactive upup, which asks for sudo.
function upup_auto
    __upup_step dotfiles upup_dotfiles
    upup_tools
    set -l failed $__upup_failed
    set -e __upup_failed

    set -l body
    if type -q checkupdates
        set -l repo (checkupdates 2>/dev/null | count)
        set -l aur (paru -Qua 2>/dev/null | count)
        test (math $repo + $aur) -gt 0
        and set -a body "$repo repo and $aur AUR updates are ready."
    else
        set -a body "Run upup to update system packages."
    end
    set -q failed[1]
    and set -a body "Failed: $failed. See journalctl --user -u upup."
    __upup_reboot_needed
    and set -a body "Reboot to finish the kernel update."

    if set -q body[1]
        systemd-run --user --collect --quiet -- fish -c '__upup_notify $argv' "$body"
    end
    not set -q failed[1]
end

function __upup_notify -a body
    set -l action (notify-send -a upup -i system-software-update -A 'run=Run upup' -w 'System updates' $body)
    if test "$action" = run
        ghostty -e fish -c 'upup; read -P "Press Enter to close "'
    end
end

# fwupdmgr exits 2 when there is nothing to do
function __upup_fwupd
    fwupdmgr refresh
    contains $status 0 2; or return
    fwupdmgr update
    contains $status 0 2
end

# Lists config files pacman left for a manual merge (use pacdiff)
function __upup_pacnew
    set -l files (find /etc -name '*.pacnew' -o -name '*.pacsave' 2>/dev/null)
    set -q files[1]; or return 0
    set_color --bold yellow
    echo "upup: merge these with pacdiff:"
    set_color normal
    printf '  %s\n' $files
end

# The running kernel's modules are gone once pacman installs a new kernel
function __upup_reboot_needed
    not test -d /usr/lib/modules/(uname -r)
end
