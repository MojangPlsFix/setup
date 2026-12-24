# Recipe

Instructions for a coding agent that sets up a Linux machine from this repo. Humans: see [README.md](README.md).

## How to work

- Do the steps in order. Every step is safe to re-run: check first, change only what is missing, skip what is already done.
- Supported: current Fedora, Debian/Ubuntu and Arch, on hardware, in a VM or in WSL. Anything else: stop and ask the user.
- System changes use `sudo`. If `sudo -n true` fails and you cannot enter a password, give the user the exact commands, wait until they confirm, then continue.
- Before replacing a file the user already has, move it to `<file>.bak-<YYYYMMDD>`, unless it is identical to the repo file or already the right symlink.
- Never put secrets or machine-specific settings into this repo; it is public. They go in `~/.zshrc.local` (`chmod 600`), which `.zshrc` loads.
- Never print the user's tokens or passwords, for example by reading an old `~/.zshrc`: they would end up in your session logs and at your model provider. Step 9 shows how to look at that file without them.
- Do not run `wsl --shutdown` yourself; it ends your own session.
- End with the report from step 13.

## 1. Get the repo

You are probably reading this from the clone already. If not:

```sh
git clone https://github.com/MojangPlsFix/setup.git ~/projects/setup
```

If `git` is missing, install it first with the package manager from step 2. If `~/projects/setup` already exists, run `git -C ~/projects/setup pull --ff-only` instead. Paths below are relative to that folder.

## 2. Packages

| distro | command |
|---|---|
| Fedora | `sudo dnf install -y git openssh-clients zsh zsh-autosuggestions zsh-syntax-highlighting zoxide fzf btop fd-find bat eza ripgrep jq yq lazygit curl unzip gawk libatomic gcc` |
| Debian/Ubuntu | `sudo apt-get update && sudo apt-get install -y git openssh-client zsh zsh-autosuggestions zsh-syntax-highlighting zoxide fzf btop fd-find bat eza ripgrep jq lazygit curl unzip libatomic1 build-essential` |
| Arch | `sudo pacman -S --needed --noconfirm git openssh zsh zsh-autosuggestions zsh-syntax-highlighting zoxide fzf btop fd bat eza ripgrep jq go-yq lazygit curl unzip base-devel` |

nvm needs `awk` and Node.js needs `libatomic.so.1`; minimal Fedora installs (the WSL image too) lack both. Debian/Ubuntu ship an awk already, Arch both. Rust (step 8) links programs with the C compiler: `gcc`, `build-essential` or `base-devel`.

Debian/Ubuntu only:

