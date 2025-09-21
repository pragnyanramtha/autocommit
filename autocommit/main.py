#!/usr/bin/env python3
"""
Git Auto-Commit Tool
Automatically commits new and modified files with descriptive commit messages.
"""

import os
import sys
import subprocess
import time
import hashlib
from pathlib import Path
from typing import Dict, Set, List
import argparse
import logging

# Import our configuration module
try:
    from .config import AutoCommitConfig
except ImportError:
    try:
        from config import AutoCommitConfig
    except ImportError:
        # Fallback if config module is not available
        class AutoCommitConfig:
            def __init__(self, repo_path: str = "."):
                self.repo_path = Path(repo_path).resolve()
                self.ignore_patterns = [
                    ".git/**", "*.pyc", "__pycache__/**", 
                    "*.log", "*.tmp", ".DS_Store", "node_modules/**"
                ]
                self.enabled = True
                self.interval = 5
                self.log_level = "INFO"
                self.max_commit_size = 10
                
            def format_message(self, action: str, file_path: str) -> str:
                filename = os.path.basename(file_path)
                return f"{action} {filename}"

class GitAutoCommit:
    def __init__(self, repo_path: str = ".", config: AutoCommitConfig = None):
        self.repo_path = Path(repo_path).resolve()
        self.config = config or AutoCommitConfig(repo_path)
        
        # File tracking
        self.file_hashes: Dict[str, str] = {}
        self.tracked_files: Set[str] = set()
        
        # Setup logging
        log_level = getattr(logging, self.config.log_level.upper(), logging.INFO)
        logging.basicConfig(
            level=log_level,
            format='%(asctime)s - %(levelname)s - %(message)s',
            handlers=[
                logging.FileHandler(self.repo_path / '.autocommit.log'),
                logging.StreamHandler()
            ]
        )
        self.logger = logging.getLogger(__name__)
        
        # Initialize git repo check
        if not self._is_git_repo():
            raise ValueError(f"Not a git repository: {self.repo_path}")
        
        if not self.config.enabled:
            self.logger.info("Auto-commit is disabled in configuration")
    
    def _is_git_repo(self) -> bool:
        """Check if the current directory is a git repository."""
        try:
            result = subprocess.run(
                ["git", "rev-parse", "--git-dir"],
                cwd=self.repo_path,
                capture_output=True,
                text=True
            )
            return result.returncode == 0
        except FileNotFoundError:
            self.logger.error("Git is not installed or not in PATH")
            return False
    
    def _should_ignore_file(self, file_path: str) -> bool:
        """Check if a file should be ignored based on ignore patterns."""
        for pattern in self.config.ignore_patterns:
            if self._match_pattern(file_path, pattern):
                return True
        return False
    
    def _match_pattern(self, file_path: str, pattern: str) -> bool:
        """Simple pattern matching for ignore patterns."""
        import fnmatch
        return fnmatch.fnmatch(file_path, pattern) or fnmatch.fnmatch(os.path.basename(file_path), pattern)
    
    def _get_file_hash(self, file_path: str) -> str:
        """Get SHA256 hash of a file."""
        try:
            with open(file_path, 'rb') as f:
                return hashlib.sha256(f.read()).hexdigest()
        except (IOError, OSError):
            return ""
    
    def _get_git_status(self) -> Dict[str, str]:
        """Get git status of all files."""
        try:
            result = subprocess.run(
                ["git", "status", "--porcelain"],
                cwd=self.repo_path,
                capture_output=True,
                text=True
            )
            
            status_map = {}
            for line in result.stdout.strip().split('\n'):
                if line:
                    status = line[:2]
                    file_path = line[3:]
                    status_map[file_path] = status
            return status_map
        except subprocess.CalledProcessError as e:
            self.logger.error(f"Failed to get git status: {e}")
            return {}
    
    def _commit_file(self, file_path: str, action: str) -> bool:
        """Commit a single file with appropriate message."""
        try:
            # Add the file
            subprocess.run(
                ["git", "add", file_path],
                cwd=self.repo_path,
                check=True
            )
            
            # Create commit message using config template
            commit_message = self.config.format_message(action, file_path)
            
            # Commit the file
            subprocess.run(
                ["git", "commit", "-m", commit_message],
                cwd=self.repo_path,
                check=True
            )
            
            self.logger.info(f"Committed: {commit_message}")
            return True
            
        except subprocess.CalledProcessError as e:
            self.logger.error(f"Failed to commit {file_path}: {e}")
            return False
    
    def _scan_and_commit(self):
        """Scan for changes and commit them."""
        git_status = self._get_git_status()
        
        for file_path, status in git_status.items():
            if self._should_ignore_file(file_path):
                continue
                
            full_path = self.repo_path / file_path
            
            # Check if file exists (might be deleted)
            if not full_path.exists():
                continue
            
            # Determine action based on git status
            if status.startswith('??'):  # Untracked file
                action = "created"
            elif status.startswith(' M') or status.startswith('M '):  # Modified
                action = "modified"
            elif status.startswith('A '):  # Added but not committed
                action = "created"
            else:
                continue
            
            # Commit the file
            self._commit_file(file_path, action)
    
    def run_once(self):
        """Run the auto-commit process once."""
        self.logger.info("Running auto-commit scan...")
        self._scan_and_commit()
    
    def run_continuous(self, interval: int = None):
        """Run the auto-commit process continuously."""
        if interval is None:
            interval = self.config.interval
        
        self.logger.info(f"Starting continuous auto-commit (interval: {interval}s)")
        
        try:
            while True:
                self._scan_and_commit()
                time.sleep(interval)
        except KeyboardInterrupt:
            self.logger.info("Auto-commit stopped by user")
        except Exception as e:
            self.logger.error(f"Auto-commit error: {e}")

