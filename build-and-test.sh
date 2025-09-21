#!/bin/bash
# Build and test script for git-autocommit package

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Clean previous builds
print_status "Cleaning previous builds..."
make clean

# Build the package
print_status "Building package..."
make build

# Test installation in virtual environment
print_status "Testing installation in virtual environment..."
python3 -m venv test_env
source test_env/bin/activate

# Install the built package
pip install dist/git_autocommit-*.whl

# Test the installation
print_status "Testing autocommit command..."
autocommit --version
autocommit --help

# Test in a temporary git repository
print_status "Testing in temporary git repository..."
mkdir -p /tmp/test_autocommit
cd /tmp/test_autocommit
git init
git config user.email "test@example.com"
git config user.name "Test User"

# Test setup hook
autocommit --setup-hook

# Test configuration
autocommit --config

# Create a test file and run once
echo "Hello, World!" > test.txt
autocommit --once

# Check if commit was made
if git log --oneline | grep -q "created test.txt"; then
    print_status "✅ Test passed: File was auto-committed"
else
    print_error "❌ Test failed: File was not auto-committed"
    exit 1
fi

# Cleanup
cd - > /dev/null
deactivate
rm -rf test_env /tmp/test_autocommit

print_status "✅ All tests passed! Package is ready for distribution."
print_status "Built packages are in the dist/ directory:"
ls -la dist/