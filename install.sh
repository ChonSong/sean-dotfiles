#!/bin/bash

# Dotfiles installation script
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Backup existing config files
backup_configs() {
    print_status "Creating backup of existing configurations..."
    BACKUP_DIR="$HOME/.config_backup_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    
    # Backup config directories
    for config_dir in hypr quickshell fish kitty fuzzel wlogout; do
        if [ -d "$HOME/.config/$config_dir" ]; then
            cp -r "$HOME/.config/$config_dir" "$BACKUP_DIR/"
            print_warning "Backed up $config_dir"
        fi
    done
    
    # Backup single files
    for config_file in .bashrc .starship.toml; do
        if [ -f "$HOME/$config_file" ]; then
            cp "$HOME/$config_file" "$BACKUP_DIR/"
            print_warning "Backed up $config_file"
        fi
    done
    
    print_status "Backup created at: $BACKUP_DIR"
}

# Create symlinks
install_configs() {
    print_status "Creating symlinks..."
    
    # Create symlinks for config directories
    for config_dir in hypr quickshell fish kitty fuzzel wlogout; do
        if [ -d "$(pwd)/.config/$config_dir" ]; then
            ln -sf "$(pwd)/.config/$config_dir" "$HOME/.config/$config_dir"
            print_status "Linked $config_dir"
        fi
    done
    
    # Create symlinks for single files
    if [ -f "$(pwd)/.bashrc" ]; then
        ln -sf "$(pwd)/.bashrc" "$HOME/.bashrc"
        print_status "Linked .bashrc"
    fi
    
    if [ -f "$(pwd)/.starship.toml" ]; then
        mkdir -p "$HOME/.config"
        ln -sf "$(pwd)/.starship.toml" "$HOME/.config/starship.toml"
        print_status "Linked starship.toml"
    fi
}

# Main installation
main() {
    print_status "Starting dotfiles installation..."
    
    # Check if we're in the dotfiles directory
    if [ ! -f "$(pwd)/README.md" ]; then
        print_error "Please run this script from the dotfiles directory"
        exit 1
    fi
    
    backup_configs
    install_configs
    
    print_status "Installation completed successfully!"
    print_warning "Please reload your shell or restart your session to apply changes."
    
    # Reload Hyprland if it's running
    if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
        print_status "Reloading Hyprland configuration..."
        hyprctl reload
    fi
}

main "$@"