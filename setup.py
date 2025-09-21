#!/usr/bin/env python3
"""
Setup script for Git Auto-Commit Tool
"""

from setuptools import setup, find_packages
import os

# Read the README file for long description
def read_readme():
    with open("README.md", "r", encoding="utf-8") as fh:
        return fh.read()

# Read version from a version file
def get_version():
    version_file = os.path.join(os.path.dirname(__file__), "autocommit", "__version__.py")
    if os.path.exists(version_file):
        with open(version_file, "r") as f:
            exec(f.read())
            return locals()["__version__"]
    return "1.0.0"

setup(
    name="git-autocommit",
    version=get_version(),
    author="Git Auto-Commit Contributors",
    author_email="autocommit@example.com",
    description="Automatically commit new and modified files in git repositories",
    long_description=read_readme(),
    long_description_content_type="text/markdown",
    url="https://github.com/yourusername/git-autocommit",
    packages=find_packages(),
    classifiers=[
        "Development Status :: 4 - Beta",
        "Intended Audience :: Developers",
        "Topic :: Software Development :: Version Control :: Git",
        "License :: OSI Approved :: MIT License",
        "Programming Language :: Python :: 3",
        "Programming Language :: Python :: 3.6",
        "Programming Language :: Python :: 3.7",
        "Programming Language :: Python :: 3.8",
        "Programming Language :: Python :: 3.9",
        "Programming Language :: Python :: 3.10",
        "Programming Language :: Python :: 3.11",
        "Operating System :: OS Independent",
        "Environment :: Console",
    ],
    python_requires=">=3.6",
    install_requires=[
        # No external dependencies - uses only stdlib
    ],
    entry_points={
        "console_scripts": [
            "autocommit=autocommit.main:main",
            "git-autocommit=autocommit.main:main",
        ],
    },
    include_package_data=True,
    package_data={
        "autocommit": ["templates/*"],
    },
    keywords="git automation commit version-control development-tools",
    project_urls={
        "Bug Reports": "https://github.com/yourusername/git-autocommit/issues",
        "Source": "https://github.com/yourusername/git-autocommit",
        "Documentation": "https://github.com/yourusername/git-autocommit/blob/main/DOCUMENTATION.md",
    },
)