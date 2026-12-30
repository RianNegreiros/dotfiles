#!/bin/bash
set -eo pipefail  # Exit on error, including failures inside pipes

echo "Starting installation of development tools..."

# A minimal Debian often has no sudo. Use it only when not already root.
if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
else
    echo "sudo is not installed. Run these commands, log out and back in, then run this script again:"
    echo "  su -"
    echo "  apt-get update && apt-get install -y sudo"
    echo "  usermod -aG sudo $(id -un)"
    exit 1
fi

# Update package lists
echo "Updating package lists..."
$SUDO apt-get update

# Install required dependencies (several are missing on a minimal install)
echo "Installing dependencies..."
$SUDO apt-get install -y \
    zsh curl git zip unzip \
    ca-certificates locales passwd procps less \
    build-essential

# Powerlevel10k needs a UTF-8 locale to draw its symbols
echo "Configuring the en_US.UTF-8 locale..."
$SUDO sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
$SUDO locale-gen
case "${LANG:-}" in
    *[Uu][Tt][Ff]-8|*[Uu][Tt][Ff]8) ;;  # keep an existing UTF-8 locale
    *) $SUDO update-locale LANG=en_US.UTF-8 ;;
esac

# Install Oh My Zsh
echo "Installing Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    echo "Oh My Zsh is already installed, skipping..."
fi

# Install Powerlevel10k
echo "Installing Powerlevel10k theme..."
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
else
    echo "Powerlevel10k is already installed, skipping..."
fi

# Set Powerlevel10k as the ZSH theme
sed -i 's/ZSH_THEME=".*"/ZSH_THEME="powerlevel10k\/powerlevel10k"/' ~/.zshrc

# Install ZSH Syntax Highlighting
echo "Installing ZSH Syntax Highlighting..."
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]; then
    git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
else
    echo "ZSH Syntax Highlighting is already installed, skipping..."
fi

# Install ZSH Autosuggestions
echo "Installing ZSH Autosuggestions..."
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then
    git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
else
    echo "ZSH Autosuggestions is already installed, skipping..."
fi

# Configure plugins in .zshrc
sed -i "s/plugins=(.*)/plugins=(git zsh-syntax-highlighting zsh-autosuggestions)/" ~/.zshrc

# Install SDKMAN
echo "Installing SDKMAN..."
if [ ! -d "$HOME/.sdkman" ]; then
    curl -s "https://get.sdkman.io" | bash
    # Add SDKMAN initialization to .zshrc if not already present
    if ! grep -q "sdkman-init.sh" ~/.zshrc; then
        echo '[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"' >> ~/.zshrc
    fi
else
    echo "SDKMAN is already installed, skipping..."
fi

# Install nvm (Node Version Manager)
echo "Installing nvm..."
if [ ! -d "$HOME/.nvm" ]; then
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
    # Add nvm initialization to .zshrc if not already present
    if ! grep -q "nvm.sh" ~/.zshrc; then
        echo 'export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion' >> ~/.zshrc
    fi
else
    echo "nvm is already installed, skipping..."
fi

# Restore the shell config saved in this repo, backing up any existing files
echo "Copying shell config from the dotfiles repo..."
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
for file in .zshrc .p10k.zsh; do
    src="$DOTFILES_DIR/shell/$file"
    if [ ! -f "$src" ]; then
        echo "$src not found, keeping your current $file"
        continue
    fi
    if [ -f "$HOME/$file" ] && ! cmp -s "$src" "$HOME/$file"; then
        cp "$HOME/$file" "$HOME/$file.backup-$STAMP"
        echo "Backed up $file to ~/$file.backup-$STAMP"
    fi
    cp "$src" "$HOME/$file"
done

# Make zsh the default shell
echo "Setting ZSH as the default shell..."
ZSH_PATH=$(command -v zsh)
if [ -n "$ZSH_PATH" ]; then
    # Check if zsh is in /etc/shells
    if ! grep -q "$ZSH_PATH" /etc/shells; then
        echo "Adding $ZSH_PATH to /etc/shells..."
        echo "$ZSH_PATH" | $SUDO tee -a /etc/shells
    fi

    # Change shell
    if [ "$SHELL" != "$ZSH_PATH" ]; then
        echo "Changing default shell to ZSH..."
        chsh -s "$ZSH_PATH"
        echo "Shell changed to ZSH. You may need to log out and back in for this to take effect."
    else
        echo "ZSH is already your default shell."
    fi
else
    echo "ZSH not found. Please make sure it's installed correctly."
fi

echo "Installation complete!"
echo "Please restart your terminal or run 'zsh' to apply changes."
echo "To change the prompt later, run: p10k configure"
