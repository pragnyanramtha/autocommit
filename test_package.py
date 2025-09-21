#!/usr/bin/env python3
"""
Simple test script to verify the git-autocommit package works correctly.
"""

import os
import sys
import tempfile
import subprocess
import shutil
from pathlib import Path

def run_command(cmd, cwd=None, check=True):
    """Run a command and return the result."""
    result = subprocess.run(
        cmd, 
        shell=True, 
        cwd=cwd, 
        capture_output=True, 
        text=True
    )
    if check and result.returncode != 0:
        print(f"Command failed: {cmd}")
        print(f"stdout: {result.stdout}")
        print(f"stderr: {result.stderr}")
        sys.exit(1)
    return result

def test_package():
    """Test the git-autocommit package."""
    print("🧪 Testing git-autocommit package...")
    
    # Create temporary directory
    with tempfile.TemporaryDirectory() as temp_dir:
        test_repo = Path(temp_dir) / "test_repo"
        test_repo.mkdir()
        
        print(f"📁 Created test repository: {test_repo}")
        
        # Initialize git repository
        run_command("git init", cwd=test_repo)
        run_command("git config user.email 'test@example.com'", cwd=test_repo)
        run_command("git config user.name 'Test User'", cwd=test_repo)
        
        print("✅ Initialized git repository")
        
        # Test autocommit command exists
        result = run_command("autocommit --version")
        print(f"✅ autocommit version: {result.stdout.strip()}")
        
        # Test setup hook
        run_command("autocommit --setup-hook", cwd=test_repo)
        hook_file = test_repo / ".git" / "hooks" / "post-commit"
        assert hook_file.exists(), "Git hook was not created"
        print("✅ Git hook installed successfully")
        
        # Test configuration
        result = run_command("autocommit --config", cwd=test_repo)
        assert "Enabled: True" in result.stdout, "Configuration not working"
        print("✅ Configuration working")
        
        # Create test file
        test_file = test_repo / "test.txt"
        test_file.write_text("Hello, World!")
        
        # Test auto-commit once
        run_command("autocommit --once", cwd=test_repo)
        
        # Check if commit was made
        result = run_command("git log --oneline", cwd=test_repo)
        assert "created test.txt" in result.stdout, "Auto-commit did not work"
        print("✅ Auto-commit working correctly")
        
        # Test ignore patterns
        log_file = test_repo / "test.log"
        log_file.write_text("This should be ignored")
        
        run_command("autocommit --once", cwd=test_repo)
        result = run_command("git status --porcelain", cwd=test_repo)
        assert "test.log" in result.stdout, "Log file should be untracked (ignored)"
        print("✅ Ignore patterns working")
        
        print("🎉 All tests passed!")

if __name__ == "__main__":
    test_package()