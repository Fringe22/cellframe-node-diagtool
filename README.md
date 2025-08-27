# Cellframe Diagtool - Standalone Package

🔧 **Independent diagnostics tool for Cellframe Node**

This is the standalone version of Cellframe Diagtool, extracted from the main cellframe-node package for modular installation and independent updates.

## 📦 What's Inside

- **cellframe-diagtool** - Main diagnostic application with Qt5 GUI
- **cellframe-tray** - System tray integration for monitoring
- **Service files** - systemd/launchd integration for auto-start
- **Installation scripts** - Automated service registration

## 🚀 Quick Build

### Prerequisites
- Qt5 development libraries
- CMake 3.10+
- GCC/Clang compiler
- Standard build tools

### Build Commands
```bash
# Release build
./build-diagtool.sh release

# Debug build  
./build-diagtool.sh debug

# RelWithDebInfo build
./build-diagtool.sh rwd

# Cross-platform builds
./build-diagtool.sh release --target osx      # macOS (requires OSXCROSS)
./build-diagtool.sh release --target windows  # Windows (requires MinGW)
```

### Package Creation
```bash
# Create installable package
./pack-diagtool.sh release

# Result: build_diagtool_linux_release/cellframe-diagtool-1.0-0-amd64.deb
```

## 📋 Installation

### Linux (Debian/Ubuntu)
```bash
sudo dpkg -i cellframe-diagtool-1.0-0-amd64.deb

# Services will be automatically registered:
sudo systemctl status cellframe-diagtool
systemctl --user status cellframe-tray
```

### Manual Service Control
```bash
# System service (runs as daemon)
sudo systemctl [start|stop|restart|status] cellframe-diagtool

# User service (tray application)  
systemctl --user [start|stop|restart|status] cellframe-tray
```

## 🏗️ Architecture

### Installation Paths
- **Binary:** `/opt/cellframe-tools/bin/cellframe-diagtool`
- **Services:** `/opt/cellframe-tools/share/*.service`
- **Scripts:** `/opt/cellframe-tools/bin/install.sh`

### Dependencies
- Qt5Core, Qt5Widgets, Qt5Quick, Qt5Qml
- Standard C library
- systemd (Linux) / launchd (macOS)

## 🔄 CI/CD Pipeline

This project includes a complete GitLab CI/CD pipeline:

### Supported Platforms
- **Linux:** amd64, arm64, armhf
- **macOS:** amd64 (with OSXCROSS)
- **Windows:** amd64 (with MinGW)

### Build Stages
1. **Build** - Compile diagtool for each platform
2. **Package** - Create distribution packages
3. **Publish** - Deploy artifacts to repository

### Manual Pipeline Trigger
```bash
git push origin feature-branch  # Triggers full pipeline
```

## 🛠️ Development

### Project Structure
```
diagtool/
├── CellframeNodeDiagtool/     # Core diagnostic logic
├── CellframeNodeTray/         # Tray application
├── build-diagtool.sh          # Build automation
├── pack-diagtool.sh           # Packaging automation
├── standalone-CMakeLists.txt  # CMake configuration
├── *.service                  # systemd service files
└── .gitlab-ci.yml             # CI/CD pipeline
```

### Build System
- **CMake-based** with Qt5 integration
- **Cross-compilation** support via OSXCROSS/MinGW
- **Automatic dependency** detection
- **CPack integration** for package creation

## 🔧 Configuration

### Build Options
- `CMAKE_BUILD_TYPE`: Debug, Release, RelWithDebInfo
- `CMAKE_INSTALL_PREFIX`: `/opt/cellframe-tools`
- `CPACK_TARGET_ARCHITECTURE`: amd64, arm64, armhf

### Runtime Configuration
- Config files: Follow Cellframe Node configuration
- Log files: `journalctl -u cellframe-diagtool`
- Tray logs: `journalctl --user -u cellframe-tray`

## 📚 Related Projects

- **cellframe-node** - Main blockchain node software
- **cellframe-sdk** - Core development framework
- **dap-sdk** - Network and crypto libraries

## 🤝 Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature-name`
3. Make changes and test: `./build-diagtool.sh debug`
4. Create merge request to `develop` branch

## 📄 License

Licensed under the same terms as Cellframe Node project.

## 🔗 Links

- **Main Project:** https://gitlab.demlabs.net/cellframe/cellframe-node
- **Documentation:** https://docs.cellframe.net/
- **Support:** https://t.me/cellframe_dev_en

---

**Build Status:** [![pipeline status](https://gitlab.demlabs.net/cellframe/cellframe-node-diagtool/badges/develop/pipeline.svg)](https://gitlab.demlabs.net/cellframe/cellframe-node-diagtool/-/pipelines)

*Part of the Cellframe Network ecosystem*
