#!/usr/bin/env bash
# Lean macOS bootstrap: Homebrew + Brewfile, dotfiles, Rust, Node/Python, Claude Code, Finder defaults.
# Safe to re-run.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

step() { printf '\n==> %s\n' "$1"; }

# Link a dotfile into place, backing up any existing real file or directory to *.bak.
link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    echo "ok      $dest"
    return
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    mv "$dest" "$dest.bak"
    echo "backup  $dest -> $dest.bak"
  fi
  ln -s "$src" "$dest"
  echo "linked  $dest"
}

# 1. Xcode Command Line Tools (clang, make, git)
step "1/10 Xcode Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install || true
  echo "Finish the Command Line Tools install, then re-run ./setup.sh"
  exit 1
fi

# 2. Homebrew
step "2/10 Homebrew"
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# 3. Apps and CLI tools from the Brewfile
step "3/10 brew bundle"
brew bundle --file="$REPO_DIR/Brewfile"

# 4. Tailscale CLI (bundled inside the Tailscale app)
step "4/10 Tailscale CLI"
ts_bin="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
if [[ -x "$ts_bin" ]]; then
  if [[ -e /opt/homebrew/bin/tailscale && ! -L /opt/homebrew/bin/tailscale ]]; then
    echo "warning: /opt/homebrew/bin/tailscale exists and is not a symlink; leaving it alone"
  else
    ln -sfn "$ts_bin" /opt/homebrew/bin/tailscale
    echo "linked  /opt/homebrew/bin/tailscale"
  fi
else
  echo "Tailscale app not found; skipping"
fi

# 5. Dotfiles
step "5/10 Dotfiles"
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
link "$REPO_DIR/dotfiles/zshrc"               "$HOME/.zshrc"
link "$REPO_DIR/dotfiles/gitconfig"            "$HOME/.gitconfig"
link "$REPO_DIR/dotfiles/ssh_config"           "$HOME/.ssh/config"
link "$REPO_DIR/dotfiles/1password_agent.toml" "$HOME/.config/1Password/ssh/agent.toml"
link "$REPO_DIR/dotfiles/ghostty_config"       "$HOME/.config/ghostty/config"
link "$REPO_DIR/dotfiles/mise_config.toml"     "$HOME/.config/mise/config.toml"
chmod 600 "$HOME/.ssh/config"

# 6. Rust, Node, Python
step "6/10 Rust + Node + Python"
if [[ ! -x "$HOME/.cargo/bin/rustup" ]] && ! command -v rustup >/dev/null; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi
mise install

# 7. Claude Code CLI
step "7/10 Claude Code"
if ! command -v claude >/dev/null; then
  mise exec -- npm install -g @anthropic-ai/claude-code
else
  echo "ok      claude already installed"
fi

# 8. gh uses SSH
step "8/10 gh protocol"
if command -v gh >/dev/null; then
  gh config set git_protocol ssh
fi

# 9. macOS Finder preferences
step "9/10 Finder preferences"
defaults write com.apple.finder NewWindowTarget -string "PfAF"
defaults write com.apple.finder NewWindowTargetPath -string "file:///System/Library/CoreServices/Finder.app/Contents/Resources/MyLibraries/myDocuments.cannedSearch"
defaults write com.apple.finder FinderSpawnTab -bool true
defaults write com.apple.finder ShowRecentTags -bool false
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
# Note: iCloud Drive Desktop & Documents sync is intentionally left off (toggle in System Settings if ever wanted).
killall Finder >/dev/null 2>&1 || true

# 10. Next steps
step "10/10 Done. Finish these by hand:"
cat <<'EOF'
  1. 1Password: sign in, then enable Settings > Developer > "Use the SSH Agent"
     and "Integrate with 1Password CLI".
  2. Tailscale: open the app and sign in to your tailnet.
  3. After Phase 2: paste the ssh-github-macbook public key as signingkey in
     dotfiles/gitconfig, then set gpgsign = true.
  4. GitHub Desktop: Settings > Integrations > Shell > Ghostty.

  Open a new Ghostty window so the new ~/.zshrc takes effect.
EOF
