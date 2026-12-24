# setup

This repository contains my Linux setup. A coding agent can install this setup on a new machine.

At this time, the setup contains the shell. Later, it will also contain the other parts of my stack.

## Contents

- zsh, with a completion menu and two plugins: zsh-autosuggestions and zsh-syntax-highlighting
- An Oh My Posh prompt in the Lean style of powerlevel10k
- fzf, to find commands in your history, files and folders
- zoxide, to go to folders that you used before
- btop, to monitor the CPU, the GPU, the memory, the disks, the network and the processes
- fd, to find files. fzf uses fd, thus fzf does not show the files that `.gitignore` lists.
- ripgrep (`rg`), to find text in files
- bat, to show files with syntax colors. fzf uses bat to show a preview of a file.
- eza, to list files with icons and the Git status. The `ls` command uses eza.
- jq and yq, to read and change JSON and YAML data
- lazygit, a terminal interface for Git
- A Git configuration and an SSH key for GitHub
- bun, the JavaScript runtime and package manager
- nvm, with the LTS version of Node.js
- uv, the Python package and project manager
- Rust, with rustup and cargo

nvm does not load when the shell starts, because this takes approximately 280 ms. The default Node.js version is available immediately. nvm loads when you type `nvm`, or when you type a command in a folder with an `.nvmrc` file.

On WSL, the setup also removes the Windows folders from PATH. Thus, command searches and Tab completion become much faster. VS Code, Docker, explorer.exe and some other Windows tools continue to operate.

Use a new version of Fedora, Debian, Ubuntu or Arch. The setup also operates in WSL. The tests used Fedora 45 in WSL, and container images of Fedora 45, Debian 13, Ubuntu 26.04 and Arch.

On Fedora in WSL, the prompt shows again approximately 13 ms after you push Enter. A new terminal tab shows the prompt after approximately 80 ms.

## How to set up Setup

Do these steps on the new machine:

1. Open your coding agent, for example Claude Code or Codex.
2. Copy this text into the agent:

   ```text
   Clone https://github.com/MojangPlsFix/setup to ~/projects/setup. Read RECIPE.md and do the steps.
   ```

3. When the agent asks, give it your name and your e-mail address for Git.
4. When the agent opens the GitHub page, paste the SSH key into the Key field.
5. Type the name of the machine into the Title field.
6. Click Add SSH key.
7. Tell the agent that the key is on GitHub.
8. On WSL, when the agent tells you, open PowerShell.
9. Type `wsl --shutdown` and push Enter.
10. Open a new terminal.

The agent does these tasks:

- It installs the packages, bun, nvm, Node.js, uv and Rust.
- It sets your Git name and e-mail address.
- It makes an SSH key and opens the GitHub page for this key.
- It links the configuration files from this repository to your home folder.
- It makes `~/.zshrc.local`, a file for your environment variables. This file contains only examples.
- It sets zsh as your login shell.
- On WSL, it removes the Windows folders from PATH.
- At the end, it tells you the results and the tasks that you must do.

NOTE: If you do not have an agent, do the steps in [RECIPE.md](RECIPE.md) yourself. All steps have shell commands.

## The prompt

```text
~/projects/setup main ⇣1⇡2 *1 +1 !2 ?1 ❯                     3s
```

| Symbol | Description |
|---|---|
| `⇣1` | The remote branch has 1 commit that your branch does not have. |
| `⇡2` | Your branch has 2 commits that the remote branch does not have. |
| `*1` | You have 1 stash. |
| `+1` | Git has 1 staged file for the next commit. |
| `!2` | 2 files have changes that you did not stage. |
| `?1` | Git does not track 1 file. |
| `~1` | 1 file has a merge conflict. |
| `merge`, `rebase` | A merge or a rebase is in progress. |
| `@a3f1340` | HEAD points to this commit, not to a branch. |
| `#v1.2` | HEAD points to this tag. |
| red `❯` | The last command failed. |
| `3s` on the right | The last command used 3 seconds or more. |

NOTE: The icons in front of the folder and the branch show only if your terminal uses a Nerd Font.

## Keys

| Key | Result |
|---|---|
| Ctrl-R | Find a command in your history. |
| Ctrl-T | Put the path of a file or a folder at the cursor. A preview of the file shows on the right. |
| Alt-C | Go into a subfolder. A preview of the folder shows on the right. |
| `**`, then Tab | Find a file for the command that you type, for example `vim **<Tab>`. |
| `z` and a part of a path | Go to a folder that you used before. |
| `zi` | Select a folder that you used before from a list. |
| Tab | Show the completion menu. Use the arrow keys to select an item. |
| Shift-Tab | Go back one item in the completion menu. |
| Up, Down | Find the previous or next command that starts with the text that you typed. |
| Ctrl-Left, Ctrl-Right | Go one word to the left or to the right. |
| Ctrl-Delete | Delete the next word. |
| Ctrl-X, then Ctrl-E | Edit the command in your text editor. |
| Alt-M | Copy the previous word. |
| Alt-L | Show the files in the folder. Your text stays on the command line. |

NOTE: In a Git repository, Ctrl-T, Alt-C and `**` do not show the files that `.gitignore` lists, for example `dist/`.

## Short commands

| Command | Result |
|---|---|
| `ls` | Show the files with icons. |
| `ll` | Show the files with details and the Git status. |
| `l`, `la`, `lsa` | Show all files with details. This includes the hidden files. |

## Change the setup

The files in your home folder are links to the files in this repository. When you change these files, you change the repository.

To change the setup, do these steps:

1. Change the file in the repository:
   - The prompt: `oh-my-posh/theme.omp.json`. Refer to the [Oh My Posh documentation](https://ohmyposh.dev/docs/configuration/general).
   - The shell: `zsh/.zshrc`.
2. Type `exec zsh` to load the changes.
3. Commit the changes.
4. Push the changes to GitHub.

CAUTION: Do not put passwords, tokens or settings for only one machine in this repository. The repository is public. Put these items in `~/.zshrc.local`. The `.zshrc` file loads this file, but the repository does not contain it.

## Layout

```text
RECIPE.md                   steps for the agent
zsh/.zshrc                  linked to ~/.zshrc
zsh/.zshrc.local.example    copied to ~/.zshrc.local
oh-my-posh/theme.omp.json   linked to ~/.config/oh-my-posh/theme.omp.json
```

To add a tool to the stack, do these steps:

1. Make a folder with the name of the tool.
2. Put the configuration files of the tool into this folder.
3. Add a numbered section to RECIPE.md.
4. In this section, write the install commands, the links and the checks.
5. Add the tool to the list in "Contents".
6. Write all text in this README in ASD-STE100 Simplified Technical English.

## Credits

The prompt uses the design of the Lean style of [powerlevel10k](https://github.com/romkatv/powerlevel10k) (MIT license). The prompt engine is [Oh My Posh](https://ohmyposh.dev).

## License

[MIT](LICENSE)
