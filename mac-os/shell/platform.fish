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
