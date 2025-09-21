.PHONY: build install clean test package upload help

# Default target
help:
	@echo "Git Auto-Commit Tool - Build Commands"
	@echo "====================================="
	@echo ""
	@echo "Available commands:"
	@echo "  build      - Build the package"
	@echo "  install    - Install locally for development"
	@echo "  clean      - Clean build artifacts"
	@echo "  test       - Run tests"
	@echo "  package    - Create distribution packages"
	@echo "  upload     - Upload to PyPI (requires credentials)"
	@echo "  deb        - Create Debian package"
	@echo "  rpm        - Create RPM package"
	@echo "  homebrew   - Generate Homebrew formula"
	@echo ""

# Build the package
build:
	python3 -m pip install --upgrade build
	python3 -m build

# Install locally for development
install:
	python3 -m pip install -e .

# Clean build artifacts
clean:
	rm -rf build/
	rm -rf dist/
	rm -rf *.egg-info/
	find . -type d -name __pycache__ -exec rm -rf {} +
	find . -type f -name "*.pyc" -delete

# Run tests
test:
	python3 -m pytest tests/ -v

# Create distribution packages
package: clean build

# Upload to PyPI
upload: package
	python3 -m pip install --upgrade twine
	python3 -m twine upload dist/*

# Create Debian package
deb:
	@echo "Creating Debian package..."
	mkdir -p debian/git-autocommit/DEBIAN
	mkdir -p debian/git-autocommit/usr/local/bin
	mkdir -p debian/git-autocommit/usr/share/doc/git-autocommit
	
	# Control file
	echo "Package: git-autocommit" > debian/git-autocommit/DEBIAN/control
	echo "Version: 1.0.0" >> debian/git-autocommit/DEBIAN/control
	echo "Section: devel" >> debian/git-autocommit/DEBIAN/control
	echo "Priority: optional" >> debian/git-autocommit/DEBIAN/control
	echo "Architecture: all" >> debian/git-autocommit/DEBIAN/control
	echo "Depends: python3 (>= 3.6), git" >> debian/git-autocommit/DEBIAN/control
	echo "Maintainer: Git Auto-Commit Contributors <autocommit@example.com>" >> debian/git-autocommit/DEBIAN/control
	echo "Description: Automatically commit new and modified files in git repositories" >> debian/git-autocommit/DEBIAN/control
	echo " A Python tool that monitors git repositories and automatically commits" >> debian/git-autocommit/DEBIAN/control
	echo " new and modified files with descriptive commit messages." >> debian/git-autocommit/DEBIAN/control
	
	# Copy files
	cp -r autocommit debian/git-autocommit/usr/local/lib/python3/dist-packages/
	cp README.md DOCUMENTATION.md LICENSE debian/git-autocommit/usr/share/doc/git-autocommit/
	
	# Create wrapper script
	echo '#!/bin/bash' > debian/git-autocommit/usr/local/bin/autocommit
	echo 'python3 -m autocommit.main "$$@"' >> debian/git-autocommit/usr/local/bin/autocommit
	chmod +x debian/git-autocommit/usr/local/bin/autocommit
	
	# Build package
	dpkg-deb --build debian/git-autocommit
	mv debian/git-autocommit.deb dist/git-autocommit_1.0.0_all.deb
	rm -rf debian/

# Create RPM package
rpm:
	@echo "Creating RPM package..."
	mkdir -p rpmbuild/{BUILD,RPMS,SOURCES,SPECS,SRPMS}
	
	# Create spec file
	cat > rpmbuild/SPECS/git-autocommit.spec << 'EOF'
Name:           git-autocommit
Version:        1.0.0
Release:        1%{?dist}
Summary:        Automatically commit new and modified files in git repositories
License:        MIT
URL:            https://github.com/yourusername/git-autocommit
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
Requires:       python3 >= 3.6, git

%description
A Python tool that monitors git repositories and automatically commits
new and modified files with descriptive commit messages.

%prep
%setup -q

%build
# Nothing to build

%install
mkdir -p %{buildroot}/usr/local/lib/python3/site-packages
mkdir -p %{buildroot}/usr/local/bin
mkdir -p %{buildroot}/usr/share/doc/%{name}

cp -r autocommit %{buildroot}/usr/local/lib/python3/site-packages/
cp README.md DOCUMENTATION.md LICENSE %{buildroot}/usr/share/doc/%{name}/

cat > %{buildroot}/usr/local/bin/autocommit << 'WRAPPER'
#!/bin/bash
python3 -m autocommit.main "$$@"
WRAPPER
chmod +x %{buildroot}/usr/local/bin/autocommit

%files
/usr/local/lib/python3/site-packages/autocommit
/usr/local/bin/autocommit
/usr/share/doc/%{name}

%changelog
* $(date "+%a %b %d %Y") Git Auto-Commit Contributors <autocommit@example.com> - 1.0.0-1
- Initial package
EOF
	
	# Create source tarball
	tar czf rpmbuild/SOURCES/git-autocommit-1.0.0.tar.gz --transform 's,^,git-autocommit-1.0.0/,' autocommit/ README.md DOCUMENTATION.md LICENSE
	
	# Build RPM
	rpmbuild --define "_topdir $(pwd)/rpmbuild" -ba rpmbuild/SPECS/git-autocommit.spec
	cp rpmbuild/RPMS/noarch/git-autocommit-1.0.0-1.*.rpm dist/
	rm -rf rpmbuild/

# Generate Homebrew formula
homebrew:
	@echo "Generating Homebrew formula..."
	mkdir -p dist
	cat > dist/git-autocommit.rb << 'EOF'
class GitAutocommit < Formula
  desc "Automatically commit new and modified files in git repositories"
  homepage "https://github.com/yourusername/git-autocommit"
  url "https://github.com/yourusername/git-autocommit/archive/v1.0.0.tar.gz"
  sha256 "REPLACE_WITH_ACTUAL_SHA256"
  license "MIT"

  depends_on "python@3.9"
  depends_on "git"

  def install
    libexec.install Dir["*"]
    (bin/"autocommit").write_env_script libexec/"autocommit/main.py", :PYTHONPATH => libexec
  end

  test do
    system "#{bin}/autocommit", "--version"
  end
end
EOF
	@echo "Homebrew formula created at dist/git-autocommit.rb"
	@echo "Update the SHA256 hash after uploading the source archive"