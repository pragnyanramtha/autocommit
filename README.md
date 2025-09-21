# Git Auto-Commit Tool

A Python-based tool that automatically commits new and modified files in a git repository with descriptive commit messages.

## Features

- **Automatic File Detection**: Detects new and modified files using git status
- **Smart Commit Messages**: Creates descriptive commit messages like "created filename.txt" or "modified script.py"
- **Git Hook Integration**: Automatically runs after each commit via post-commit hook
- **Configurable**: Customizable ignore patterns, commit message templates, and behavior
- **Continuous Monitoring**: Can run continuously to monitor changes in real-time
- **Logging**: Comprehensive logging to both file and console

## Installation

### Quick Install (Recommended)

```bash
# One-line install
curl -sSL https://raw.githubusercontent.com/yourusername/git-autocommit/main/install-package.sh | bash
```

### Package Manager Installation

```bash
# pip (Python Package Index)
pip install git-autocommit

# Homebrew (macOS)
brew install git-autocommit

# APT (Debian/Ubuntu) - coming soon
sudo apt-get install git-autocommit

# YUM/DNF (RHEL/Fedora) - coming soon
sudo yum install git-autocommit
```

### Setup in Git Repository

After installation, setup in your git repository:
```bash
cd /path/to/your/git/repo
autocommit --setup-hook
```

## Usage

### Basic Usage

After installation, the tool will automatically run after each commit. You can also run it manually:

```bash
# Run once and exit
autocommit --once

# Run continuously (default)
autocommit

# Run continuously with custom interval
autocommit --interval 10
```

### Command Line Options

- `--repo PATH`: Specify git repository path (default: current directory)
- `--once`: Run once instead of continuously
- `--interval SECONDS`: Scan interval in seconds (overrides config)
- `--ignore PATTERN`: Additional ignore patterns
- `--config`: Show current configuration
- `--setup-hook`: Install git post-commit hook
- `--version`: Show version information

### Examples

```bash
# Show current configuration
autocommit --config

# Run once with custom ignore patterns
autocommit --once --ignore "*.log" "*.tmp"

# Run continuously with 30-second intervals
autocommit --interval 30

# Setup git hook in current repository
autocommit --setup-hook
```

## Configuration

The tool creates a `.autocommit.conf` file in your repository root with the following sections:

### [general]
- `enabled`: Enable/disable auto-commit (true/false)
- `interval`: Scan interval in seconds for continuous mode
- `log_level`: Logging level (DEBUG, INFO, WARNING, ERROR)
- `max_commit_size`: Maximum number of files to commit at once

### [ignore]
- `patterns`: Comma-separated list of ignore patterns

### [commit]
- `message_template_created`: Template for new file commits
- `message_template_modified`: Template for modified file commits
- `message_template_deleted`: Template for deleted file commits
- `include_path`: Include full file path in commit message (true/false)

### Example Configuration

```ini
[general]
enabled = true
interval = 5
log_level = INFO
max_commit_size = 10

[ignore]
patterns = .git/**,*.pyc,__pycache__/**,*.log,*.tmp,.DS_Store,node_modules/**,*.swp,*.swo,*~

[commit]
message_template_created = created {filename}
message_template_modified = modified {filename}
message_template_deleted = deleted {filename}
include_path = false
```

## How It Works

1. **File Detection**: The tool uses `git status --porcelain` to detect untracked and modified files
2. **Filtering**: Files matching ignore patterns are excluded
3. **Commit Process**: Each file is added and committed individually with a descriptive message
4. **Git Hook Integration**: The post-commit hook automatically triggers the tool after each commit

## Commit Message Templates

The tool supports customizable commit message templates using the `{filename}` placeholder:

- `created {filename}` → "created script.py"
- `modified {filename}` → "modified README.md"
- `added {filename}` → "added config.json"

## Ignore Patterns

The tool uses fnmatch-style patterns to ignore files:

- `*.pyc` - Ignore all .pyc files
- `__pycache__/**` - Ignore entire __pycache__ directories
- `node_modules/**` - Ignore node_modules directories
- `*.log` - Ignore log files

## Logging

The tool creates a `.autocommit.log` file in your repository root with detailed information about:

- Files detected and committed
- Errors and warnings
- Configuration changes
- Tool execution status

## Troubleshooting

### Common Issues

1. **"Not a git repository" error**
   - Make sure you're running the tool from within a git repository
   - Check that `.git` directory exists

2. **"Git is not installed" error**
   - Install git on your system
   - Ensure git is in your PATH

3. **Permission denied errors**
   - Make sure the scripts are executable: `chmod +x autocommit.py`
   - Check file permissions in your repository

4. **Hook not working**
   - Verify the post-commit hook is installed: `ls -la .git/hooks/post-commit`
   - Check that the hook is executable: `chmod +x .git/hooks/post-commit`

### Debug Mode

Enable debug logging by setting `log_level = DEBUG` in `.autocommit.conf`:

```ini
[general]
log_level = DEBUG
```

## Uninstallation

To remove the auto-commit tool:

1. Remove the git hook:
```bash
rm .git/hooks/post-commit
```

2. Remove the tool files:
```bash
rm autocommit.py config.py autocommit
rm .autocommit.conf .autocommit.log
```

## Requirements

- Python 3.6+
- Git
- Linux/macOS/Windows (tested on Linux)

## License

This tool is provided as-is for educational and personal use.

## Contributing

Feel free to submit issues and enhancement requests!
