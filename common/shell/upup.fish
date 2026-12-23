# ~/.config/fish/conf.d/upup.fish
# Update steps shared by the platform `upup` functions (platform.fish) and the
# Linux upup timer. Each step runs even if an earlier one failed; failures are
# collected in __upup_failed and reported by __upup_summary.

# Usage: __upup_step <name> <command...>
function __upup_step -a name
    set -e argv[1]
    set_color --bold blue
    echo "==> $name"
    set_color normal
    $argv
    or set -ga __upup_failed $name
end

# Answers yes to any prompt from <command...>
function __upup_yes
    yes | $argv
end

# Fast-forwards ~/.dotfiles to origin/main and applies it. Most targets are
# symlinks, so the pull applies content changes; `dot link` adds new mappings
# and systemd picks up changed user units. Refuses to run off main and never
# merges, so local work is left alone. Changes to upup itself take effect in
# the next shell.
function upup_dotfiles
    set -l repo ~/.dotfiles
    if test "$(git -C $repo branch --show-current)" != main
        echo "dotfiles: $repo is not on main, skipping"
        return 1
    end
    git -C $repo pull --ff-only --no-rebase origin main; or return
    dot link; or return
    if type -q systemctl
        systemctl --user daemon-reload
    end
end

# User-level tools that update without root or a terminal, so the timer can
# run them unattended. Tools that are not installed are skipped.
function upup_tools
    type -q cargo-install-update; and __upup_step cargo cargo install-update -a -g
    type -q rustup; and __upup_step rustup rustup update
    type -q espup; and __upup_step espup __upup_yes espup update
    type -q pi; and __upup_step pi __upup_yes pi update --all
    type -q uv; and __upup_step uv uv tool upgrade --all
    # Homebrew's herdr refuses to update itself; `brew upgrade` covers it
    type -q herdr; and not string match -q '/opt/homebrew/*' (command -s herdr)
    and __upup_step herdr herdr update
end

# Apps whose update restarts a background service and can interrupt running
# agent sessions, so they only update from an interactive `upup`
function upup_apps
    type -q t3; and __upup_step t3 t3 update
    type -q codex; and __upup_step codex codex update
end

# Prints the failed steps, clears the list, and returns 1 if any failed
function __upup_summary
    if set -q __upup_failed[1]
        set_color --bold red
        echo "upup: failed: $__upup_failed"
        set_color normal
        set -e __upup_failed
        return 1
    end
    set_color --bold green
    echo "upup: done"
    set_color normal
end
