#!/bin/bash

source functions.sh

# ~/.ssh/config stays per machine (it is not linked, because ~/.ssh also holds
# known_hosts and keys). It pulls in the shared homelab hosts, linked at
# ~/.config/ssh/config, with one Include line. That line has to come before
# any Host or Match block: ssh keeps the first value it obtains for a keyword,
# and an Include inside a block applies only to that block.
SSH_CONFIG="$HOME/.ssh/config"
SSH_INCLUDE_LINE="Include ~/.config/ssh/config"
SSH_INCLUDE_PATTERN='^[[:space:]]*Include[[:space:]]+(~|\$HOME)/\.config/ssh/config[[:space:]]*$'

# Succeeds when the Include line is in ~/.ssh/config above any Host or Match.
function verify_configure_ssh() {
    [ -f "$SSH_CONFIG" ] || return 1
    awk -v pattern="$SSH_INCLUDE_PATTERN" '
        $0 ~ pattern { found = 1; exit }
        tolower($1) == "host" || tolower($1) == "match" { exit }
        END { exit !found }
    ' "$SSH_CONFIG"
}

function configure_ssh() {
    startNewSection

    if verify_configure_ssh; then
        printMessage "~/.ssh/config already includes the homelab hosts" "$green"
        return 0
    fi

    printMessage "Adding the homelab hosts to ~/.ssh/config" "$green"

    mkdir -p "$HOME/.ssh"
    chmod 700 "$HOME/.ssh"

    if [ ! -f "$SSH_CONFIG" ]; then
        printf '%s\n' "$SSH_INCLUDE_LINE" > "$SSH_CONFIG"
        chmod 600 "$SSH_CONFIG"
        return 0
    fi

    local backup="$SSH_CONFIG.backup.$(date +%Y%m%d_%H%M%S)"
    cp -p "$SSH_CONFIG" "$backup" || return 1
    echo "Backed up existing $SSH_CONFIG to $backup"

    # Put the line at the top, dropping any copy of it lower down that sat
    # inside a block. Writing through the existing file keeps its permissions,
    # and keeps it a symlink if it is one.
    local updated
    updated="$(
        printf '%s\n\n' "$SSH_INCLUDE_LINE"
        grep -Ev "$SSH_INCLUDE_PATTERN" "$backup"
    )" || true
    printf '%s\n' "$updated" > "$SSH_CONFIG" || return 1

    verify_configure_ssh
}
