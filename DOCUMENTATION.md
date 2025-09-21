# Git Auto-Commit Tool - Complete Documentation

## Table of Contents
1. [Overview](#overview)
2. [Features](#features)
3. [Installation](#installation)
4. [Configuration](#configuration)
5. [Usage](#usage)
6. [Command Reference](#command-reference)
7. [Git Hook Integration](#git-hook-integration)
8. [File Patterns & Ignoring](#file-patterns--ignoring)
9. [Logging & Monitoring](#logging--monitoring)
10. [Troubleshooting](#troubleshooting)
11. [Advanced Usage](#advanced-usage)
12. [Security Considerations](#security-considerations)
13. [Examples](#examples)
14. [FAQ](#faq)

## Overview

The Git Auto-Commit Tool is a Python-based automation utility that monitors your git repository and automatically commits new and modified files with descriptive commit messages. It's designed to streamline development workflows by eliminating the need to manually commit every small change while maintaining a clean, descriptive git history.

### Key Benefits
- **Automated Workflow**: Never forget to commit changes again
- **Descriptive Messages**: Automatically generates meaningful commit messages
- **Configurable**: Highly customizable to fit your workflow
- **Non-Intrusive**: Works alongside your existing git workflow
- **Continuous Monitoring**: Can run in the background to catch changes in real-time

## Features

### Core Functionality
- **Automatic File Detection**: Uses `git status --porcelain` to detect untracked and modified files
- **Smart Commit Messages**: Creates descriptive messages like "created filename.txt" or "modified script.py"
- **Individual File Commits**: Each file gets its own commit for better granularity
- **Git Hook Integration**: Automatically runs after each manual commit via post-commit hook
- **Configurable Ignore Patterns**: Exclude files and directories using glob patterns
- **Continuous Monitoring**: Run continuously to monitor changes in real-time
- **One-time Execution**: Run once to commit current changes and exit

### Advanced Features
- **Customizable Commit Templates**: Define your own commit message formats
- **File Hash Tracking**: Prevents duplicate commits of unchanged files
- **Comprehensive Logging**: Detailed logs to file and console
- **Configuration Management**: INI-style configuration file with validation
- **Error Handling**: Graceful handling of git errors and edge cases
- **Cross-Platform**: Works on Linux, macOS, and Windows

## Installation

### Prerequisites
- **Python 3.6+**: Required for running the tool
- **Git**: Must be installed and accessible in PATH
- **Git Repository**: Must be run from within a git repository

### Quick Installation

1. **Navigate to your git repository:**
   ```bash
   cd /path/to/your/git/repo
   ```

2. **Download and run the installer:**
   ```bash
   # If you have the tool files locally
   ./path/to/autocommit/install.sh
   
   # Or clone and install
   git clone <repository-url> /tmp/autocommit
   /tmp/autocommit/install.sh
   ```

3. **Verify installation:**
   ```bash
   ./autocommit --config
   ```

### Manual Installation

If you prefer to install manually or need more control:

1. **Copy required files to your repository root:**
   ```bash
   cp autocommit.py config.py /path/to/your/repo/
   chmod +x /path/to/your/repo/autocommit.py
   ```

2. **Install the git hook:**
   ```bash
   mkdir -p .git/hooks
   cp git-hook.sh .git/hooks/post-commit
   chmod +x .git/hooks/post-commit
   ```

3. **Create wrapper script (optional but recommended):**
   ```bash
   cat > autocommit << 'EOF'
   #!/bin/bash
   python3 "$(dirname "$0")/autocommit.py" "$@"
   EOF
   chmod +x autocommit
   ```

### Installation Verification

Test your installation:
```bash
# Check configuration
./autocommit --config

# Test one-time run
./autocommit --once

# Check if hook is installed
ls -la .git/hooks/post-commit
```

## Configuration

The tool uses an INI-style configuration file (`.autocommit.conf`) created automatically in your repository root.

### Configuration File Structure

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

### Configuration Options

#### [general] Section

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enabled` | boolean | `true` | Enable/disable the auto-commit functionality |
| `interval` | integer | `5` | Scan interval in seconds for continuous mode |
| `log_level` | string | `INFO` | Logging level (DEBUG, INFO, WARNING, ERROR) |
| `max_commit_size` | integer | `10` | Maximum number of files to commit at once |

#### [ignore] Section

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `patterns` | string | See default patterns | Comma-separated list of ignore patterns |

**Default ignore patterns:**
- `.git/**` - Git directory and subdirectories
- `*.pyc` - Python compiled files
- `__pycache__/**` - Python cache directories
- `*.log` - Log files
- `*.tmp` - Temporary files
- `.DS_Store` - macOS system files
- `node_modules/**` - Node.js dependencies
- `*.swp`, `*.swo` - Vim swap files
- `*~` - Backup files

#### [commit] Section

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `message_template_created` | string | `created {filename}` | Template for new file commits |
| `message_template_modified` | string | `modified {filename}` | Template for modified file commits |
| `message_template_deleted` | string | `deleted {filename}` | Template for deleted file commits |
| `include_path` | boolean | `false` | Include full file path in commit message |

### Customizing Configuration

#### Commit Message Templates

You can customize commit messages using the `{filename}` placeholder:

```ini
[commit]
message_template_created = ✨ added {filename}
message_template_modified = 🔧 updated {filename}
message_template_deleted = 🗑️ removed {filename}
include_path = true
```

With `include_path = true`, the full relative path is used instead of just the filename.

#### Advanced Ignore Patterns

```ini
[ignore]
patterns = .git/**,*.pyc,__pycache__/**,*.log,*.tmp,.DS_Store,node_modules/**,dist/**,build/**,*.o,*.so,*.dylib,*.exe,*.dll,coverage/**,.pytest_cache/**,.vscode/**,.idea/**,*.swp,*.swo,*~,Thumbs.db
```

#### Debug Configuration

For troubleshooting, enable debug logging:

```ini
[general]
log_level = DEBUG
```

## Usage

### Basic Usage

The tool can be used in several modes:

#### One-time Execution
```bash
# Commit current changes and exit
./autocommit --once
```

#### Continuous Monitoring
```bash
# Run continuously with default interval (5 seconds)
./autocommit

# Run continuously with custom interval
./autocommit --interval 10
```

#### Configuration Display
```bash
# Show current configuration
./autocommit --config
```

### Workflow Integration

#### Typical Development Workflow

1. **Make changes to your files**
2. **Commit major changes manually:**
   ```bash
   git add important_feature.py
   git commit -m "Implement user authentication feature"
   ```
3. **Auto-commit tool runs automatically** (via post-commit hook) and commits any other changes
4. **Continue development** - the tool will catch any files you forget to commit

#### Background Monitoring

For continuous development, run the tool in the background:

```bash
# Start in background
nohup ./autocommit > /dev/null 2>&1 &

# Or use screen/tmux
screen -S autocommit ./autocommit
```

## Command Reference

### Command Line Arguments

```bash
./autocommit [OPTIONS]
```

| Option | Type | Description | Example |
|--------|------|-------------|---------|
| `--repo PATH` | string | Specify git repository path | `--repo /path/to/repo` |
| `--once` | flag | Run once instead of continuously | `--once` |
| `--interval SECONDS` | integer | Override config scan interval | `--interval 30` |
| `--ignore PATTERN [PATTERN...]` | string(s) | Additional ignore patterns | `--ignore "*.log" "*.tmp"` |
| `--config` | flag | Show current configuration | `--config` |

### Usage Examples

```bash
# Basic usage
./autocommit --once

# Custom repository path
./autocommit --repo /path/to/other/repo --once

# Continuous with custom interval
./autocommit --interval 30

# Additional ignore patterns
./autocommit --once --ignore "*.backup" "temp/**"

# Show configuration
./autocommit --config
```

### Exit Codes

| Code | Meaning |
|------|---------|
| 0 | Success |
| 1 | General error (not a git repo, git not installed, etc.) |

## Git Hook Integration

The tool integrates with git through a post-commit hook that automatically runs after each manual commit.

### Hook Installation

The hook is automatically installed by the installation script:

```bash
# Hook location
.git/hooks/post-commit

# Hook content (simplified)
#!/bin/bash
python3 autocommit.py --once --repo "$(pwd)" 2>/dev/null
```

### Hook Behavior

1. **Triggered after manual commits**: Runs automatically when you commit changes
2. **Silent operation**: Errors are suppressed to avoid interrupting your workflow
3. **One-time execution**: Runs once per manual commit, not continuously
4. **Repository-aware**: Automatically detects the repository path

### Managing the Hook

#### Disable the hook temporarily:
```bash
chmod -x .git/hooks/post-commit
```

#### Re-enable the hook:
```bash
chmod +x .git/hooks/post-commit
```

#### Remove the hook completely:
```bash
rm .git/hooks/post-commit
```

#### Check hook status:
```bash
ls -la .git/hooks/post-commit
```

### Hook Troubleshooting

If the hook isn't working:

1. **Check if the hook exists and is executable:**
   ```bash
   ls -la .git/hooks/post-commit
   ```

2. **Test the hook manually:**
   ```bash
   .git/hooks/post-commit
   ```

3. **Check the hook content:**
   ```bash
   cat .git/hooks/post-commit
   ```

4. **Verify Python path in hook:**
   ```bash
   which python3
   ```

## File Patterns & Ignoring

### Pattern Syntax

The tool uses Python's `fnmatch` module for pattern matching, which supports:

- `*` - Matches any number of characters
- `?` - Matches a single character
- `[seq]` - Matches any character in seq
- `**` - Matches directories recursively (when used with `/`)

### Common Ignore Patterns

#### Programming Languages

```ini
# Python
*.pyc,__pycache__/**,*.pyo,*.pyd,.pytest_cache/**,venv/**,.venv/**

# JavaScript/Node.js
node_modules/**,npm-debug.log*,yarn-debug.log*,yarn-error.log*,dist/**,build/**

# Java
*.class,*.jar,target/**,.gradle/**,build/**

# C/C++
*.o,*.so,*.dylib,*.exe,*.dll,*.a

# Go
*.exe,*.exe~,*.dll,*.so,*.dylib,vendor/**

# Rust
target/**,Cargo.lock
```

#### Development Tools

```ini
# IDEs
.vscode/**,.idea/**,*.swp,*.swo,*~

# OS Files
.DS_Store,Thumbs.db,desktop.ini

# Version Control
.git/**,.svn/**,.hg/**

# Build/Deploy
dist/**,build/**,out/**,bin/**,obj/**
```

#### Custom Patterns

```ini
# Documentation builds
docs/_build/**,site/**

# Temporary files
*.tmp,*.temp,*.bak,*.backup

# Logs
*.log,logs/**,log/**

# Configuration (sensitive)
.env,.env.local,config/secrets.yml
```

### Pattern Testing

Test your patterns using Python:

```python
import fnmatch

def test_pattern(pattern, filename):
    return fnmatch.fnmatch(filename, pattern)

# Test examples
print(test_pattern("*.pyc", "script.pyc"))  # True
print(test_pattern("node_modules/**", "node_modules/package/file.js"))  # True
```

## Logging & Monitoring

### Log Files

The tool creates a log file in your repository root:

```
.autocommit.log
```

### Log Levels

| Level | Description | When to Use |
|-------|-------------|-------------|
| `DEBUG` | Detailed information | Troubleshooting, development |
| `INFO` | General information | Normal operation |
| `WARNING` | Warning messages | Potential issues |
| `ERROR` | Error messages | Problems that need attention |

### Log Format

```
2024-01-15 10:30:45,123 - INFO - Running auto-commit scan...
2024-01-15 10:30:45,456 - INFO - Committed: created new_file.txt
2024-01-15 10:30:45,789 - WARNING - Ignoring file: temp.log (matches ignore pattern)
```

### Monitoring Commands

#### View recent logs:
```bash
tail -f .autocommit.log
```

#### Search for errors:
```bash
grep ERROR .autocommit.log
```

#### Count commits made:
```bash
grep "Committed:" .autocommit.log | wc -l
```

#### View log statistics:
```bash
# Count by log level
grep -c "INFO" .autocommit.log
grep -c "WARNING" .autocommit.log
grep -c "ERROR" .autocommit.log
```

### Log Rotation

For long-running instances, consider log rotation:

```bash
# Simple log rotation script
if [ -f .autocommit.log ] && [ $(stat -f%z .autocommit.log 2>/dev/null || stat -c%s .autocommit.log) -gt 10485760 ]; then
    mv .autocommit.log .autocommit.log.old
fi
```

## Troubleshooting

### Common Issues

#### 1. "Not a git repository" Error

**Problem**: Tool reports that the current directory is not a git repository.

**Solutions**:
- Ensure you're running the tool from within a git repository
- Check that `.git` directory exists: `ls -la .git`
- Initialize git repository if needed: `git init`

#### 2. "Git is not installed" Error

**Problem**: Git command is not found.

**Solutions**:
- Install git: `sudo apt-get install git` (Ubuntu/Debian) or `brew install git` (macOS)
- Verify git is in PATH: `which git`
- Check git version: `git --version`

#### 3. Permission Denied Errors

**Problem**: Cannot execute scripts or access files.

**Solutions**:
- Make scripts executable: `chmod +x autocommit.py autocommit`
- Check file permissions: `ls -la autocommit.py`
- Verify repository permissions: `ls -la .git`

#### 4. Hook Not Working

**Problem**: Post-commit hook doesn't trigger auto-commit.

**Solutions**:
- Check hook exists: `ls -la .git/hooks/post-commit`
- Make hook executable: `chmod +x .git/hooks/post-commit`
- Test hook manually: `.git/hooks/post-commit`
- Check Python path in hook: `which python3`

#### 5. Files Not Being Committed

**Problem**: Expected files are not being auto-committed.

**Solutions**:
- Check ignore patterns: `./autocommit --config`
- Verify file status: `git status --porcelain`
- Enable debug logging: Set `log_level = DEBUG` in config
- Check log file: `tail .autocommit.log`

#### 6. Too Many Commits

**Problem**: Tool creates too many small commits.

**Solutions**:
- Increase scan interval: `./autocommit --interval 60`
- Adjust `max_commit_size` in config
- Use `--once` mode instead of continuous
- Add more ignore patterns

### Debug Mode

Enable detailed debugging:

1. **Set debug level in config:**
   ```ini
   [general]
   log_level = DEBUG
   ```

2. **Run with debug output:**
   ```bash
   ./autocommit --once
   tail .autocommit.log
   ```

3. **Check git status manually:**
   ```bash
   git status --porcelain
   ```

### Getting Help

#### Check Configuration
```bash
./autocommit --config
```

#### Test Git Integration
```bash
git status --porcelain
git log --oneline -5
```

#### Verify Python Environment
```bash
python3 --version
python3 -c "import configparser, subprocess, pathlib; print('Dependencies OK')"
```

## Advanced Usage

### Custom Deployment Scenarios

#### Server Deployment

For server environments, consider:

```bash
# Create systemd service
cat > /etc/systemd/system/autocommit.service << EOF
[Unit]
Description=Git Auto-Commit Tool
After=network.target

[Service]
Type=simple
User=git
WorkingDirectory=/path/to/repo
ExecStart=/path/to/repo/autocommit
Restart=always

[Install]
WantedBy=multi-user.target
EOF

systemctl enable autocommit
systemctl start autocommit
```

#### Docker Integration

```dockerfile
FROM python:3.9-slim

RUN apt-get update && apt-get install -y git

WORKDIR /app
COPY autocommit.py config.py ./
RUN chmod +x autocommit.py

CMD ["python3", "autocommit.py"]
```

#### CI/CD Integration

```yaml
# GitHub Actions example
name: Auto-commit
on:
  push:
    branches: [main]

jobs:
  autocommit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Setup Python
        uses: actions/setup-python@v2
        with:
          python-version: '3.9'
      - name: Run auto-commit
        run: |
          python3 autocommit.py --once
          git push
```

### Integration with Other Tools

#### Pre-commit Hooks

Combine with pre-commit for code quality:

```yaml
# .pre-commit-config.yaml
repos:
  - repo: local
    hooks:
      - id: autocommit
        name: Auto-commit changes
        entry: python3 autocommit.py --once
        language: system
        pass_filenames: false
```

#### IDE Integration

##### VS Code

Create a task in `.vscode/tasks.json`:

```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Auto-commit once",
            "type": "shell",
            "command": "./autocommit --once",
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "silent",
                "focus": false,
                "panel": "shared"
            }
        }
    ]
}
```

##### Vim/Neovim

Add to your `.vimrc`:

```vim
" Auto-commit on save
autocmd BufWritePost * silent !./autocommit --once &
```

### Performance Optimization

#### Large Repositories

For repositories with many files:

```ini
[general]
max_commit_size = 5
interval = 10

[ignore]
patterns = .git/**,node_modules/**,dist/**,build/**,*.log,*.tmp
```

#### Network File Systems

When working with NFS or similar:

```ini
[general]
interval = 30  # Longer intervals
log_level = WARNING  # Reduce logging
```

## Security Considerations

### Sensitive Files

Always exclude sensitive files:

```ini
[ignore]
patterns = .env,.env.local,*.key,*.pem,config/secrets.yml,passwords.txt,*.p12,*.pfx
```

### Repository Access

- Ensure proper git repository permissions
- Use SSH keys for remote repositories
- Consider using `.gitignore` in addition to auto-commit ignore patterns

### Audit Trail

The tool maintains an audit trail through:
- Git commit history
- Log files (`.autocommit.log`)
- Configuration changes

### Best Practices

1. **Review commits regularly**: `git log --oneline`
2. **Use meaningful ignore patterns**: Don't commit sensitive data
3. **Monitor log files**: Check for errors and warnings
4. **Test in development**: Verify behavior before production use
5. **Backup configurations**: Keep `.autocommit.conf` in version control

## Examples

### Example 1: Basic Development Workflow

```bash
# Initial setup
cd my-project
git init
/path/to/autocommit/install.sh

# Create some files
echo "print('Hello')" > script.py
echo "# My Project" > README.md

# Manual commit of main changes
git add README.md
git commit -m "Initial project setup"

# Auto-commit runs via hook and commits script.py
# Check the result
git log --oneline
```

### Example 2: Continuous Monitoring

```bash
# Start continuous monitoring
./autocommit &
AUTOCOMMIT_PID=$!

# Work on your project
echo "def hello(): pass" >> script.py
sleep 6  # Wait for auto-commit

echo "class MyClass: pass" >> script.py
sleep 6  # Wait for auto-commit

# Check commits
git log --oneline -5

# Stop monitoring
kill $AUTOCOMMIT_PID
```

### Example 3: Custom Configuration

```bash
# Create custom config
cat > .autocommit.conf << EOF
[general]
enabled = true
interval = 15
log_level = DEBUG

[ignore]
patterns = .git/**,*.pyc,__pycache__/**,*.log,*.tmp,docs/build/**

[commit]
message_template_created = ✨ Added {filename}
message_template_modified = 🔧 Updated {filename}
include_path = true
EOF

# Test the configuration
./autocommit --config
./autocommit --once
```

### Example 4: Selective Ignoring

```bash
# Create files to test ignore patterns
mkdir -p temp logs build
echo "data" > temp/cache.tmp
echo "info" > logs/app.log
echo "binary" > build/app.exe
echo "source" > main.py

# Run auto-commit (only main.py should be committed)
./autocommit --once

# Verify
git log --oneline -1
git status
```

### Example 5: Integration with Make

```makefile
# Makefile
.PHONY: autocommit-once autocommit-start autocommit-stop

autocommit-once:
	./autocommit --once

autocommit-start:
	nohup ./autocommit > autocommit.out 2>&1 & echo $$! > autocommit.pid

autocommit-stop:
	@if [ -f autocommit.pid ]; then \
		kill `cat autocommit.pid` && rm autocommit.pid; \
		echo "Auto-commit stopped"; \
	else \
		echo "Auto-commit not running"; \
	fi

status:
	@if [ -f autocommit.pid ] && kill -0 `cat autocommit.pid` 2>/dev/null; then \
		echo "Auto-commit is running (PID: `cat autocommit.pid`)"; \
	else \
		echo "Auto-commit is not running"; \
	fi
```

## FAQ

### General Questions

**Q: Will this tool interfere with my normal git workflow?**
A: No, the tool is designed to complement your existing workflow. It only commits files that haven't been manually committed and runs after your manual commits.

**Q: Can I use this tool with remote repositories?**
A: Yes, but you'll need to push commits manually or set up automatic pushing. The tool only handles local commits.

**Q: What happens if I have merge conflicts?**
A: The tool will skip committing during merge conflicts. Resolve conflicts manually, then the tool will resume normal operation.

### Configuration Questions

**Q: How do I temporarily disable auto-commit?**
A: Set `enabled = false` in `.autocommit.conf` or remove/disable the git hook.

**Q: Can I use different commit message formats?**
A: Yes, customize the `message_template_*` options in the `[commit]` section of your config.

**Q: How do I ignore entire directories?**
A: Use patterns like `directory/**` in the ignore patterns list.

### Technical Questions

**Q: Does the tool work with git submodules?**
A: The tool works within each submodule independently. Run it in each submodule directory as needed.

**Q: Can I run multiple instances?**
A: It's not recommended. Use one instance per repository to avoid conflicts.

**Q: What happens if the tool crashes?**
A: The tool is designed to fail gracefully. Check the log file for error details and restart if needed.

### Performance Questions

**Q: Will this slow down my git operations?**
A: The tool has minimal impact on git performance. The post-commit hook runs quickly and doesn't block your workflow.

**Q: How much disk space do the logs use?**
A: Log files are typically small (< 1MB) unless debug logging is enabled. Consider log rotation for long-running instances.

**Q: Can I use this tool with large repositories?**
A: Yes, but consider adjusting the `max_commit_size` and `interval` settings for better performance.

---

This documentation covers all aspects of the Git Auto-Commit Tool. For additional help or to report issues, refer to the project repository or contact the maintainers.