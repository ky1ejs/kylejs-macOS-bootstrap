#!/bin/bash

source functions.sh

BREW_URL="https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh"

function brewFilePath() {
  # check MACHINE_TYPE environment variable to determine the Brewfile path
  if [[ "$MACHINE_TYPE" == "work" ]]; then
    echo "Brewfile.work"
  else
    echo "Brewfile.personal"
  fi
}

# Succeeds when Homebrew is installed and both Brewfiles are satisfied, so a
# run after a `git pull` installs whatever the Brewfiles have gained since.
function verify_install_brew() {
    # update the PATH to include Homebrew
    if [[ ":$PATH:" != *":/opt/homebrew/bin:"* ]]; then
      export PATH="/opt/homebrew/bin:$PATH"
    fi

    if ! exists "brew"; then
      return 1  # Not completed
    fi

    local status=0
    local BREWFILE=$(brewFilePath)
    for brewfile in "Brewfile" "$BREWFILE"; do
      if ! brew bundle check --file="$brewfile" >/dev/null 2>&1; then
        printMessage "$brewfile is partially installed or needs updating" "$yellow"
        status=2
      fi
    done

    return $status
}

function install_brew() {
  if verify_install_brew; then
    printMessage "Homebrew is already installed and verified" "$green"
    return 0
  fi

  if ! exists "brew"; then
    # Check for Xcode dependency
    if [ ! -d /Applications/Xcode.app ]; then
      handleError "Xcode needs to be installed to setup homebrew"
    fi

    if /bin/bash -c "$(curl -fsSL ${BREW_URL})"; then
      printMessage "Homebrew installed successfully" "$green"
    else
      handleError "Failed to install Homebrew"
    fi
  fi

  # Update Homebrew
  printMessage "Updating Homebrew" "$green"
  if brew update; then
    printMessage "Homebrew updated successfully" "$green"
  else
    printMessage "Warning: Homebrew update failed" "$red"
  fi

  # brew bundle installs only what is missing, so running it again is safe.
  local BREWFILE=$(brewFilePath)
  for brewfile in "Brewfile" "$BREWFILE"; do
    printMessage "Installing packages and apps from $brewfile" "$green"
    if brew bundle --file="$brewfile"; then
      printMessage "$brewfile packages installed successfully" "$green"
    else
      handleError "Some failures in installing packages for $brewfile"
    fi
  done
}
