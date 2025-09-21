#!/usr/bin/env python3
"""
Configuration management for Git Auto-Commit Tool
"""

import os
import configparser
from pathlib import Path
from typing import List, Dict, Any

class AutoCommitConfig:
    def __init__(self, repo_path: str = "."):
        self.repo_path = Path(repo_path).resolve()
        self.config_file = self.repo_path / ".autocommit.conf"
        self.config = configparser.ConfigParser()
        
        # Default configuration
        self.defaults = {
            'general': {
                'enabled': 'true',
                'interval': '5',
                'log_level': 'INFO',
                'max_commit_size': '10'
            },
            'ignore': {
                'patterns': '.git/**,*.pyc,__pycache__/**,*.log,*.tmp,.DS_Store,node_modules/**,*.swp,*.swo,*~'
            },
            'commit': {
                'message_template_created': 'created {filename}',
                'message_template_modified': 'modified {filename}',
                'message_template_deleted': 'deleted {filename}',
                'include_path': 'false'
            }
        }
        
        self.load_config()
    
    def load_config(self):
        """Load configuration from file or create with defaults."""
        if self.config_file.exists():
            try:
                self.config.read(self.config_file)
                # Ensure all default sections exist
                for section, options in self.defaults.items():
                    if not self.config.has_section(section):
                        self.config.add_section(section)
                    for key, value in options.items():
                        if not self.config.has_option(section, key):
                            self.config.set(section, key, value)
            except Exception as e:
                print(f"Warning: Could not load config file: {e}")
                self._create_default_config()
        else:
            self._create_default_config()
    
    def _create_default_config(self):
        """Create default configuration file."""
        for section, options in self.defaults.items():
            self.config.add_section(section)
            for key, value in options.items():
                self.config.set(section, key, value)
        self.save_config()
    
    def save_config(self):
        """Save configuration to file."""
        try:
            with open(self.config_file, 'w') as f:
                self.config.write(f)
        except Exception as e:
            print(f"Warning: Could not save config file: {e}")
    
    def get(self, section: str, key: str, fallback: Any = None) -> str:
        """Get a configuration value."""
        try:
            return self.config.get(section, key)
        except (configparser.NoSectionError, configparser.NoOptionError):
            return fallback
    
    def getboolean(self, section: str, key: str, fallback: bool = False) -> bool:
        """Get a boolean configuration value."""
        try:
            return self.config.getboolean(section, key)
        except (configparser.NoSectionError, configparser.NoOptionError, ValueError):
            return fallback
    
    def getint(self, section: str, key: str, fallback: int = 0) -> int:
        """Get an integer configuration value."""
        try:
            return self.config.getint(section, key)
        except (configparser.NoSectionError, configparser.NoOptionError, ValueError):
            return fallback
    
    def get_list(self, section: str, key: str, fallback: List[str] = None) -> List[str]:
        """Get a list configuration value (comma-separated)."""
        try:
            value = self.config.get(section, key)
            return [item.strip() for item in value.split(',') if item.strip()]
        except (configparser.NoSectionError, configparser.NoOptionError):
            return fallback or []
    
    @property
    def enabled(self) -> bool:
        return self.getboolean('general', 'enabled', True)
    
    @property
    def interval(self) -> int:
        return self.getint('general', 'interval', 5)
    
    @property
    def log_level(self) -> str:
        return self.get('general', 'log_level', 'INFO')
    
    @property
    def max_commit_size(self) -> int:
        return self.getint('general', 'max_commit_size', 10)
    
    @property
    def ignore_patterns(self) -> List[str]:
        return self.get_list('ignore', 'patterns', [])
    
    @property
    def message_template_created(self) -> str:
        return self.get('commit', 'message_template_created', 'created {filename}')
    
    @property
    def message_template_modified(self) -> str:
        return self.get('commit', 'message_template_modified', 'modified {filename}')
    
    @property
    def message_template_deleted(self) -> str:
        return self.get('commit', 'message_template_deleted', 'deleted {filename}')
    
    @property
    def include_path(self) -> bool:
        return self.getboolean('commit', 'include_path', False)
    
    def format_message(self, action: str, file_path: str) -> str:
        """Format commit message based on action and file path."""
        if action == 'created':
            template = self.message_template_created
        elif action == 'modified':
            template = self.message_template_modified
        elif action == 'deleted':
            template = self.message_template_deleted
        else:
            template = f"{action} {{filename}}"
        
        filename = os.path.basename(file_path)
        if self.include_path:
            filename = file_path
        
        return template.format(filename=filename)
