# Quick Start Guide

## Installation (1 minute)

1. **Navigate to your git repository:**
   ```bash
   cd /path/to/your/git/repo
   ```

2. **Run the installer:**
   ```bash
   ./path/to/autocommit/install.sh
   ```

3. **Done!** The tool is now active and will automatically commit new and modified files.

## Test It

1. **Create a test file:**
   ```bash
   echo "Hello, Auto-Commit!" > test.txt
   ```

2. **Make a regular commit:**
   ```bash
   git add test.txt
   git commit -m "Add test file"
   ```

3. **The auto-commit tool will automatically run and commit any other changes!**

## Manual Usage

```bash
# Run once to commit current changes
./autocommit --once

# Run continuously (monitors for changes)
./autocommit

# Show configuration
./autocommit --config
```

## What Gets Committed

- ✅ **New files**: "created filename.txt"
- ✅ **Modified files**: "modified filename.txt"
- ❌ **Ignored files**: .git/**, *.pyc, __pycache__/**, *.log, *.tmp, .DS_Store, node_modules/**

## Configuration

Edit `.autocommit.conf` to customize:
- Commit message templates
- Ignore patterns
- Scan intervals
- Enable/disable the tool

## Stop Auto-Commit

```bash
# Disable in config
echo "enabled = false" >> .autocommit.conf

# Or remove the hook
rm .git/hooks/post-commit
```

That's it! Your git repository now automatically commits file changes.
