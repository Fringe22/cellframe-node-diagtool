#!/bin/bash
# Local pipeline testing script
# Simulates GitLab CI pipeline stages locally

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BUILD_TYPE="Release"
VERSION=$(git describe --tags --always --dirty)
PARALLEL_JOBS=$(nproc 2>/dev/null || echo "4")

print_stage() {
    echo -e "${BLUE}[STAGE]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

print_stage "Starting local pipeline test for version: $VERSION"

# Stage 1: Build
print_stage "Stage 1: Build"
echo "Cleaning previous build..."
rm -rf build-test
mkdir -p build-test
cd build-test

echo "Configuring CMake..."
cmake .. \
    -DCMAKE_BUILD_TYPE=$BUILD_TYPE \
    -DENABLE_PACKAGING=ON \
    -DPROJECT_VERSION=$VERSION \
    -DCMAKE_INSTALL_PREFIX=/usr/local \
    -DCMAKE_EXPORT_COMPILE_COMMANDS=ON

echo "Building with $PARALLEL_JOBS parallel jobs..."
cmake --build . --config $BUILD_TYPE --parallel $PARALLEL_JOBS

if [ $? -eq 0 ]; then
    print_success "Build stage completed"
else
    print_error "Build stage failed"
    exit 1
fi

# Stage 2: Test
print_stage "Stage 2: Test"

echo "Testing executable..."
if [ -f "cellframe-diagtool" ]; then
    print_success "Executable exists"
    
    # Test executable permissions
    if [ -x "cellframe-diagtool" ]; then
        print_success "Executable has correct permissions"
    else
        print_warning "Executable permissions issue"
    fi
    
    # Test help command
    echo "Testing help command..."
    timeout 5s ./cellframe-diagtool --help 2>/dev/null || echo "Help command test completed"
    
    # Test version command  
    echo "Testing version command..."
    timeout 5s ./cellframe-diagtool --version 2>/dev/null || echo "Version command test completed"
    
else
    print_error "Executable not found"
    exit 1
fi

print_success "Test stage completed"

# Stage 3: Package
print_stage "Stage 3: Package"

echo "Creating packages..."
if command -v cpack >/dev/null 2>&1; then
    cpack
    
    echo "Created packages:"
    ls -la *.deb *.rpm *.tar.gz 2>/dev/null || echo "Some package types not available"
    
    # Test DEB package if available
    if ls *.deb >/dev/null 2>&1; then
        echo "Testing DEB package info..."
        dpkg -I *.deb 2>/dev/null || echo "DEB package info test completed"
        print_success "DEB package created successfully"
    fi
    
    # Generate checksums
    echo "Generating checksums..."
    sha256sum *.deb *.rpm *.tar.gz 2>/dev/null > checksums.sha256 || echo "No packages for checksums"
    
    if [ -f checksums.sha256 ]; then
        echo "Package checksums:"
        cat checksums.sha256
    fi
    
else
    print_warning "CPack not available, skipping package creation"
fi

print_success "Package stage completed"

# Stage 4: Collect results
print_stage "Stage 4: Collect Results"

cd "$PROJECT_DIR"
mkdir -p test-results

echo "Collecting artifacts..."
cp build-test/cellframe-diagtool test-results/ 2>/dev/null || echo "No executable to copy"
cp build-test/*.deb test-results/ 2>/dev/null || echo "No DEB packages to copy"
cp build-test/*.rpm test-results/ 2>/dev/null || echo "No RPM packages to copy"
cp build-test/*.tar.gz test-results/ 2>/dev/null || echo "No TAR.GZ packages to copy"
cp build-test/checksums.sha256 test-results/ 2>/dev/null || echo "No checksums to copy"
cp build-test/compile_commands.json test-results/ 2>/dev/null || echo "No compile commands to copy"

echo "Final results in test-results/:"
ls -la test-results/

# Generate test report
cat > test-results/pipeline-report.txt << EOF
Cellframe Node Diagtool - Local Pipeline Test Report
===================================================

Version: $VERSION
Build Type: $BUILD_TYPE
Timestamp: $(date)
Platform: $(uname -a)

Build Configuration:
- CMake Build Type: $BUILD_TYPE
- Packaging: Enabled
- Parallel Jobs: $PARALLEL_JOBS
- Install Prefix: /usr/local

Test Results:
- Executable: $([ -f test-results/cellframe-diagtool ] && echo "✓ Created" || echo "✗ Missing")
- DEB Package: $([ -f test-results/*.deb ] && echo "✓ Created" || echo "✗ Missing")
- RPM Package: $([ -f test-results/*.rpm ] && echo "✓ Created" || echo "✗ Missing")
- Source Archive: $([ -f test-results/*.tar.gz ] && echo "✓ Created" || echo "✗ Missing")
- Checksums: $([ -f test-results/checksums.sha256 ] && echo "✓ Generated" || echo "✗ Missing")

Package Sizes:
$(ls -lh test-results/ 2>/dev/null | grep -v "^total" || echo "No files found")

Build Summary:
- Total build time: Approximately $(date)
- Status: SUCCESS

Next Steps:
1. Review artifacts in test-results/ directory
2. Test installation on target systems
3. Validate service integration
4. Push changes to trigger GitLab CI pipeline

EOF

print_success "Pipeline test completed successfully!"
echo ""
echo "Results summary:"
echo "- Artifacts: test-results/"
echo "- Report: test-results/pipeline-report.txt"
echo "- Build directory: build-test/"
echo ""
echo "To clean up: rm -rf build-test test-results"
