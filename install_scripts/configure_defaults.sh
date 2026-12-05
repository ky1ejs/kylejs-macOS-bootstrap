#!/bin/sh

source functions.sh

# Verification function for system defaults configuration
function verify_configure_defaults() {
    # Check key directories
    if [ ! -d "$HOME/Developer" ] || [ ! -d "$HOME/Developer/kylejs" ]; then
        return 1  # Not completed
    fi
    
    # Check critical defaults
    local xcode_duration=$(defaults read com.apple.dt.Xcode ShowBuildOperationDuration 2>/dev/null)
    if [ "$xcode_duration" != "1" ]; then
        return 1  # Not completed
    fi
    
    # Check screenshot location
    local screenshot_loc=$(defaults read com.apple.screencapture location 2>/dev/null)
    if [ "$screenshot_loc" != "$HOME/Downloads" ]; then
        return 1  # Not completed
    fi
    
    return 0  # Fully completed
}

# Loads a saved plist into a preferences domain through cfprefsd, which a file
# copied into ~/Library/Preferences would not reliably reach.
function import_plist() {
    local domain="$1"
    local plist="$2"
    if defaults import "$domain" "$plist"; then
        return 0
    fi
    # Safari's settings live in its sandbox container, which Terminal can
    # write to only with Full Disk Access.
    printMessage "Could not import $plist into $domain" "$yellow"
    return 1
}

function configure_defaults() {
    startNewSection
    
    if verify_configure_defaults; then
        printMessage "System defaults are already configured" "$green"
        return 0
    fi

    # Proceed with configuration
    printMessage "Configuring system defaults and preferences" "$green"
    
    # Create necessary directories
    mkdir -p "$HOME/Developer/kylejs"

    # Set Xcode build operation duration preference
    defaults write com.apple.dt.Xcode ShowBuildOperationDuration -bool YES

    # Set screenshot location
    defaults write com.apple.screencapture location ~/Downloads
    killall SystemUIServer

    # Dock, Finder, Terminal and Safari come from saved plists. Importing them
    # replaces those apps' current settings, the Dock's layout included, so a
    # Mac that is already set up is asked first, and the answer defaults to no.
    local dock_plist="plists/com.apple.dock.plist.personal"
    if [[ "$MACHINE_TYPE" == "work" ]]; then
        dock_plist="plists/com.apple.dock.plist.work"
    fi

    echo "Replace your Dock, Finder, Terminal and Safari settings with the ones saved in plists/? (y/N)"
    local replace_plists
    read -r replace_plists
    if [[ "$replace_plists" == [Yy]* ]]; then
        import_plist com.apple.dock "$dock_plist" && killall Dock
        import_plist com.apple.finder plists/com.apple.finder.plist && killall Finder
        import_plist com.apple.Terminal plists/com.apple.Terminal.plist
        import_plist com.apple.Safari plists/com.apple.Safari.plist
    else
        printMessage "Kept the current Dock, Finder, Terminal and Safari settings" "$yellow"
    fi

    # Set up quick look for provisioning profiles
    if ! $(exists "brew"); then
        printMessage "Homebrew needs to be installed to setup provisioning profile quick look" "$red"
        exit 1
    fi

    printMessage "Setting up quick look for provisioning profiles" "$green"
    defaults write com.apple.finder QLEnableTextSelection -bool TRUE
    killall Finder

    return 0  # Success
}
