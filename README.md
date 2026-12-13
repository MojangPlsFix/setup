# setup

My Linux setup, written so a coding agent can install it on a new machine. It covers the shell today; the rest of my stack will follow.

- **zsh** with autosuggestions, syntax highlighting and an arrow-key completion menu
- **Oh My Posh** prompt in powerlevel10k's Lean style: folder, git status and `❯` on the left; command duration, background jobs and Python venv on the right, only when there is something to show
- **fzf** for fuzzy history, file and folder search, **zoxide** to jump to folders you have used before
- **WSL**: Windows PATH turned off (command lookups and Tab completion get much faster), with VS Code, Docker, `explorer.exe` and friends still callable

Works on current Fedora, Debian/Ubuntu and Arch, including WSL. Pressing Enter takes about 13 ms and a new tab about 80 ms (measured on Fedora in WSL).

## How to set up Setup

Paste this into your coding agent (Claude Code, Codex, …) on the new machine:

```text
Clone https://github.com/MojangPlsFix/setup to ~/projects/setup, read RECIPE.md and do what it says.
```

The agent installs the packages, links the configs from the repo, makes zsh your login shell and tells you what is left for you: on WSL one `wsl --shutdown`, and a Nerd Font if your terminal has none.

No agent at hand? [RECIPE.md](RECIPE.md) is plain shell commands; follow it yourself.

## The prompt

```text
~/projects/setup main ⇣1⇡2 *1 +1 !2 ?1 ❯                     3s
```

| shows | means |
|---|---|
| `⇣1` `⇡2` | commits behind / ahead of the remote |
| `*1` | stashes |
| `+1` `!2` `?1` | staged / unstaged / untracked files |
| `~1`, `merge`, `rebase` | conflicts, an operation in progress |
| `@a3f1340`, `#v1.2` | detached at a commit, at a tag |
| red `❯` | the last command failed |
| `3s` (right) | the last command took 3 s or longer |

Icons in front of the folder and branch need a Nerd Font in your terminal.

## Keys

| key | does |
|---|---|
| Ctrl-R | fuzzy search your history |
| Ctrl-T | insert a file or folder path |
| Alt-C | cd into a subfolder |
| `**` then Tab | fuzzy completion, e.g. `vim **<Tab>` |
| `z <part of a path>` | jump to a folder you have used before |
| `zi` | pick one of those folders with fzf |
| Tab | completion menu, arrow keys to choose |

## Make it yours

- Prompt: `oh-my-posh/theme.omp.json`, see the [Oh My Posh docs](https://ohmyposh.dev/docs/configuration/general)
- Shell: `zsh/.zshrc`
- Settings for one machine only, and secrets: `~/.zshrc.local`. `.zshrc` loads it; it never goes into the repo.

The files in your home folder are symlinks into this repo, so an edit is a change in the repo: run `exec zsh` to try it, then commit and push.

## Layout

```text
RECIPE.md                   steps for the agent
zsh/.zshrc                  linked to ~/.zshrc
oh-my-posh/theme.omp.json   linked to ~/.config/oh-my-posh/theme.omp.json
```

To add a tool to the stack: put its config in a folder named after it, add a numbered section to RECIPE.md (install, link, check), and describe it here under the first list.

## Credits

The prompt follows the Lean style of [powerlevel10k](https://github.com/romkatv/powerlevel10k) (MIT), rebuilt for [Oh My Posh](https://ohmyposh.dev).

## License

[MIT](LICENSE)
