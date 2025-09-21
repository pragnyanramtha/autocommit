#!/bin/bash
# Git hook script for auto-commit functionality
# This script should be placed in .git/hooks/post-commit

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTOCOMMIT_SCRIPT="$SCRIPT_DIR/../../autocommit.py"

# Check if the autocommit script exists
if [ ! -f "$AUTOCOMMIT_SCRIPT" ]; then
    echo "Warning: Auto-commit script not found at $AUTOCOMMIT_SCRIPT"
    exit 0
fi

# Check if Python is available
if ! command -v python3 &> /dev/null; then
    echo "Warning: Python3 not found, skipping auto-commit"
    exit 0
fi

# Run the auto-commit script once
python3 "$AUTOCOMMIT_SCRIPT" --once --repo "$(pwd)" 2>/dev/null

exit 0
