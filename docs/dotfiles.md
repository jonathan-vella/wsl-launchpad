# Optional dotfiles

The starter configuration is **opt-in**. The core bootstrap never applies it.
It provides local-override hooks and sets no Git identity or VS Code settings.

## Choose a dotfiles source

Skip this guide if you only want the installed tools. Use either Launchpad's
neutral starter or your own repository.

For a private GitHub repository, sign in inside Linux before cloning:

```bash
gh auth login --hostname github.com
gh auth setup-git
```

## Use the included starter

For WSL profiles, use a
[Linux-filesystem checkout](performance.md#put-the-working-files-with-the-tools)
of Launchpad and keep it while profile links point into it. Inside WSL as your
non-root user:

```bash
mkdir -p ~/src
git clone https://github.com/jonathan-vella/wsl-launchpad.git ~/src/wsl-launchpad
cd ~/src/wsl-launchpad
bash ./dotfiles/install.sh
```

The Bash installer links the Git configuration under
`${XDG_CONFIG_HOME:-~/.config}/dotfiles` and the `.profile`, `.bashrc`,
`.zprofile`, and `.zshrc` hooks. It checks symlink support first, backs up
existing files as `.bak` (`.bak.1`, and so on), preserves existing `.gitconfig`
content, and is safe to rerun.

To apply the PowerShell profile and Windows Git include from PowerShell 7:

```powershell
pwsh -NoProfile -File .\dotfiles\install.ps1
```

On Windows, creating symlinks may require Developer Mode or an elevated
terminal. The PowerShell installer updates only Windows PowerShell and Windows
Git; the Bash installer updates only Linux.

## Use your own repository

Inside Linux, clone your repository and follow its installer instructions:

```bash
git clone https://github.com/YOUR-USERNAME/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

Review the installer before running it. Linux-side VS Code settings do not
configure the Windows client.

## Git identity

Set your Git identity in each environment where you commit:

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git config --show-origin --get user.name
git config --show-origin --get user.email
```

You can also place machine-specific settings in the untracked
`~/.gitconfig.local` file included by the starter config. Existing settings in
`~/.gitconfig` remain after the starter include and take precedence.

## VS Code and authentication boundaries

- Linux settings (`~/.config/Code/User/settings.json`), Windows VS Code user
  settings, WSL Remote settings, and workspace settings are separate scopes.
- Sign in to GitHub, Azure, Copilot, and VS Code in their respective
  environments. Launchpad does not copy Windows tokens or credential caches
  into WSL.

## Local overrides

When present, the linked files load these untracked local overrides:

| File | Loaded by |
|---|---|
| `~/.profile.local` | Login environment |
| `~/.bashrc.local` | Interactive Bash |
| `~/.zprofile.local` | Zsh login |
| `~/.zshrc.local` | Interactive Zsh |
| `~/.gitconfig.local` | Git |
| `profile.local.ps1` beside `$PROFILE` | PowerShell |

## Undo the starter

Verify each link points into Launchpad's `dotfiles` directory before removing
it, then restore its backup. Inside Linux, for example:

```bash
rm ~/.bashrc
mv ~/.bashrc.bak ~/.bashrc
```

In PowerShell, verify `$PROFILE`, run `Remove-Item $PROFILE`, and move
`"$PROFILE.bak"` back. Check `~/.gitconfig` and XDG `dotfiles/gitconfig`
backups if you also want to restore Git configuration. Do not delete the
checkout while active links still point into it.
