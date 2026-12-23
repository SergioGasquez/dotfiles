# ~/.config/fish/conf.d/platform.fish
# Loaded before config.fish, so Homebrew tools are available to the shared config.
# Brew
/opt/homebrew/bin/brew shellenv | source

# Shared steps (__upup_step, upup_tools, upup_apps) live in conf.d/upup.fish
function upup
    __upup_step dotfiles upup_dotfiles
    __upup_step brew-update brew update
    __upup_step brew-upgrade brew upgrade --yes
    # Defined by dotfiles-media_server on the media server host.
    if functions -q media_server_update
        __upup_step media-server media_server_update
    end
    upup_tools
    upup_apps
    __upup_step completions comp
    __upup_summary
end

# Runs from the dotfiles.upup launch agent at login and every hour, and calls
# upup_auto once per day. Without a network it leaves the day unmarked, so the
# next check tries again. The media server only runs it from 04:00 to 06:59,
# because it can restart the media apps.
function upup_daily
    if functions -q media_server_update
        string match -qr '^0[456]$' (date +%H); or return 0
    end
    set -l stamp ~/.local/state/upup/last-run
    set -l today (date +%F)
    test "$(cat $stamp 2>/dev/null)" = $today; and return
    # Wait up to 2 minutes for the network, e.g. right after login
    curl -s --head -o /dev/null --max-time 10 --retry 12 --retry-delay 10 --retry-max-time 120 --retry-all-errors https://github.com
    or return 0
    mkdir -p (dirname $stamp); and echo $today >$stamp; or return
    upup_auto &>~/Library/Logs/upup.log
end

# Pulls the dotfiles and updates the formulae, media server apps (on its host)
# and user-level tools, then offers the full interactive upup if a cask update,
# which can ask for the password or quit its app, is ready or a step failed.
function upup_auto
    __upup_step dotfiles upup_dotfiles
    __upup_step brew-update brew update
    __upup_step brew-formulae brew upgrade --formula --yes
    # Defined by dotfiles-media_server on the media server host.
    if functions -q media_server_update
        __upup_step media-server media_server_update
    end
    upup_tools
    set -l failed $__upup_failed
    set -e __upup_failed

    set -l body
    set -l casks (brew outdated --cask --quiet)
    set -q casks[1]
    and set -a body "App updates are ready: $(string join ', ' $casks)."
    set -q failed[1]
    and set -a body "Failed: $failed. See ~/Library/Logs/upup.log."

    set -q body[1]; and __upup_offer "$body"
    not set -q failed[1]
end

# Asks whether to open Ghostty with the full upup. launchd starts no other run
# while the dialog is open, so it closes after 12 hours to not block the next day.
function __upup_offer -a body
    set -l answer (osascript -e 'on run argv
        display dialog (item 1 of argv) with title "upup" buttons {"Later", "Run upup"} default button "Later" giving up after 43200
    end run' -- $body)
    if string match -q 'button returned:Run upup*' -- $answer
        open -na Ghostty --args -e (status fish-path) -c 'upup; read -P "Press Enter to close "'
    end
end
