# macOS

## Setup

1. Clone dotfiles:

   ```sh
   git clone https://github.com/curbol/.dotfiles.git ~/code/.dotfiles
   ```

2. Run install (installs Homebrew if missing):

   ```sh
   ~/code/.dotfiles/install.sh
   ```

## SSH

Generate ssh key:

```sh
ssh-keygen -t ed25519 -C "curtis.bollinger@gmail.com"
```

Add ssh private key to ssh agent:

```sh
ssh-add ~/.ssh/id_ed25519
```

Copy ssh public key to clipboard:

```sh
pbcopy < ~/.ssh/id_ed25519.pub
```

Add the copied ssh key in GitHub under Settings > SSH and GPG keys.

Test connection:

```sh
ssh -T git@github.com
```

## GPG

### GPG Config

```sh
mkdir ~/.gnupg
chmod 700 ~/.gnupg
```

```sh
cat <<EOL >> ~/.gnupg/gpg-agent.conf
default-cache-ttl 600
max-cache-ttl 7200
pinentry-program /opt/homebrew/bin/pinentry-mac
# Use below instead for intel mac
# pinentry-program /usr/local/bin/pinentry-mac
EOL
```

```sh
cat <<EOL >> ~/.gnupg/gpg.conf
use-agent
EOL
```

```sh
chmod 600 ~/.gnupg/gpg-agent.conf ~/.gnupg/gpg.conf
```

Reload the gpg-agent:

```sh
gpgconf --kill gpg-agent && \
gpgconf --launch gpg-agent
```

### Generate and Save GPG Key

```sh
gpg --full-generate-key
```

Choose defaults.

```sh
gpg --list-secret-keys --keyid-format LONG
```

Copy the GPG key ID from the output (looks like `pub ed25519/XXXXXXXXXXXXXXXX`).

Add it to `~/.config/zsh/.zshrc.local`:

```sh
export GIT_SIGNING_KEY_ID=XXXXXXXXXXXXXXXX
```

Print the public key:

```sh
gpg --armor --export XXXXXXXXXXXXXXXX
```

Add the public key to GitHub under Settings > SSH and GPG keys.

## Always-On Mac (Remote Workhorse)

For a Mac that stays on and is used from another Mac over Orca, SSH, Screen Sharing and Sunshine.

### Power

```sh
sudo pmset -a sleep 0 disksleep 0 displaysleep 0 womp 1 autorestart 1
```

| Setting | Effect |
|---|---|
| `sleep 0` | The system never sleeps |
| `displaysleep 0` | The display never sleeps |
| `womp 1` | Wake for network access |
| `autorestart 1` | Start up again after a power failure |

With FileVault on, a restart stops at the FileVault login screen until someone types the password at the Mac, so remote access is down after a power failure. For a planned restart from a remote session, use `sudo fdesetup authrestart`, which skips that screen once.

### Sharing

In System Settings > General > Sharing, turn on:

- Remote Login, for `ssh curtis@<host>.local`
- Screen Sharing, for the Screen Sharing app on the other Mac (`vnc://<host>.local`)

### Sunshine

Streams the desktop to Moonlight on the other Mac.

1. Install [Sunshine-macOS-arm64.dmg](https://github.com/LizardByte/Sunshine/releases/latest/download/Sunshine-macOS-arm64.dmg) and open Sunshine.
1. In System Settings > Privacy & Security, allow Sunshine under Screen & System Audio Recording, and under Accessibility for mouse and keyboard control. macOS 27.3 calls Accessibility "System & App Protection Override".
1. Quit and reopen Sunshine, then create a login at `https://localhost:47990`.
1. Start Sunshine at login:

   ```sh
   osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/Sunshine.app", hidden:false}'
   ```

1. In Moonlight, select the Mac and enter the PIN it shows on the PIN page of Sunshine's web UI.

With no display attached, macOS provides a virtual display whose only mode is 1920x1080. To stream at 4K, create a larger one with [SimpleDisplay](https://github.com/SamuelRioTz/SimpleDisplay/releases/latest), which restores it each time the app starts:

```sh
open 'simpledisplay://create?width=3840&height=2160&name=Sunshine4K&refresh=60'
osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/SimpleDisplay.app", hidden:false}'
```

Set Moonlight's resolution to 4K to match.

If windows jump or are the wrong size after a display change, quit and reopen AeroSpace. It keeps the old screen size when one display replaces another ([AeroSpace#2405](https://github.com/nikitabobko/AeroSpace/pull/2405)).

### Orca

1. On the always-on Mac, open Orca > Settings > Remote Orca Servers, click **Share** beside **Share this computer**, choose **Another device**, pick the Tailscale address (`100.x.y.z`, or the LAN address until Tailscale is set up), and copy the access link.
1. On the other Mac, add the server from that link in the same settings page.

Sign in to Claude Code, `gh`, `tsh` and other CLIs on the always-on Mac; logins on the other Mac don't carry over.
