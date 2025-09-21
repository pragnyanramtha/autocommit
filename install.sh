#!/bin/bash
# Installation script for Git Auto-Commit Tool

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
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if we're in a git repository
if [ ! -d ".git" ]; then
    print_error "Not in a git repository. Please run this script from the root of a git repository."
    exit 1
fi

# Check if Python3 is available
if ! command -v python3 &> /dev/null; then
    print_error "Python3 is required but not installed. Please install Python3 first."
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(pwd)"

print_status "Installing Git Auto-Commit Tool..."

# Copy the autocommit script to the repository root
if [ -f "$SCRIPT_DIR/autocommit.py" ]; then
    cp "$SCRIPT_DIR/autocommit.py" "$REPO_ROOT/"
    chmod +x "$REPO_ROOT/autocommit.py"
    print_status "Copied autocommit.py to repository root"
else
    print_error "autocommit.py not found in script directory"
    exit 1
fi

# Create .git/hooks directory if it doesn't exist
mkdir -p "$REPO_ROOT/.git/hooks"

# Install the git hook
if [ -f "$SCRIPT_DIR/git-hook.sh" ]; then
    cp "$SCRIPT_DIR/git-hook.sh" "$REPO_ROOT/.git/hooks/post-commit"
    chmod +x "$REPO_ROOT/.git/hooks/post-commit"
    print_status "Installed post-commit git hook"
else
    print_error "git-hook.sh not found in script directory"
    exit 1
fi

# Create a configuration file
cat > "$REPO_ROOT/.autocommit.conf" << EOF
# Git Auto-Commit Configuration
# This file contains configuration options for the auto-commit tool

# Scan interval in seconds (for continuous mode)
INTERVAL=5

# Additional ignore patterns (space-separated)
# Example: "*.log *.tmp node_modules/**"
IGNORE_PATTERNS=""

# Enable/disable auto-commit (true/false)
ENABLED=true
EOF

print_status "Created configuration file: .autocommit.conf"

# Create a simple wrapper script for easy usage
cat > "$REPO_ROOT/autocommit" << 'EOF'
#!/bin/bash
# Wrapper script for Git Auto-Commit Tool

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTOCOMMIT_SCRIPT="$SCRIPT_DIR/autocommit.py"

if [ ! -f "$AUTOCOMMIT_SCRIPT" ]; then
    echo "Error: autocommit.py not found"
    exit 1
fi

python3 "$AUTOCOMMIT_SCRIPT" "$@"
EOF

chmod +x "$REPO_ROOT/autocommit"

print_status "Created wrapper script: autocommit"

# Test the installation
print_status "Testing installation..."
if python3 "$REPO_ROOT/autocommit.py" --once --repo "$REPO_ROOT" > /dev/null 2>&1; then
    print_status "Installation test successful!"
else
    print_warning "Installation test failed, but the tool may still work"
fi

echo
print_status "Git Auto-Commit Tool installed successfully!"
echo
echo "Usage:"
echo "  ./autocommit --once          # Run once and exit"
echo "  ./autocommit                 # Run continuously (default)"
echo "  ./autocommit --interval 10   # Run continuously with 10-second intervals"
echo
echo "The tool will automatically run after each commit via the post-commit hook."
echo "Configuration can be modified in .autocommit.conf"
echo
print_warning "Note: The tool will commit changes automatically. Make sure this is what you want!"
