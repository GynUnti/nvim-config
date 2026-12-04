#!/usr/bin/env bash
# =============================================================================
# Neovim Config Prerequisites Installer
# For Arch Linux / EndeavourOS
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }

# Detect OS/distro
if ! grep -qE "Arch|EndeavourOS|Manjaro" /etc/os-release 2>/dev/null; then
    warn "This script is designed for Arch-based distributions."
    read -rp "Continue anyway? [y/N] " ans
    [[ "$ans" =~ ^[Yy]$ ]] || exit 1
fi

# Check for sudo
if ! command -v sudo &>/dev/null; then
    error "sudo is required but not installed."
    exit 1
fi

info "Updating package database..."
sudo pacman -Sy --noconfirm

# =============================================================================
# Core dependencies
# =============================================================================
info "Installing core dependencies..."

sudo pacman -S --needed --noconfirm \
    neovim \
    git \
    curl \
    wget \
    ripgrep \
    fd \
    fzf \
    tree-sitter \
    tree-sitter-cli \
    xclip \
    unzip \
    tar \
    gzip

# =============================================================================
# Language runtimes (needed by Mason / LSP / providers)
# =============================================================================
info "Installing language runtimes..."

sudo pacman -S --needed --noconfirm \
    nodejs \
    npm \
    python \
    python-pip \
    go \
    clang \
    gcc

# Rust: install rustup only if rustc/cargo are not already present.
# The 'rust' package (from Arch repos) and 'rustup' conflict with each other.
if command -v rustc &>/dev/null && command -v cargo &>/dev/null; then
    info "Rust toolchain already present (rustc + cargo), skipping rustup."
else
    info "Installing rustup..."
    sudo pacman -S --needed --noconfirm rustup
    if ! rustup show active-toolchain &>/dev/null; then
        info "Setting up Rust default toolchain..."
        rustup default stable
    fi
fi


# =============================================================================
# Fonts reminder
# =============================================================================
echo ""
echo "============================================================================="
echo "  PREREQUISITES INSTALLATION COMPLETE"
echo "============================================================================="
echo ""

if ! fc-list | grep -qi "nerd"; then
    warn "No Nerd Font detected. For proper icons in the statusline and file tree:"
    echo "    sudo pacman -S ttf-jetbrains-mono-nerd"
    echo "    # or"
    echo "    sudo pacman -S ttf-hack-nerd"
    echo ""
fi

info "Please RESTART Neovim after this installation."
info "Then run :checkhealth to verify everything is working."
echo ""
