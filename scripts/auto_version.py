#!/usr/bin/env python3
"""
🚀 Universal Auto-Versioning Script for GitLab CI
=================================================

One script to rule them all! Just add this file to your project and it will:
- Auto-detect version file format (pyproject.toml, version.mk, package.json, VERSION, etc.)
- Increment version (patch by default)
- Commit and push changes back to repository
- Work with any GitLab CI setup

Usage in GitLab CI:
  python3 scripts/auto_version.py

Requirements:
- PROJECT_ACCESS_TOKEN variable in GitLab CI/CD settings
- Git configured in CI environment

Supported formats:
- pyproject.toml (Python projects)
- version.mk (Makefile projects)  
- package.json (Node.js projects)
- VERSION (plain text file)
- Custom formats via auto-detection

Author: GitLab CI Auto-Versioning System
License: MIT
"""

import os
import sys
import re
import json
import subprocess
from pathlib import Path
from typing import Optional, Tuple, Dict, Any


class VersionManager:
    """Universal version manager that auto-detects and handles different version file formats."""
    
    def __init__(self, project_root: str = "."):
        self.project_root = Path(project_root)
        self.version_file = None
        self.version_format = None
        self.current_version = None
        
    def detect_version_file(self) -> bool:
        """Auto-detect version file and format in the project."""
        
        # Priority order for version file detection
        candidates = [
            ("pyproject.toml", "pyproject"),
            ("version.mk", "makefile"),
            ("package.json", "json"),
            ("VERSION", "text"),
            ("version.txt", "text"),
            ("VERSION.txt", "text"),
        ]
        
        for filename, format_type in candidates:
            file_path = self.project_root / filename
            if file_path.exists():
                self.version_file = file_path
                self.version_format = format_type
                print(f"✅ Detected version file: {filename} (format: {format_type})")
                return True
                
        print("❌ No version file found. Supported files: pyproject.toml, version.mk, package.json, VERSION")
        return False
    
    def read_version(self) -> Optional[str]:
        """Read current version from the detected file."""
        
        if not self.version_file or not self.version_file.exists():
            return None
            
        try:
            content = self.version_file.read_text(encoding='utf-8')
            
            if self.version_format == "pyproject":
                # pyproject.toml: version = "1.2.3"
                match = re.search(r'version\s*=\s*["\']([0-9]+\.[0-9]+\.[0-9]+)["\']', content)
                
            elif self.version_format == "makefile":
                # version.mk: VERSION_PATCH = 3
                match = re.search(r'VERSION_PATCH\s*=\s*([0-9]+)', content)
                if match:
                    patch_version = int(match.group(1))
                    # Get major and minor from VERSION_MAJOR and VERSION_MINOR
                    major_match = re.search(r'VERSION_MAJOR\s*=\s*([0-9]+)', content)
                    minor_match = re.search(r'VERSION_MINOR\s*=\s*([0-9]+)', content)
                    if major_match and minor_match:
                        major = major_match.group(1)
                        minor = minor_match.group(1)
                        self.current_version = f"{major}.{minor}.{patch_version}"
                        return self.current_version
                return None
                
            elif self.version_format == "json":
                # package.json: "version": "1.2.3"
                data = json.loads(content)
                version = data.get("version")
                if version and re.match(r'^[0-9]+\.[0-9]+\.[0-9]+$', version):
                    self.current_version = version
                    return version
                return None
                
            elif self.version_format == "text":
                # VERSION: 1.2.3
                match = re.search(r'^([0-9]+\.[0-9]+\.[0-9]+)', content.strip())
                
            else:
                return None
                
            if match:
                self.current_version = match.group(1)
                return self.current_version
                
        except Exception as e:
            print(f"❌ Error reading version from {self.version_file}: {e}")
            
        return None
    
    def bump_version(self, bump_type: str = "patch") -> Optional[str]:
        """Increment version number."""
        
        if not self.current_version:
            return None
            
        try:
            major, minor, patch = map(int, self.current_version.split('.'))
            
            if bump_type == "major":
                major += 1
                minor = 0
                patch = 0
            elif bump_type == "minor":
                minor += 1
                patch = 0
            else:  # patch (default)
                patch += 1
                
            new_version = f"{major}.{minor}.{patch}"
            print(f"📈 Version bumped: {self.current_version} → {new_version}")
            return new_version
            
        except Exception as e:
            print(f"❌ Error bumping version: {e}")
            return None
    
    def write_version(self, new_version: str) -> bool:
        """Write new version to the file."""
        
        if not self.version_file:
            return False
            
        try:
            content = self.version_file.read_text(encoding='utf-8')
            
            if self.version_format == "pyproject":
                # Replace version = "1.2.3" with version = "new_version"
                new_content = re.sub(
                    r'(version\s*=\s*["\'])[0-9]+\.[0-9]+\.[0-9]+(["\'])',
                    f'\\g<1>{new_version}\\g<2>',
                    content
                )
                
            elif self.version_format == "makefile":
                # Update VERSION_PATCH = X with new patch version
                major, minor, patch = new_version.split('.')
                new_content = re.sub(
                    r'(VERSION_PATCH\s*=\s*)[0-9]+',
                    f'\\g<1>{patch}',
                    content
                )
                # Also update the simple VERSION = X.Y.Z line if it exists
                new_content = re.sub(
                    r'(VERSION\s*=\s*)[0-9]+\.[0-9]+\.[0-9]+',
                    f'\\g<1>{new_version}',
                    new_content
                )
                
            elif self.version_format == "json":
                # Update JSON version field
                data = json.loads(content)
                data["version"] = new_version
                new_content = json.dumps(data, indent=2, ensure_ascii=False) + '\n'
                
            elif self.version_format == "text":
                # Replace entire content with new version
                new_content = new_version + '\n'
                
            else:
                return False
                
            self.version_file.write_text(new_content, encoding='utf-8')
            print(f"✅ Version updated in {self.version_file.name}")
            return True
            
        except Exception as e:
            print(f"❌ Error writing version to {self.version_file}: {e}")
            return False


