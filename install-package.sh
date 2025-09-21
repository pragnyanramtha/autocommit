#!/bin/bash
# Universal installer script for git-autocommit
# Detects package manager and installs accordingly

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}$1${NC}"
}

# Function to detect OS and package manager
detect_system() {
    if command -v apt-get >/dev/null 2>&1; then
        echo "debian"
    elif command -v yum >/dev/null 2>&1; then
        echo "rhel"
    elif command -v dnf >/dev/null 2>&1; then
        echo "fedora"
    elif command -v pacman >/dev/null 2>&1; then
        echo "arch"
    elif command -v brew >/dev/null 2>&1; then
        echo "homebrew"
    elif command -v pip3 >/dev/null 2>&1 || command -v pip >/dev/null 2>&1; then
        echo "pip"
    else
        echo "unknown"
    fi
}

# Function to install via pip
install_pip() {
    print_status "Installing via pip..."
    
    # Try pip3 first, then pip
    if command -v pip3 >/dev/null 2>&1; then
        pip3 install --user git-autocommit
    elif command -v pip >/dev/null 2>&1; then
        pip install --user git-autocommit
    else
        print_error "pip not found. Please install Python and pip first."
        exit 1
    fi
    
    # Add user bin to PATH if not already there
    USER_BIN="$HOME/.local/bin"
    if [[ ":$PATH:" != *":$USER_BIN:"* ]]; then
        print_warning "Adding $USER_BIN to PATH"
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc 2>/dev/null || true
        export PATH="$HOME/.local/bin:$PATH"
    fi
}

# Function to install via system package manager
install_system_package() {
    local system=$1
    
    case $system in
        "debian")
            print_status "Installing via apt (Debian/Ubuntu)..."
            # For now, fall back to pip since we don't have official packages yet
            sudo apt-get update
            sudo apt-get install -y python3-pip git
            install_pip
            ;;
        "rhel"|"fedora")
            print_status "Installing via yum/dnf (RHEL/Fedora)..."
            # For now, fall back to pip since we don't have official packages yet
            if command -v dnf >/dev/null 2>&1; then
                sudo dnf install -y python3-pip git
            else
                sudo yum install -y python3-pip git
            fi
            install_pip
            ;;
        "arch")
            print_status "Installing via pacman (Arch Linux)..."
            # For now, fall back to pip since we don't have official packages yet
            sudo pacman -S --noconfirm python-pip git
            install_pip
            ;;
        "homebrew")
            print_status "Installing via Homebrew (macOS)..."
            # For now, fall back to pip since we don't have official formula yet
            brew install python git
            install_pip
            ;;
        *)
            print_warning "Unknown system, trying pip installation..."
            install_pip
            ;;
    esac
}

# Function to verify installation
verify_installation() {
    print_status "Verifying installation..."
    
    if command -v autocommit >/dev/null 2>&1; then
        print_status "✅ autocommit command is available"
        autocommit --version
        return 0
    else
        print_error "❌ autocommit command not found in PATH"
        print_warning "Try running: export PATH=\"\$HOME/.local/bin:\$PATH\""
        return 1
    fi
}

# Function to setup in current git repository
setup_in_repo() {
    if [ -d ".git" ]; then
        print_status "Setting up autocommit in current git repository..."
        autocommit --setup-hook
        print_status "✅ Setup complete!"
        echo
        print_header "🎉 Git Auto-Commit is now installed and configured!"
        echo
        echo "Usage:"
        echo "  autocommit --once       # Run once to commit current changes"
        echo "  autocommit              # Run continuously (Ctrl+C to stop)"
        echo "  autocommit --config     # Show configuration"
        echo
        echo "The tool will automatically run after each git commit via the post-commit hook."
    else
        print_header "🎉 Git Auto-Commit is now installed!"
        echo
        echo "To use it in a git repository:"
        echo "  cd /path/to/your/git/repo"
        echo "  autocommit --setup-hook    # Install git hook"
        echo "  autocommit --once          # Run once"
        echo
    fi
}

# Main installation function
main() {
    print_header "Git Auto-Commit Tool Installer"
    print_header "=============================="
    echo
    
    # Check if git is installed
    if ! command -v git >/dev/null 2>&1; then
        print_error "Git is not installed. Please install git first."
        exit 1
    fi
    
    # Check if Python is installed
    if ! command -v python3 >/dev/null 2>&1 && ! command -v python >/dev/null 2>&1; then
        print_error "Python is not installed. Please install Python 3.6+ first."
        exit 1
    fi
    
    # Detect system and install
    system=$(detect_system)
    print_status "Detected system: $system"
    
    # Check if already installed
    if command -v autocommit >/dev/null 2>&1; then
        print_warning "autocommit is already installed"
        autocommit --version
        echo
        read -p "Do you want to reinstall? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            setup_in_repo
            exit 0
        fi
    fi
    
    # Install the package
    install_system_package "$system"
    
    # Verify installation
    if verify_installation; then
        setup_in_repo
    else
        print_error "Installation verification failed"
        exit 1
    fi
}

# Handle command line arguments
case "${1:-}" in
    "--help"|"-h")
        echo "Git Auto-Commit Tool Installer"
        echo
        echo "Usage: $0 [OPTIONS]"
        echo
        echo "Options:"
        echo "  --help, -h     Show this help message"
        echo "  --pip-only     Force installation via pip only"
        echo
        echo "This script automatically detects your system and installs"
        echo "git-autocommit using the appropriate package manager."
        exit 0
        ;;
    "--pip-only")
        print_header "Git Auto-Commit Tool Installer (pip only)"
        print_header "========================================="
        echo
        install_pip
        verify_installation && setup_in_repo
        ;;
    *)
        main
        ;;
esac