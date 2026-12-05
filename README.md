## macOS Bootstrap
Some people call these kind of repos `username/dotfiles`, but they usually contain a lot more than just dotfiles.

This repo contains my dotfiles, command line tools, applications and various configuration I use on my mac.

### Usage

```shell
git clone git@github.com:ky1ejs/kylejs-macOS-bootstrap.git ~/Developer/kylejs-macOS-bootstrap
cd ~/Developer/kylejs-macOS-bootstrap
./install.sh
```

#### Dotfiles only

On a Mac that is set up some other way (the homelab Mac Studio is configured by nix-darwin from [ky1ejs/homelab](https://github.com/ky1ejs/homelab)), link the dotfiles and `bin/` without installing apps or changing macOS settings:

```shell
./link.sh
```

The links point into the checkout, so the same files serve every Mac. Edit them on either machine, commit, and `git pull` on the other. Each machine's `~/.config/git/config.local` holds what differs, such as `user.email`, or `[commit] gpgsign = false` where there is no signing key.

#### SSH to the homelab

`Dotfiles/.config/ssh/config` defines `ssh nas` and `ssh ms` (the Mac Studio). Each one uses the tailnet name while Tailscale is connected and the LAN address while it is not. `ssh ms-unlock` unlocks the Mac Studio's FileVault after a restart, at home or away, as the `worker` user, which logs it in. `~/.ssh/config` stays per machine, and is not linked, because `~/.ssh` also holds `known_hosts`. It reads the shared hosts with one line at its top, above any `Host *`, which `install.sh` adds (backing up the file first) if it is missing. `link.sh` leaves it alone, so the Mac Studio does not pick up the laptop's ways in. To add it by hand:

```
Include ~/.config/ssh/config
```

`install.sh` is safe to run again, for instance after a `git pull` on a Mac that is already set up: each step checks whether it is done first, and does only what is missing. It asks before replacing the Dock, Finder, Terminal and Safari settings.

### Things to do before running the install script

- Install Xcode ([here](https://developer.apple.com/download/applications/))
- Install and set up [1Password](https://1password.com/downloads/mac/)

### Apps that aren't installed here
- Copilot
- Day One
- Discord
- Logictech MX Master App
- Parcel
- Lightroom
