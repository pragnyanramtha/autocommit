# Git Auto-Commit - Package Distribution

This directory contains everything needed to build and distribute the git-autocommit tool as a proper Python package that users can install via package managers.

## Quick Start for Users

### Install via pip
```bash
pip install git-autocommit
```

### Use in any git repository
```bash
cd /path/to/your/git/repo
autocommit --setup-hook
autocommit --once
```

That's it! The tool will now automatically commit new and modified files.

## Package Structure

```
├── autocommit/              # Main package directory
│   ├── __init__.py          # Package initialization
│   ├── __version__.py       # Version information
│   ├── main.py              # Main application logic
│   └── config.py            # Configuration management
├── setup.py                 # Setup script for pip
├── pyproject.toml           # Modern Python packaging
├── MANIFEST.in              # Package manifest
├── LICENSE                  # MIT license
├── README.md                # Main documentation
├── DOCUMENTATION.md         # Comprehensive docs
├── INSTALL.md               # Installation guide
├── Makefile                 # Build automation
├── install-package.sh       # Universal installer
├── build-and-test.sh        # Build and test script
├── test_package.py          # Package tests
└── .github/workflows/       # CI/CD automation
```

## Building the Package

### Prerequisites
- Python 3.6+
- pip
- build tools

### Build Commands

```bash
# Install build dependencies
pip install build twine

# Build the package
make build

# Test the package
./build-and-test.sh

# Upload to PyPI (requires credentials)
make upload
```

### Alternative Build Methods

```bash
# Using Python build module directly
python -m build

# Using setup.py (legacy)
python setup.py sdist bdist_wheel
```

## Distribution Formats

The package is built in multiple formats:

1. **Python Wheel** (`.whl`) - Modern Python package format
2. **Source Distribution** (`.tar.gz`) - Source code package
3. **Debian Package** (`.deb`) - For Debian/Ubuntu systems
4. **RPM Package** (`.rpm`) - For RHEL/Fedora systems
5. **Homebrew Formula** (`.rb`) - For macOS Homebrew

## Installation Methods

### pip (Recommended)
```bash
# Install from PyPI
pip install git-autocommit

# Install from local build
pip install dist/git_autocommit-*.whl

# Install in development mode
pip install -e .
```

### System Package Managers

#### Debian/Ubuntu
```bash
# Install .deb package
sudo dpkg -i dist/git-autocommit_*.deb
sudo apt-get install -f  # Fix dependencies if needed
```

#### RHEL/Fedora/CentOS
```bash
# Install .rpm package
sudo rpm -i dist/git-autocommit-*.rpm
# or
sudo yum localinstall dist/git-autocommit-*.rpm
```

#### macOS Homebrew
```bash
# Install from formula (once published)
brew install git-autocommit
```

#### Arch Linux (AUR)
```bash
# Install from AUR (once published)
yay -S git-autocommit
```

## Universal Installer

For users who don't want to deal with package managers:

```bash
# One-line install
curl -sSL https://raw.githubusercontent.com/yourusername/git-autocommit/main/install-package.sh | bash

# Or download and run
wget https://raw.githubusercontent.com/yourusername/git-autocommit/main/install-package.sh
chmod +x install-package.sh
./install-package.sh
```

The installer automatically:
1. Detects the operating system and package manager
2. Installs dependencies (Python, git)
3. Installs git-autocommit via the best available method
4. Sets up PATH if needed
5. Offers to configure the current git repository

## Usage After Installation

### Basic Setup
```bash
# Navigate to your git repository
cd /path/to/your/git/repo

# Install the git hook (one-time setup)
autocommit --setup-hook

# Test it works
echo "Hello" > test.txt
autocommit --once

# Check the commit was made
git log --oneline -1
```

### Command Reference
```bash
autocommit --once              # Run once and exit
autocommit                     # Run continuously
autocommit --setup-hook        # Install git hook
autocommit --config            # Show configuration
autocommit --version           # Show version
autocommit --help              # Show help
```

## Configuration

The tool creates a `.autocommit.conf` file in your repository with sensible defaults. You can customize:

- Commit message templates
- Ignore patterns
- Scan intervals
- Logging levels

Example configuration:
```ini
[general]
enabled = true
interval = 5
log_level = INFO

[ignore]
patterns = .git/**,*.pyc,__pycache__/**,*.log,*.tmp,.DS_Store,node_modules/**

[commit]
message_template_created = ✨ created {filename}
message_template_modified = 🔧 modified {filename}
```

## Development

### Contributing
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

### Local Development
```bash
# Clone the repository
git clone https://github.com/yourusername/git-autocommit.git
cd git-autocommit

# Install in development mode
pip install -e .

# Run tests
python test_package.py

# Build packages
make build
```

### Release Process
1. Update version in `autocommit/__version__.py`
2. Update CHANGELOG.md
3. Create git tag: `git tag v1.0.0`
4. Push tag: `git push origin v1.0.0`
5. GitHub Actions will automatically build and publish

## Support

- 📖 [Full Documentation](DOCUMENTATION.md)
- 🚀 [Quick Start Guide](QUICKSTART.md)
- 💾 [Installation Guide](INSTALL.md)
- 🐛 [Issue Tracker](https://github.com/yourusername/git-autocommit/issues)
- 💬 [Discussions](https://github.com/yourusername/git-autocommit/discussions)

## License

MIT License - see [LICENSE](LICENSE) file for details.