class GitManager:
    """Handle Git operations for version commits and pushes."""
    
    def __init__(self):
        self.setup_git_config()
        
    def setup_git_config(self):
        """Configure Git for CI environment."""
        commands = [
            ["git", "config", "--global", "user.email", "ci@demlabs.net"],
            ["git", "config", "--global", "user.name", "GitLab CI Auto Versioning"],
            ["git", "config", "--global", "push.default", "simple"]
        ]
        
        for cmd in commands:
            try:
                subprocess.run(cmd, check=True, capture_output=True)
            except subprocess.CalledProcessError as e:
                print(f"⚠️ Git config warning: {' '.join(cmd)} failed: {e}")
    
    def setup_remote_with_token(self) -> bool:
        """Setup Git remote URL with access token."""
        
        # Get required environment variables
        token = os.getenv('PROJECT_ACCESS_TOKEN')
        server_host = os.getenv('CI_SERVER_HOST')
        project_path = os.getenv('CI_PROJECT_PATH')
        
        if not all([token, server_host, project_path]):
            missing = []
            if not token: missing.append('PROJECT_ACCESS_TOKEN')
            if not server_host: missing.append('CI_SERVER_HOST')
            if not project_path: missing.append('CI_PROJECT_PATH')
            print(f"❌ Missing environment variables: {', '.join(missing)}")
            return False
            
        # Setup remote URL with token
        remote_url = f"https://oauth2:{token}@{server_host}/{project_path}.git"
        
        try:
            subprocess.run(
                ["git", "remote", "set-url", "origin", remote_url],
                check=True, capture_output=True
            )
            print("✅ Git remote configured with access token")
            return True
            
        except subprocess.CalledProcessError as e:
            print(f"❌ Failed to setup git remote: {e}")
            return False
    
    def commit_and_push(self, version_file: str, new_version: str, branch: str) -> bool:
        """Commit version changes and push to repository."""
        
        try:
            # Add version file
            subprocess.run(["git", "add", version_file], check=True, capture_output=True)
            
            # Commit changes
            commit_msg = f"ci: auto-bump version to {new_version} [skip ci]"
            subprocess.run(
                ["git", "commit", "-m", commit_msg],
                check=True, capture_output=True
            )
            print(f"✅ Changes committed: {commit_msg}")
            
            # Sync with remote to avoid conflicts
            print("🔄 Synchronizing with remote repository...")
            subprocess.run(
                ["git", "fetch", "origin", branch],
                check=True, capture_output=True
            )
            subprocess.run(
                ["git", "rebase", f"origin/{branch}"],
                check=True, capture_output=True
            )
            
            # Push changes
            subprocess.run(
                ["git", "push", "origin", f"HEAD:{branch}"],
                check=True, capture_output=True
            )
            print(f"✅ Changes pushed to {branch} branch")
            return True
            
        except subprocess.CalledProcessError as e:
            print(f"❌ Git operation failed: {e}")
            if e.stdout:
                print(f"stdout: {e.stdout.decode()}")
            if e.stderr:
                print(f"stderr: {e.stderr.decode()}")
            return False


def main():
    """Main function - Universal auto-versioning for GitLab CI."""
    
    print("🚀 Universal Auto-Versioning Script")
    print("=" * 50)
    
    # Get parameters
    bump_type = sys.argv[1] if len(sys.argv) > 1 else "patch"
    branch = os.getenv('CI_COMMIT_REF_NAME', 'master')
    
    print(f"📋 Branch: {branch}")
    print(f"📋 Bump type: {bump_type}")
    
    # Check if we should run (only on specified branches)
    allowed_branches = ['master', 'main']
    if branch not in allowed_branches:
        print(f"⏭️ Skipping version bump - not on allowed branch ({allowed_branches})")
        return 0
    
    # Initialize managers
    version_manager = VersionManager()
    git_manager = GitManager()
    
    # Step 1: Detect version file
    if not version_manager.detect_version_file():
        return 1
    
    # Step 2: Read current version
    current_version = version_manager.read_version()
    if not current_version:
        print("❌ Could not read current version")
        return 1
        
    print(f"📖 Current version: {current_version}")
    
    # Step 3: Bump version
    new_version = version_manager.bump_version(bump_type)
    if not new_version:
        print("❌ Could not bump version")
        return 1
    
    # Step 4: Write new version
    if not version_manager.write_version(new_version):
        print("❌ Could not write new version")
        return 1
    
    # Step 5: Setup Git remote
    if not git_manager.setup_remote_with_token():
        print("❌ Could not setup Git remote - check PROJECT_ACCESS_TOKEN")
        return 1
    
    # Step 6: Commit and push
    if not git_manager.commit_and_push(str(version_manager.version_file), new_version, branch):
        print("❌ Could not commit and push changes")
        return 1
    
    # Success!
    print("🎉 Version successfully updated and pushed!")
    print(f"NEW_VERSION={new_version}")
    
    # Create artifact for next CI stages
    try:
        with open("version.env", "w") as f:
            f.write(f"NEW_VERSION={new_version}\n")
        print("✅ Version artifact created: version.env")
    except Exception as e:
        print(f"⚠️ Could not create version artifact: {e}")
    
    return 0


if __name__ == "__main__":
    exit_code = main()
    sys.exit(exit_code)
