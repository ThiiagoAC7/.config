# Utility functions

autoload -Uz add-zsh-hook

_term_title_precmd() {
    [[ $TERM == dumb ]] && return
    print -Pn "\e]0;%15<..<%~%<<\a"
}

_term_title_preexec() {
    [[ $TERM == dumb ]] && return
    emulate -L zsh
    setopt extended_glob
    local cmd="${1[(wr)^(*=*|sudo|ssh|-*)]}"
    [[ -n $cmd ]] && printf '\e]0;%s\a' "$cmd"
}

add-zsh-hook precmd _term_title_precmd
add-zsh-hook preexec _term_title_preexec

## cleans mem cache
memclean() {
    if sudo sh -c "echo 3 > /proc/sys/vm/drop_caches"; then
        echo "Memory cache successfully cleaned."
    else
        echo "Failed to clean memory cache. Check permissions."
    fi
}

pdfzf() {
    RG_PREFIX='rga -t pdf -i -0 --files-with-matches'
    FZF_DEFAULT_COMMAND="$RG_PREFIX '' ." \
        fzf --ansi --read0 --phony -q "" \
        --bind "change:reload:$RG_PREFIX {q} ." \
        --preview 'rga -t pdf -i --pretty --context 5 {q} -- {}' \
        --preview-window 'right,60%,wrap' \
        --keep-right \
    }

discordupdate() {
    URL="https://discord.com/api/download/stable?platform=linux&format=deb"
    FILE_NAME="/tmp/discord.deb"

    echo "Fetching the latest version from Discord servers..."
    curl -L "$URL" -o "$FILE_NAME"

    echo "Installing/Updating Discord..."
    sudo dpkg -i "$FILE_NAME"

    # 3. Cleanup
    echo "Removing the temporary installer..."
    rm "$FILE_NAME"

    echo "--- Discord is up to date! ---"
}

# ctrl+f: pick a directory with zoxide and cd there
zpick() {
	local dir
	dir=$(zoxide query --interactive) && builtin cd -- "$dir"
	zle reset-prompt
}
zle -N zpick
bindkey '^F' zpick

function yaz() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}
