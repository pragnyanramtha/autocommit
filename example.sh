#!/bin/bash
# Example script demonstrating the Git Auto-Commit Tool

echo "Git Auto-Commit Tool Example"
echo "============================"
echo

# Check if we're in a git repository
if [ ! -d ".git" ]; then
    echo "Initializing a new git repository for demonstration..."
    git init
    echo "Git repository initialized."
    echo
fi

echo "Creating some example files..."

# Create example files
echo "Hello, World!" > hello.txt
echo "print('Hello from Python!')" > example.py
echo "# Example JavaScript" > example.js
mkdir -p docs
echo "# Documentation" > docs/README.md

echo "Files created:"
ls -la
echo

echo "Running auto-commit tool once..."
python3 autocommit.py --once

echo
echo "Git log to see the commits:"
git log --oneline

echo
echo "Example completed!"
echo "You can now:"
echo "  - Modify files and run './autocommit --once' to commit changes"
echo "  - Run './autocommit' to start continuous monitoring"
echo "  - Check '.autocommit.log' for detailed logs"
echo "  - Modify '.autocommit.conf' to customize behavior"
