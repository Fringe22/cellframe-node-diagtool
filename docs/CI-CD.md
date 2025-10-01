# CI/CD Pipeline Documentation

## Overview

This document describes the GitLab CI/CD pipeline for Cellframe Node Diagtool that automatically builds packages for Linux, macOS, and Windows platforms.

## Pipeline Stages

### 1. Build Stage
- **Linux AMD64**: Builds using `demlabs/debian/amd64:qt5` image
- **macOS AMD64**: Cross-compiles using `demlabs/macos/amd64:qt5` with OSXCROSS
- **Windows AMD64**: Builds using `demlabs/windows/amd64:qt5` with Visual Studio

### 2. Test Stage
- Runs integration tests on Linux build
- Validates executable functionality
- Tests package installation

### 3. Package Stage
- Collects all platform packages
- Generates checksums
- Creates unified artifact collection

### 4. Deploy Stage
- **Development**: Manual deployment to dev environment
- **Production**: Manual deployment for tagged releases

## Docker Images

The pipeline uses specialized Docker images with pre-installed Qt5:

```yaml
# Linux build environment
image: demlabs/debian/amd64:qt5

# macOS cross-compilation environment  
image: demlabs/macos/amd64:qt5

# Windows build environment
image: demlabs/windows/amd64:qt5
```

## Build Artifacts

### Linux
- `cellframe-diagtool` - Executable binary
- `*.deb` - Debian package
- `*.rpm` - RPM package (if rpmbuild available)
- `*.tar.gz` - Source archive

### macOS
- `cellframe-diagtool` - Executable binary
- `*.pkg` - macOS installer package
- `*.tar.gz` - Source archive

### Windows
- `cellframe-diagtool.exe` - Executable binary
- `*.msi` - Windows installer
- `*.exe` - NSIS installer
- `*.zip` - Portable archive

## Pipeline Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `CMAKE_BUILD_TYPE` | Build configuration | `Release` |
| `ENABLE_PACKAGING` | Enable package creation | `ON` |
| `VERSION` | Build version | Git tag or commit SHA |
| `ARTIFACT_EXPIRE_TIME` | Artifact retention | `1 week` |

## Triggering Builds

### Automatic Triggers
- **Push to any branch**: Runs build and test stages
- **Merge requests**: Full pipeline execution
- **Tags**: Production deployment becomes available

### Manual Triggers
- **Development deployment**: Available on develop and feature branches
- **Production deployment**: Available only on tagged commits
- **Cleanup**: Removes old artifacts (scheduled job)

## Usage Examples

### Standard Development Workflow
```bash
# Create feature branch
git checkout -b feature/my-feature

# Make changes and commit
git add .
git commit -m "feat: add new feature"

# Push to trigger CI
git push origin feature/my-feature
```

### Release Workflow
```bash
# Create and push release tag
git tag -a v1.0.1 -m "Release version 1.0.1"
git push origin v1.0.1

# Manual production deployment becomes available in GitLab UI
```

## Build Configuration

### CMake Configuration
The pipeline uses consistent CMake configuration across platforms:

```bash
cmake .. \
  -DCMAKE_BUILD_TYPE=Release \
  -DENABLE_PACKAGING=ON \
  -DPROJECT_VERSION=${VERSION} \
  -DCMAKE_INSTALL_PREFIX=${INSTALL_PREFIX}
```

### Platform-Specific Settings

#### Linux
- Install prefix: `/usr`
- Systemd service: Enabled
- Package formats: DEB, RPM, TAR.GZ

#### macOS
- Install prefix: `/usr/local`
- Cross-compilation: OSXCROSS toolchain
- Package formats: PKG, TAR.GZ

#### Windows
- Install prefix: `C:/Program Files/Cellframe Diagtool`
- Compiler: Visual Studio 2019
- Package formats: MSI, EXE (NSIS), ZIP

## Testing

### Automated Tests
- Executable existence and permissions
- Basic functionality (help command)
- Configuration loading
- Package installation validation

### Manual Testing
After pipeline completion, manually test:
1. Download platform-specific packages
2. Install on target systems
3. Verify service integration
4. Test diagnostic functionality

## Troubleshooting

### Common Issues

#### Build Failures
- **Qt5 not found**: Verify Docker image has Qt5 development packages
- **CMake version**: Ensure CMake 3.16+ is available
- **Cross-compilation**: Check OSXCROSS configuration for macOS builds

#### Package Creation Failures
- **Missing dependencies**: Install platform-specific packaging tools
- **Permission errors**: Verify file permissions in Docker containers
- **Service files**: Check template file paths and substitutions

#### Artifact Collection Issues
- **Missing files**: Verify artifact paths in job definitions
- **Size limits**: Check GitLab instance artifact size limits
- **Retention**: Adjust `ARTIFACT_EXPIRE_TIME` as needed

### Debug Commands

```bash
# Local build testing
./build.sh --type Release --clean --package

# Docker image testing
docker run -it demlabs/debian/amd64:qt5 /bin/bash

# CMake configuration debug
cmake .. -DCMAKE_VERBOSE_MAKEFILE=ON
```

## Maintenance

### Regular Tasks
1. **Update Docker images**: Keep Qt5 and build tools current
2. **Review dependencies**: Update CMake and package requirements
3. **Clean artifacts**: Run cleanup jobs periodically
4. **Test releases**: Validate packages on target systems

### Version Updates
1. Update `PROJECT_VERSION` in CMakeLists.txt
2. Tag release: `git tag -a v1.x.x -m "Release v1.x.x"`
3. Push tag: `git push origin v1.x.x`
4. Monitor pipeline execution
5. Manually trigger production deployment

## Security Considerations

### Docker Images
- Use official or trusted base images
- Regular security updates
- Minimal package installation

### Artifacts
- Secure artifact storage
- Access control for production deployments
- Checksum verification for integrity

### Secrets Management
- Use GitLab CI/CD variables for sensitive data
- Mask sensitive variables in logs
- Rotate credentials regularly

## Performance Optimization

### Build Speed
- Parallel compilation: `--parallel $(nproc)`
- Docker layer caching
- Artifact caching between jobs

### Resource Usage
- Appropriate runner tags: `ci-polygon`
- Resource limits in Docker containers
- Cleanup of temporary files

## Monitoring

### Pipeline Metrics
- Build success/failure rates
- Build duration trends
- Artifact size monitoring

### Alerts
- Failed builds notification
- Long-running job alerts
- Artifact storage warnings

## Integration

### External Systems
- Package repositories (APT, YUM, Homebrew)
- Release management systems
- Monitoring and alerting platforms

### Webhooks
- Deployment notifications
- Status updates to external systems
- Integration with project management tools
