# config

Terminal and CLI setup for macOS, Ubuntu and Windows. To leave out programs
you don't want, see [Leaving out programs](#leaving-out-programs). To update
everything later, see [How to update](#how-to-update).

## macOS

Requires [Homebrew](https://brew.sh).

```sh
git clone https://github.com/BlackSaphir/config.git
cd config
brew bundle --file=Brewfile
```

This also installs **iTerm2**, **Bitwarden**, **Obsidian**, **Firefox** and **Hack Nerd Font**, which provides the icons used by `lsd`.

If iTerm2 "already exists", see
[TROUBLESHOOTING.md](TROUBLESHOOTING.md#brew-bundle-iterm2-already-exists).

### Claude Code skills

The [rpi skills](https://github.com/maibornwolff/acf-research-plan-implement-skills)
(`rpi-research`, `rpi-plan`, `rpi-implement`) add a research → plan → implement
workflow to Claude Code. Install them for your user:

```sh
npx skills add maibornwolff/acf-research-plan-implement-skills -g -a claude-code -s '*' -y
```

### macOS settings

[`macos/defaults.sh`](macos/defaults.sh) changes two things:

- **Screenshots:** **⌘⇧4** copies the selected area to the clipboard instead of
  saving a file to the desktop.
- **Dock:** the "suggested and recent apps" section is turned off, so the Dock
  shows only pinned and running apps.

Run it from the `config` folder; it's safe to run again:

```sh
bash macos/defaults.sh
```

Check the result in System Settings → Keyboard → Keyboard Shortcuts →
**Screenshots**. If the shortcut doesn't change right away, log out and back in.
The Dock setting is under System Settings → Desktop & Dock → **Show suggested
and recent apps in Dock**.

### Wallpaper

The "Fuji" dynamic wallpaper (changes with the time of day) comes from
[dynamicwallpaper.club](https://dynamicwallpaper.club/wallpaper/gpf7f97jk3b).
Homebrew can't install it, so download it and set it as the desktop picture:

```sh
mkdir -p ~/Pictures/Wallpapers
curl -fsSL -o ~/Pictures/Wallpapers/Fuji.heic \
  https://cdn.dynamicwallpaper.club/wallpapers/gpf7f97jk3b/Fuji.heic
osascript -e 'tell application "System Events" to tell every desktop to set picture to POSIX file "'"$HOME"'/Pictures/Wallpapers/Fuji.heic"'
```

If it shows as a still image, pick it in System Settings → Wallpaper under
**Added Wallpapers** and set it to **Dynamic**.

### iTerm2 profile

`iterm2/profile.json` is an iTerm2
[Dynamic Profile](https://iterm2.com/documentation-dynamic-profiles.html) named
**config**. It sets colours, Hack Nerd Font 12, an 80×40 window and so on.
Link it into iTerm2's dynamic profiles folder. Run this **inside the `config`
folder**: the link points to `$PWD`, the current folder, and the first line
stops if `iterm2/profile.json` isn't there.

```sh
test -f iterm2/profile.json || { echo 'Run this inside the config folder'; false; } &&
mkdir -p ~/Library/Application\ Support/iTerm2/DynamicProfiles &&
ln -sf "$PWD/iterm2/profile.json" ~/Library/Application\ Support/iTerm2/DynamicProfiles/config.json
```

The link points into the repo, so don't move or delete the `config` folder
afterwards.

iTerm2 loads it immediately. To make it the default, go to Settings → Profiles,
select **config**, then choose **Other Actions… → Set as Default**.

**Double-tap Control** opens a hotkey window. This needs the **Accessibility**
permission for iTerm2 (System Settings → Privacy & Security → Accessibility),
then a restart of iTerm2. If it doesn't work, see
[TROUBLESHOOTING.md](TROUBLESHOOTING.md#double-tap-control-doesnt-open-the-iterm2-hotkey-window).

Changes you make in the iTerm2 settings UI are not written back to this file.
To update the repo, edit `iterm2/profile.json` directly. Because it's a symlink,
iTerm2 picks up the edits right away.

### Starship prompt

`starship/starship.toml` is the prompt config (based on the `gruvbox-rainbow`
preset). Link it into place:

```sh
mkdir -p ~/.config
ln -sf "$PWD/starship/starship.toml" ~/.config/starship.toml
```

The next prompt picks it up; no restart needed.

### yazi theme

`yazi/theme.toml` shows folders in a light blue instead of the terminal's dark
ANSI blue. Link it into yazi's config folder:

```sh
mkdir -p ~/.config/yazi
ln -sf "$PWD/yazi/theme.toml" ~/.config/yazi/theme.toml
```

### Terminal.app (if not using iTerm2)

Settings → Profiles → (your profile) → Text → Font → Change… → `Hack Nerd Font`.

### Configure zsh

Add to `~/.zshrc`:

```zsh
# mise (tool version manager)
eval "$(mise activate zsh)"

# Autosuggestions
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Prompt
eval "$(starship init zsh)"

# zoxide: `z <part of path>` jumps to a folder, `zi` opens an interactive picker
eval "$(zoxide init zsh)"

# yazi: start with `y`; when you quit with `q`, the shell changes to the
# folder you were in (`Q` quits without changing folder)
function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
  rm -f -- "$tmp"
}

# Aliases
alias ls='lsd'
alias l='lsd -l'
alias la='lsd -a'
alias lsa='lsd -a'
alias lla='lsd -la'
alias lt='lsd --tree'
alias cat='bat -pp'

# Syntax highlighting (must be sourced last)
source $(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
```

Then reload the shell with `exec zsh`.

## Ubuntu

Uses [Homebrew on Linux](https://docs.brew.sh/Homebrew-on-Linux) and the same
`Brewfile`, so the tools and versions match macOS. The terminal is Ubuntu's
default one: **Ptyxis** from 25.10 on, **GNOME Terminal** before that.

### Quick install

As your normal user (not root), in the Ubuntu desktop:

```sh
curl -fsSL https://raw.githubusercontent.com/BlackSaphir/config/main/install.sh | bash
```

[`install.sh`](install.sh):

- clones this repo to `~/config` (change it with `CONFIG_DIR=...`)
- installs Homebrew and everything in the `Brewfile`
- installs Claude Code, Tailscale and, if you want it, Docker Engine with their
  official installers
- installs the Bitwarden and Obsidian desktop apps with `snap`, and Firefox if
  it's missing
- installs the Claude Code rpi skills (`rpi-research`, `rpi-plan`,
  `rpi-implement`) with `npx skills`
- installs Hack Nerd Font to `~/.local/share/fonts`
- sets the font in Ptyxis or GNOME Terminal
- symlinks the Starship and yazi configs
- writes a block to `~/.zshrc` and makes zsh your login shell

It asks for your sudo password once. Like `install.ps1`, it skips what's already
done and backs up every file it changes. Log out and back in afterwards.

### Manual install

```sh
sudo apt install -y build-essential procps curl file git zsh unzip fontconfig
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

git clone https://github.com/BlackSaphir/config.git ~/config
cd ~/config
brew bundle --file=Brewfile
curl -fsSL https://claude.ai/install.sh | bash        # Claude Code
npx skills add maibornwolff/acf-research-plan-implement-skills -g -a claude-code -s '*' -y   # Claude Code skills
curl -fsSL https://tailscale.com/install.sh | sh      # Tailscale
sudo snap install bitwarden                           # Bitwarden
sudo snap install obsidian --classic                  # Obsidian
sudo snap install firefox                             # Firefox (if missing)
```

The `Brewfile` skips the macOS-only entries (casks, colima, mole) on Linux. For
Docker, install [Docker Engine](https://docs.docker.com/engine/install/ubuntu/).

Font: download `Hack.zip` from
<https://github.com/ryanoasis/nerd-fonts/releases/latest>, extract the
`HackNerdFont-*.ttf` files to `~/.local/share/fonts` and run `fc-cache -f`. Then
set it in the terminal, either in its settings or with:

```sh
# Ptyxis (Ubuntu 25.10 and later)
gsettings set org.gnome.Ptyxis use-system-font false
gsettings set org.gnome.Ptyxis font-name 'Hack Nerd Font 12'
```

Link the Starship and yazi configs as in the macOS section.

The zsh config goes in `~/.zshrc`. Use the one from the macOS section, and add
these lines at the very top (macOS sets history up in
`/etc/zshrc`; Ubuntu doesn't). These are zsh commands: don't type them into
bash or put them in `~/.bashrc`, where they fail with
`Command 'setopt' not found`.

```zsh
# Top of ~/.zshrc
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
export PATH="$HOME/.local/bin:$PATH"
HISTFILE=~/.zsh_history HISTSIZE=10000 SAVEHIST=10000
setopt share_history
autoload -Uz compinit && compinit
```

Make zsh your shell with `chsh -s "$(command -v zsh)"`, then log out and back in.

## Windows (Windows Terminal)

### Quick install

In a **normal (non-admin)** PowerShell window (the built-in Windows PowerShell
is fine):

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
irm https://raw.githubusercontent.com/BlackSaphir/config/main/install.ps1 | iex
```

[`install.ps1`](install.ps1) does steps 1–5 below: installs all tools, the font
and the PowerShell modules, sets up Windows Terminal, copies the Starship and
yazi configs, applies the Flow Launcher settings and writes the PowerShell
profile. It asks whether to install
Docker Desktop. It skips what's already done, so you can run it again, and
backs up every file it changes (`*.bak-<timestamp>`).

If Windows Terminal has never been opened, open it once and run the script
again so it can set the font and default profile.

### Manual install

Run everything in a **normal (non-admin)** PowerShell 7 window, and reopen the
terminal after each step so `PATH` updates. If something fails, see
[TROUBLESHOOTING.md](TROUBLESHOOTING.md#windows).

#### 1. PowerShell 7 and script policy

```powershell
winget install Microsoft.PowerShell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

In Windows Terminal: **Settings → Startup → Default profile → PowerShell** (black
icon, not "Windows PowerShell").

#### 2. Let winget extract zips with `tar`

Run `winget settings` and save:

```json
{
  "$schema": "https://aka.ms/winget-settings.schema.json",
  "installBehavior": { "archiveExtractionMethod": "tar" }
}
```

Without this, zip-based tools fail on some PCs
([details](TROUBLESHOOTING.md#zip-packages-fail-with-failed-to-extract-archive)).

#### 3. Install the tools

```powershell
winget install Git.Git GitHub.cli OpenJS.NodeJS.LTS Gitleaks.Gitleaks Starship.Starship Tailscale.Tailscale Docker.DockerDesktop Amazon.AWSCLI Bitwarden.Bitwarden Flow-Launcher.Flow-Launcher VideoLAN.VLC 7zip.7zip Obsidian.Obsidian Mozilla.Firefox
winget install eza-community.eza lsd-rs.lsd sharkdp.bat junegunn.fzf jdx.mise ajeetdsouza.zoxide sxyazi.yazi sharkdp.fd BurntSushi.ripgrep.MSVC JesseDuffield.lazygit GoLang.Go Kubernetes.kind Kubernetes.kubectl

[Environment]::SetEnvironmentVariable("YAZI_FILE_ONE", "C:\Program Files\Git\usr\bin\file.exe", "User")
```

Docker Desktop provides docker, buildx and compose (replaces colima). Git for
Windows includes git-lfs, the `file.exe` yazi needs and `nano`.

In a new terminal:

```powershell
npm install -g agent-browser
irm https://claude.ai/install.ps1 | iex                # Claude Code
npx skills add maibornwolff/acf-research-plan-implement-skills -g -a claude-code -s '*' -y   # Claude Code skills
irm https://releases.herdr.dev/app/install.ps1 | iex   # herdr (x86_64 only)
irm https://raw.githubusercontent.com/tw93/Mole/windows/quick-install.ps1 | iex   # Mole
```

Apply the Starship prompt and yazi theme (inside the cloned `config` folder):

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config", "$env:APPDATA\yazi\config" | Out-Null
Copy-Item .\starship\starship.toml "$env:USERPROFILE\.config\starship.toml"
Copy-Item .\yazi\theme.toml "$env:APPDATA\yazi\config\theme.toml"
```

Apply the Flow Launcher settings: quit Flow Launcher first (right-click the tray
icon → **Exit**), because it saves its own settings when it exits.

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\FlowLauncher\Settings" | Out-Null
Copy-Item .\flowlauncher\Settings.json "$env:APPDATA\FlowLauncher\Settings\Settings.json"
```

The settings open Flow Launcher with the **left Windows key** instead of the
Start menu, use the dark *Circle System* theme and start it with Windows.
`install.ps1` merges them into existing settings; copying by hand replaces them.

#### 4. Nerd Font

Download `Hack.zip` from
<https://github.com/ryanoasis/nerd-fonts/releases/latest>, extract it, select the
`HackNerdFont-*.ttf` files, right-click → **Install**. Then in Windows Terminal:
**Settings → Profiles → Defaults → Appearance → Font face → `Hack Nerd Font`**.

#### 5. PowerShell profile

```powershell
Install-Module PSFzf, Terminal-Icons -Scope CurrentUser
New-Item -Path $PROFILE -ItemType File -Force   # only if it doesn't exist yet
notepad $PROFILE
```

Add:

```powershell
# Autosuggestions from history; syntax highlighting is built into PSReadLine
Set-PSReadLineOption -PredictionSource History -PredictionViewStyle InlineView
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

# fzf: Ctrl+T file search, Ctrl+R history search
Import-Module PSFzf
Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'

Import-Module Terminal-Icons
mise activate pwsh | Out-String | Invoke-Expression
Invoke-Expression (&starship init powershell)
Invoke-Expression (& { (zoxide init powershell | Out-String) })   # z, zi

# yazi: start with `y`; `q` quits and changes to the folder you were in
function y {
    $tmp = (New-TemporaryFile).FullName
    yazi $args --cwd-file="$tmp"
    $cwd = Get-Content -Path $tmp -Encoding UTF8
    if (-not [String]::IsNullOrEmpty($cwd) -and $cwd -ne $PWD.Path) {
        Set-Location -LiteralPath (Resolve-Path -LiteralPath $cwd).Path
    }
    Remove-Item -Path $tmp
}

# Aliases (same as macOS)
Remove-Item Alias:ls, Alias:cat -Force -ErrorAction SilentlyContinue
function ls  { lsd @args }
function l   { lsd -l @args }
function la  { lsd -a @args }
function lsa { lsd -a @args }
function lla { lsd -la @args }
function lt  { lsd --tree @args }
function cat { bat -pp @args }

# nano from Git for Windows
function nano { & "$env:ProgramFiles\Git\usr\bin\nano.exe" @args }
```

Reload with `. $PROFILE`. To check every tool, see
[Check everything](TROUBLESHOOTING.md#check-everything).

### Not available on Windows

| macOS tool | Windows alternative |
|---|---|
| colima | Docker Desktop |
| zsh-autosuggestions / zsh-syntax-highlighting | PSReadLine (step 5), or zsh inside WSL |

## How to update

Claude Code updates itself on every OS. If you installed tools with mise, update
them with `mise upgrade`.

### macOS

```sh
brew update && brew upgrade --greedy     # everything from the Brewfile
npx skills update -g                     # Claude Code skills
```

Plain `brew upgrade` skips apps that update themselves (iTerm2, Bitwarden, …);
`--greedy` includes them.

### Ubuntu

```sh
brew update && brew upgrade              # everything from the Brewfile
sudo apt update && sudo apt upgrade      # system packages, Docker Engine, Tailscale
sudo snap refresh                        # Bitwarden, Obsidian, Firefox
npx skills update -g                     # Claude Code skills
```

Docker Engine and Tailscale come from their own apt sources, so `apt upgrade`
updates them. Snap also updates Bitwarden, Obsidian and Firefox by itself in the background.

### Windows

```powershell
winget upgrade --all                     # everything installed with winget
npm update -g agent-browser              # agent-browser
Update-Module PSFzf, Terminal-Icons      # PowerShell modules
npx skills update -g                     # Claude Code skills
```

`winget upgrade --all` updates every program winget knows on the PC, not only
the ones from this setup. Run `winget upgrade` first to see the list. herdr has
no package manager: run its install script again to update it. Mole updates
itself with `mo update`. If you use Scoop, also run `scoop update *`.

## Leaving out programs

Each OS takes a list of programs to skip. Names are separated by spaces.
Programs that are already installed stay installed.

### macOS

`brew bundle` reads two variables: one for formulae and one for casks. Use the
names from the `Brewfile`:

```sh
HOMEBREW_BUNDLE_BREW_SKIP="mole colima" HOMEBREW_BUNDLE_CASK_SKIP="iterm2" brew bundle --file=Brewfile
```

If you leave out `lsd`, `bat`, `starship`, `zoxide` or `mise`, also leave out
their lines in `~/.zshrc`.

### Ubuntu

Put `CONFIG_SKIP` in front of `bash`:

```sh
curl -fsSL https://raw.githubusercontent.com/BlackSaphir/config/main/install.sh | CONFIG_SKIP="yazi herdr tailscale" bash
```

Names: the formulae in the `Brewfile` (for example `ripgrep`, not `rg`), plus
`bitwarden`, `obsidian`, `firefox`, `claude`, `docker`, `rpi` (the Claude Code skills) and `tailscale`. The `~/.zshrc` block only sets up what is
installed. For the manual install, use `HOMEBREW_BUNDLE_BREW_SKIP` as on macOS.

### Windows

Set `CONFIG_SKIP` in the same window before running the script:

```powershell
$env:CONFIG_SKIP = 'yazi herdr Tailscale'
irm https://raw.githubusercontent.com/BlackSaphir/config/main/install.ps1 | iex
```

Names: a winget ID (`GitHub.cli`) or one part of it (`yazi`, `ripgrep`,
`Tailscale`, `DockerDesktop`, `Bitwarden`, `Flow-Launcher`, `VLC`, `7zip`, `Obsidian`, `Firefox`), plus `agent-browser`, `claude`, `herdr`, `mole` and `rpi` (the Claude Code skills). Case
doesn't matter. The PowerShell profile only sets up what is installed. The
variable lasts until you close the window, or remove it with
`Remove-Item Env:CONFIG_SKIP`.

For the manual install, leave the IDs out of the `winget install` commands.