def setup_git_hook(repo_path: str = "."):
    """Set up the git post-commit hook."""
    repo_path = Path(repo_path).resolve()
    hooks_dir = repo_path / ".git" / "hooks"
    hook_file = hooks_dir / "post-commit"
    
    # Create hooks directory if it doesn't exist
    hooks_dir.mkdir(parents=True, exist_ok=True)
    
    # Hook content
    hook_content = '''#!/bin/bash
# Git Auto-Commit post-commit hook
# Automatically runs autocommit after each manual commit

# Run autocommit once, suppress output to avoid interfering with git workflow
autocommit --once --repo "$(pwd)" >/dev/null 2>&1 || true

exit 0
'''
    
    # Write the hook
    with open(hook_file, 'w') as f:
        f.write(hook_content)
    
    # Make it executable
    hook_file.chmod(0o755)
    
    print(f"✅ Git hook installed at {hook_file}")

def main():
    parser = argparse.ArgumentParser(
        description="Git Auto-Commit Tool - Automatically commit new and modified files",
        epilog="Examples:\n"
               "  autocommit --once              # Run once and exit\n"
               "  autocommit                     # Run continuously\n"
               "  autocommit --setup-hook       # Install git hook\n"
               "  autocommit --config            # Show configuration\n",
        formatter_class=argparse.RawDescriptionHelpFormatter
    )
    parser.add_argument("--repo", default=".", help="Git repository path (default: current directory)")
    parser.add_argument("--once", action="store_true", help="Run once instead of continuously")
    parser.add_argument("--interval", type=int, help="Scan interval in seconds (overrides config)")
    parser.add_argument("--ignore", nargs="*", help="Additional ignore patterns")
    parser.add_argument("--config", action="store_true", help="Show current configuration")
    parser.add_argument("--setup-hook", action="store_true", help="Install git post-commit hook")
    parser.add_argument("--version", action="version", version="git-autocommit 1.0.0")
    
    args = parser.parse_args()
    
    try:
        # Handle setup-hook command
        if args.setup_hook:
            setup_git_hook(args.repo)
            print("\n🎉 Setup complete! Auto-commit will now run after each git commit.")
            print("💡 You can also run 'autocommit --once' manually anytime.")
            return
        
        config = AutoCommitConfig(args.repo)
        
        if args.config:
            print("Current Configuration:")
            print(f"  Enabled: {config.enabled}")
            print(f"  Interval: {config.interval}s")
            print(f"  Log Level: {config.log_level}")
            print(f"  Max Commit Size: {config.max_commit_size}")
            print(f"  Ignore Patterns: {', '.join(config.ignore_patterns)}")
            print(f"  Message Templates:")
            print(f"    Created: {config.message_template_created}")
            print(f"    Modified: {config.message_template_modified}")
            print(f"    Deleted: {config.message_template_deleted}")
            return
        
        auto_commit = GitAutoCommit(repo_path=args.repo, config=config)
        
        if not config.enabled:
            print("Auto-commit is disabled in configuration")
            print("Enable it by setting 'enabled = true' in .autocommit.conf")
            return
        
        if args.once:
            auto_commit.run_once()
        else:
            print("🚀 Starting continuous auto-commit...")
            print("💡 Press Ctrl+C to stop")
            auto_commit.run_continuous(args.interval)
            
    except ValueError as e:
        if "Not a git repository" in str(e):
            print("❌ Error: Not a git repository")
            print("💡 Make sure you're in a git repository directory")
            print("   Run 'git init' to initialize a new repository")
        else:
            print(f"❌ Error: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()