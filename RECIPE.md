# Recipe

Instructions for a coding agent that sets up a Linux machine from this repo. Humans: see [README.md](README.md).

## How to work

- Do the steps in order. Every step is safe to re-run: check first, change only what is missing, skip what is already done.
- Supported: current Fedora, Debian/Ubuntu and Arch, on hardware, in a VM or in WSL. Anything else: stop and ask the user.
- System changes use `sudo`. If `sudo -n true` fails and you cannot enter a password, give the user the exact commands, wait until they confirm, then continue.
- Before replacing a file the user already has, move it to `<file>.bak-<YYYYMMDD>`, unless it is identical to the repo file or already the right symlink.
- Never put secrets or machine-specific settings into this repo. They go in `~/.zshrc.local` (`chmod 600`), which `.zshrc` loads.
- Do not run `wsl --shutdown` yourself; it ends your own session.
- End with the report from step 8.

## 1. Get the repo

```sh
git clone https://github.com/MojangPlsFix/setup.git ~/projects/setup
```

If `~/projects/setup` already exists, run `git -C ~/projects/setup pull --ff-only` instead. Paths below are relative to that folder.

## 2. Packages

| distro | command |
|---|---|
| Fedora | `sudo dnf install -y git zsh zsh-autosuggestions zsh-syntax-highlighting zoxide fzf curl unzip` |
| Debian/Ubuntu | `sudo apt-get update && sudo apt-get install -y git zsh zsh-autosuggestions zsh-syntax-highlighting zoxide fzf curl unzip` |
| Arch | `sudo pacman -S --needed --noconfirm git zsh zsh-autosuggestions zsh-syntax-highlighting zoxide fzf curl unzip` |

Check: `zsh --version`, `zoxide --version` and `fzf --zsh >/dev/null` all succeed (`fzf --zsh` needs fzf 0.48 or newer).

## 3. Oh My Posh

Use the official installer, not a distro package (Fedora's lags behind; Debian, Ubuntu and Arch have none in their main repos):

```sh
curl -s https://ohmyposh.dev/install.sh | bash -s
```

It installs to `~/.local/bin`. Skip this step if `~/.local/bin/oh-my-posh version` already prints a version; `oh-my-posh upgrade` updates it.

## 4. Link the configs

| repo file | link |
|---|---|
| `zsh/.zshrc` | `~/.zshrc` |
| `oh-my-posh/theme.omp.json` | `~/.config/oh-my-posh/theme.omp.json` |

Apply the backup rule, then:

```sh
mkdir -p ~/.config/oh-my-posh
ln -sfn ~/projects/setup/zsh/.zshrc ~/.zshrc
ln -sfn ~/projects/setup/oh-my-posh/theme.omp.json ~/.config/oh-my-posh/theme.omp.json
```

If the user's previous `~/.zshrc` had things `zsh/.zshrc` does not cover (PATH entries, aliases, environment variables, tokens), copy them into `~/.zshrc.local`, `chmod 600` it, and list what you moved in the report.

## 5. Login shell

```sh
sudo usermod -s "$(grep -m1 '/zsh$' /etc/shells)" "$(id -un)"
```

Check: `getent passwd "$(id -un)" | cut -d: -f7` ends in `/zsh`.

## 6. WSL only

Skip this step unless `grep -qi microsoft /proc/sys/kernel/osrelease` succeeds.

### 6a. Stop appending the Windows PATH

WSL appends every Windows PATH folder to the Linux PATH, and every lookup there crosses a slow file bridge. On the reference machine, a lookup of a missing command took about 100 ms instead of 0.1 ms, and listing all commands for Tab completion took 28 s instead of 0.05 s.

In `/etc/wsl.conf`, make sure this key is in the `[interop]` section:

```ini
[interop]
appendWindowsPath=false
```

Keep everything else in the file. If an `[interop]` section exists, add the key there instead of adding a second section.

### 6b. Keep Windows tools callable

Before the change takes effect, list the `/mnt/c/...` entries of the current `$PATH`. Link these into `~/.local/bin` when the target exists:

| link | target |
|---|---|
| `code` | `/mnt/c/Program Files/Microsoft VS Code/bin/code`, or for a per-user install `/mnt/c/Users/<windows user>/AppData/Local/Programs/Microsoft VS Code/bin/code` |
| `docker` and `docker.exe` | `/mnt/c/Program Files/Docker/Docker/resources/bin/docker` and `docker.exe` in the same folder; the `docker` wrapper needs `docker.exe` next to it |
| `explorer.exe` | `/mnt/c/Windows/explorer.exe` |
| `clip.exe`, `cmd.exe`, `wsl.exe` | `/mnt/c/Windows/System32/<name>` |
| `powershell.exe` | `/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe` |

Show the user the rest of the old Windows PATH and ask whether any other tool should stay callable; link those the same way.

### 6c. Restart WSL

Tell the user to run `wsl --shutdown` in PowerShell and then open a new terminal. 6a only takes effect after that.

## 7. Font

The prompt uses Nerd Font icons. The font is a setting of the terminal, not of Linux.

- WSL with Windows Terminal: a Nerd Font has to be installed on Windows and set as the font face (`profiles.defaults.font.face`, or the distro's profile) in `/mnt/c/Users/<windows user>/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`. Check both. If either is missing, tell the user, for example to install JetBrainsMono Nerd Font from https://www.nerdfonts.com/font-downloads and pick it in Windows Terminal under Profiles, Defaults, Appearance.
- Desktop Linux: the terminal emulator needs a Nerd Font. Set it if you can, otherwise tell the user.

## 8. Verify and report

```sh
zsh -n ~/.zshrc
zsh -i -c 'for f in z zi fzf-history-widget _zsh_highlight _zsh_autosuggest_start; do whence -w $f; done' 2>/dev/null
oh-my-posh print primary --plain --shell zsh --config ~/.config/oh-my-posh/theme.omp.json
```

Expected: the first prints nothing; the second prints five lines ending in `: function`; the third prints a prompt line ending in `❯`. Without a terminal, `zsh -i` warns `can't change option: zle`; that is why its stderr is discarded.

Report to the user:

- what you installed, linked, backed up, or moved to `~/.zshrc.local`
- what you skipped or what failed, with the error
- what is left for them: open a new terminal (or run `exec zsh`); on WSL, `wsl --shutdown`; a Nerd Font if one is missing
