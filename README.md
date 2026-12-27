# mac-setup

Lean, bloat-free bootstrap for a fresh Mac: Homebrew, 1Password, Tailscale, Ghostty, and core dev/LLM tools. No Nix.

## Day 1

```sh
git clone https://github.com/pranavsuri4303/mac-setup.git ~/mac-setup
cd ~/mac-setup
./setup.sh
```

`setup.sh` is safe to re-run. Existing config files are backed up to `*.bak` before they are replaced with symlinks.

## Files

| File | Linked to | Purpose |
| --- | --- | --- |
| `Brewfile` | — | Apps and CLI tools installed by `brew bundle` |
| `setup.sh` | — | Runs the whole bootstrap |
| `dotfiles/zshrc` | `~/.zshrc` | Homebrew, mise, PATH, history, minimal prompt, aliases |
| `dotfiles/gitconfig` | `~/.gitconfig` | Author, SSH signing via 1Password, sane defaults |
| `dotfiles/ssh_config` | `~/.ssh/config` | Routes SSH through the 1Password SSH Agent; `rocket-server`, `github.com` |
| `dotfiles/1password_agent.toml` | `~/.config/1Password/ssh/agent.toml` | SSH Agent serves only keys from the `Developer` vault |
| `dotfiles/ghostty_config` | `~/.config/ghostty/config` | Minimal Ghostty settings |
| `dotfiles/mise_config.toml` | `~/.config/mise/config.toml` | Default Node LTS and Python 3.13 |

Edit the files in this repo; the symlinks pick up changes immediately.

## Update

```sh
brew bundle && brew upgrade && mise upgrade && rustup update
```