- Their bat and fd commands are named `batcat` and `fdfind`. `.zshrc` and fzf call `bat` and `fd`, so link them: `sudo ln -sf /usr/bin/batcat /usr/local/bin/bat && sudo ln -sf /usr/bin/fdfind /usr/local/bin/fd`
- Their `yq` package is a different tool, a Python wrapper around jq (so is Arch's `yq`). This setup uses mikefarah's yq: Fedora's `yq`, Arch's `go-yq`. Install it from GitHub; the same command updates it later: `sudo curl -fsSL -o /usr/local/bin/yq "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_$(dpkg --print-architecture)" && sudo chmod +x /usr/local/bin/yq`

Check: `zsh --version`, `zoxide --version`, `ssh -V`, `btop --version`, `fd --version`, `bat --version`, `eza --version`, `rg --version`, `jq --version`, `lazygit --version` and `fzf --zsh >/dev/null` all succeed (`fzf --zsh` needs fzf 0.48 or newer), and `yq --version` mentions `mikefarah`.

## 3. Git and GitHub

### 3a. Git identity

Read `git config --global user.name` and `git config --global user.email`. If either is empty, ask the user for their name and email. Mention that GitHub's private noreply address (on https://github.com/settings/emails) keeps their real email out of public commits. Then:

```sh
git config --global user.name "<name>"
git config --global user.email "<email>"
```

Git has no password setting. Access to GitHub goes through the SSH key from 3b.

### 3b. SSH key

Skip if `~/.ssh/id_ecdsa` exists. Otherwise:

```sh
mkdir -p ~/.ssh && chmod 700 ~/.ssh
ssh-keygen -q -t ecdsa -b 384 -N "" -C "$(git config --global user.email)" -f ~/.ssh/id_ecdsa
```

`-N ""` creates the key without a passphrase, so no prompt blocks you. Say so in the report; the user can add one later with `ssh-keygen -p -f ~/.ssh/id_ecdsa`.

### 3c. Trust GitHub's host key

Skip if `ssh-keygen -F github.com` finds an entry. Otherwise check the key before trusting it:

```sh
ssh-keyscan -t ed25519 github.com 2>/dev/null | ssh-keygen -lf -
```

The fingerprint must be `SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU`, as published at https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints. If it matches, run `ssh-keyscan -t ed25519 github.com >> ~/.ssh/known_hosts`. If it does not, stop and tell the user.

### 3d. Add the key to GitHub

Skip if `ssh -T git@github.com` prints `Hi <user>!`. That command exits with code 1 even when it works; read its output.

Otherwise put the public key on the clipboard and open GitHub's page for new keys:

| where | clipboard | browser |
|---|---|---|
| WSL | `/mnt/c/Windows/System32/clip.exe < ~/.ssh/id_ecdsa.pub` | `/mnt/c/Windows/explorer.exe "https://github.com/settings/ssh/new"` (exits with code 1 even when it works) |
| Wayland desktop | `wl-copy < ~/.ssh/id_ecdsa.pub` | `xdg-open https://github.com/settings/ssh/new` |
| X11 desktop | `xclip -selection clipboard < ~/.ssh/id_ecdsa.pub` | `xdg-open https://github.com/settings/ssh/new` |
| no desktop | print `~/.ssh/id_ecdsa.pub` | print the URL |

Ask the user to paste the key, use `$(uname -n)` as the title, click "Add SSH key" and tell you when that is done. Then check again that `ssh -T git@github.com` prints `Hi <user>!`.

### 3e. Push over SSH

If `ssh -T` greeted `MojangPlsFix`, the owner of this repo, switch the clone to SSH so pushes work:

```sh
git -C ~/projects/setup remote set-url origin git@github.com:MojangPlsFix/setup.git
```

## 4. Oh My Posh

Use the official installer, not a distro package (Fedora's lags behind; Debian, Ubuntu and Arch have none in their main repos):

```sh
curl -s https://ohmyposh.dev/install.sh | bash -s
```

It installs to `~/.local/bin`. Skip this step if `~/.local/bin/oh-my-posh version` already prints a version; `oh-my-posh upgrade` updates it.

## 5. Bun

Skip if `~/.bun/bin/bun --version` works. Otherwise use the official installer. `SHELL=sh` stops it from appending to `~/.zshrc`, which is a symlink into this repo:

```sh
curl -fsSL https://bun.sh/install | SHELL=sh bash
```

Write the zsh completions to `~/.bun/_bun`, which `.zshrc` loads. `bun completions` edits `~/.zshrc` when it finds one, so run it with an empty temporary home folder; it then prints the completions instead:

```sh
t=$(mktemp -d) && HOME=$t SHELL=zsh ~/.bun/bin/bun completions > ~/.bun/_bun; rm -rf "$t"
```

Check: `head -1 ~/.bun/_bun` prints `#compdef bun`. `bun upgrade` updates bun later.

## 6. nvm and Node.js

Skip the install if `~/.nvm/nvm.sh` exists. Otherwise take the latest tag from https://github.com/nvm-sh/nvm/releases/latest (v0.42.0 when this was written). `PROFILE=/dev/null` stops the installer from editing `~/.zshrc`:

```sh
PROFILE=/dev/null bash -c 'curl -so- https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh | bash'
```

If `~/.nvm/versions/node` has no version yet, install the current LTS and make it the default:

```sh
bash -c 'source ~/.nvm/nvm.sh && nvm install --lts && nvm alias default "lts/*"'
```

`.zshrc` does not load nvm at startup: that took 280 ms per new shell on the reference machine. It puts the default Node.js on PATH (0.3 ms) and loads nvm on the first `nvm` command, or on the first command in a folder with an `.nvmrc`.

Check: `bash -c 'source ~/.nvm/nvm.sh && node --version && npm --version'` prints two versions.

## 7. uv

Skip if `~/.local/bin/uv --version` works. Otherwise use the official installer: distro packages lag behind, and `uv self update` only works for this install method. `UV_NO_MODIFY_PATH=1` stops it from editing shell profiles, `~/.zshrc` included:

```sh
curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh
```

It installs `uv` and `uvx` to `~/.local/bin`. `uv self update` re-runs the installer later; it leaves the shell profiles alone because `.zshrc` puts `~/.local/bin` on PATH.

Do not add uv's documented `eval "$(uv generate-shell-completion zsh)"` to `.zshrc`: that cost 34 ms per new shell. `.zshrc` writes the completions for `uv` and `uvx` to `~/.cache/zsh/completions` on the first start and again after each update.

Check: `~/.local/bin/uv --version` and `~/.local/bin/uvx --version` print versions.

## 8. Rust

Skip if `~/.cargo/bin/rustup --version` works. Otherwise use the installer from https://rust-lang.org/tools/install/ with two options: `-y` accepts the defaults (stable toolchain, default profile), and `--no-modify-path` stops it from editing `~/.profile`, `~/.bashrc` and other shell profiles. `.zshrc` puts `~/.cargo/bin` on PATH.

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
```

`rustup update` updates Rust and rustup later. `.zshrc` writes the completions for `rustup` and `cargo` to `~/.cache/zsh/completions`, the same way as for uv.

Check: `~/.cargo/bin/rustc --version` prints a version, and this prints `Hello, world!`, which proves the C linker works:

```sh
d=$(mktemp -d) && (cd "$d" && ~/.cargo/bin/cargo init -q --name hello && ~/.cargo/bin/cargo run -q); rm -rf "$d"
```

## 9. Link the configs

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

Then create `~/.zshrc.local`, the user's own file for environment variables, secrets and other settings for this machine only. The example contains only comments, and an existing file keeps its content:

```sh
[ -e ~/.zshrc.local ] || cp ~/projects/setup/zsh/.zshrc.local.example ~/.zshrc.local
chmod 600 ~/.zshrc.local
```

Check: `stat -c %a ~/.zshrc.local` prints `600`.

Do not ask the user for tokens. Tell them to write tokens into this file themselves.

If the user's previous `~/.zshrc` had things `zsh/.zshrc` does not cover (PATH entries, aliases, environment variables), list it with the values hidden, then append the lines that are still needed by name. Put the names in the report:

```sh
old=~/.zshrc.bak-<YYYYMMDD>
sed -E '/^[[:space:]]*(export[[:space:]]+)?(PATH|path)\+?=/!s/([A-Za-z_][A-Za-z0-9_]*=).*/\1<hidden>/' "$old"
grep -E '^[[:space:]]*(export|alias)[[:space:]]+(NAME1|NAME2)=' "$old" >> ~/.zshrc.local
```

## 10. Login shell

```sh
sudo usermod -s "$(grep -m1 '/zsh$' /etc/shells)" "$(id -un)"
```

Check: `getent passwd "$(id -un)" | cut -d: -f7` ends in `/zsh`.

## 11. WSL only

Skip this step unless `grep -qi microsoft /proc/sys/kernel/osrelease` succeeds.

### 11a. Stop appending the Windows PATH

WSL appends every Windows PATH folder to the Linux PATH, and every lookup there crosses a slow file bridge. On the reference machine, a lookup of a missing command took about 100 ms instead of 0.1 ms, and listing all commands for Tab completion took 28 s instead of 0.05 s.

In `/etc/wsl.conf`, make sure this key is in the `[interop]` section:

```ini
[interop]
appendWindowsPath=false
```

Keep everything else in the file. If an `[interop]` section exists, add the key there instead of adding a second section.

### 11b. Keep Windows tools callable

Before the change takes effect, list the `/mnt/c/...` entries of the current `$PATH`. Link these into `~/.local/bin` when the target exists:

| link | target |
|---|---|
| `code` | `/mnt/c/Program Files/Microsoft VS Code/bin/code`, or for a per-user install `/mnt/c/Users/<windows user>/AppData/Local/Programs/Microsoft VS Code/bin/code` |
| `docker` and `docker.exe` | `/mnt/c/Program Files/Docker/Docker/resources/bin/docker` and `docker.exe` in the same folder; the `docker` wrapper needs `docker.exe` next to it |
| `explorer.exe` | `/mnt/c/Windows/explorer.exe` |
| `clip.exe`, `cmd.exe`, `wsl.exe` | `/mnt/c/Windows/System32/<name>` |
| `powershell.exe` | `/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe` |

Show the user the rest of the old Windows PATH and ask whether any other tool should stay callable; link those the same way.

### 11c. Restart WSL

Tell the user to run `wsl --shutdown` in PowerShell and then open a new terminal. 11a only takes effect after that.

## 12. Font

The prompt uses Nerd Font icons. The font is a setting of the terminal, not of Linux.

- WSL with Windows Terminal: a Nerd Font has to be installed on Windows and set as the font face (`profiles.defaults.font.face`, or the distro's profile) in `/mnt/c/Users/<windows user>/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json`. Check both. If either is missing, tell the user, for example to install JetBrainsMono Nerd Font from https://www.nerdfonts.com/font-downloads and pick it in Windows Terminal under Profiles, Defaults, Appearance.
- Desktop Linux: the terminal emulator needs a Nerd Font. Set it if you can, otherwise tell the user.

## 13. Verify and report

```sh
zsh -n ~/.zshrc
zsh -i -c 'for f in z zi fzf-history-widget _zsh_highlight _zsh_autosuggest_start _bun _uv _rustup nvm; do whence -w $f; done' 2>/dev/null
zsh -i -c 'node --version; bun --version; uv --version; rustc --version' 2>/dev/null
~/.local/bin/oh-my-posh print primary --plain --shell zsh --config ~/.config/oh-my-posh/theme.omp.json
git config --global user.name; git config --global user.email
ssh -T git@github.com
```

Expected: the first prints nothing; the second prints nine lines ending in `: function`; the third prints the Node.js, bun, uv and Rust versions; the fourth prints a prompt line ending in `❯`; the fifth prints the name and email; the last prints `Hi <user>!`. Without a terminal, `zsh -i` warns `can't change option: zle`; that is why its stderr is discarded.

Report to the user:

- what you installed, linked, backed up, or moved to `~/.zshrc.local`
- whether you created an SSH key (it has no passphrase) and added it to GitHub
- the Node.js, bun, uv and Rust versions you installed
- what you skipped or what failed, with the error
- what is left for them: open a new terminal (or run `exec zsh`); on WSL, `wsl --shutdown`; a Nerd Font if one is missing
