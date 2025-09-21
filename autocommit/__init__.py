"""
Git Auto-Commit Tool

A Python tool that automatically commits new and modified files in git repositories
with descriptive commit messages.
"""

__version__ = "1.0.0"
__author__ = "Git Auto-Commit Contributors"
__email__ = "autocommit@example.com"
__license__ = "MIT"

from .main import GitAutoCommit, main
from .config import AutoCommitConfig

__all__ = ["GitAutoCommit", "AutoCommitConfig", "main"]