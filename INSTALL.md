# Installation Guide

## Quick Install (Recommended)

### One-Line Install
```bash
curl -sSL https://raw.githubusercontent.com/yourusername/git-autocommit/main/install-package.sh | bash
```

### Manual Download and Install
```bash
wget https://raw.githubusercontent.com/yourusername/git-autocommit/main/install-package.sh
chmod +x install-package.sh
./install-package.sh
```

## Package Manager Installation

### pip (Python Package Index)
```bash
# Install globally
pip install git-autocommit

# Install for current user only
pip install --user git-autocommit
```

### Homebrew (macOS)
```bash
# Add tap (once available)
brew tap yourusername/git-autocommit
brew install git-autocommit
```

### APT (Debian/Ubuntu)
```bash
# Add repository (once available)
curl -sSL https://packagecloud.io/yourusername/git-autocommit/gpgkey | sudo apt-key add -
echo "deb https://packagecloud.io/yourusername/git-autocommit/ubuntu/ focal main" | sudo tee /etc/apt/sources.list.d/git-autocommit.list
sudo apt-get update
sudo apt-get install git-autocommit
```

### YUM/DNF (RHEL/Fedora/CentOS)
```bash
# Add repository (once available)
sudo yum-config-manager --add-repo https://packagecloud.io/yourusername/git-autocommit/el/7/x86_64
sudo yum install git-autocommit
```

### Pacman (Arch Linux)
```bash
# Install from AUR (once available)
yay -S git-autocommit
# or
paru -S git-autocommit
```

## Usage After Installation

### Setup in Git Repository
```bash
cd /path/to/your/git/repo
autocommit --setup-hook
```

### Basic Usage
```bash
# Run once
autocommit --once

# Run continuously
autocommit

# Show configuration
autocommit --config
```

## Verification

Test your installation:
```bash
# Check version
autocommit --version

# Test in a git repository
cd /path/to/git/repo
autocommit --once
```

## Troubleshooting

### Command Not Found
If `autocommit` command is not found after installation:

```bash
# Add to PATH (pip --user installation)
export PATH="$HOME/.local/bin:$PATH"

# Add to shell profile
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Permission Issues
```bash
# Fix permissions
chmod +x ~/.local/bin/autocommit
```

### Python Issues
```bash
# Ensure Python 3.6+ is installed
python3 --version

# Install pip if missing
sudo apt-get install python3-pip  # Debian/Ubuntu
sudo yum install python3-pip      # RHEL/CentOS
brew install python               # macOS
```

## Development Installation

For development or contributing:

```bash
# Clone repository
git clone https://github.com/yourusername/git-autocommit.git
cd git-autocommit

# Install in development mode
pip install -e .

# Or use make
make install
```

## Uninstallation

### pip
```bash
pip uninstall git-autocommit
```

### System Package Managers
```bash
# Debian/Ubuntu
sudo apt-get remove git-autocommit

# RHEL/Fedora
sudo yum remove git-autocommit

# Homebrew
brew uninstall git-autocommit

# Arch Linux
sudo pacman -R git-autocommit
```

### Manual Cleanup
Remove any remaining files:
```bash
# Remove git hooks (in each repository)
rm .git/hooks/post-commit

# Remove configuration files
rm .autocommit.conf .autocommit.log
```