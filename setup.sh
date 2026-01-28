#!/bin/bash

# =============================================================================
# iPhone Development Environment Setup for Ubuntu
# =============================================================================
# This script sets up a cross-platform development environment for building
# iOS applications on Ubuntu using Flutter.
#
# Note: Final iOS builds and App Store submission still require access to
# macOS (via cloud services, VM, or physical Mac). This setup enables
# development, testing, and Android builds locally.
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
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

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_error "Please do not run this script as root. Run as normal user."
    exit 1
fi

echo "=============================================="
echo "  iPhone Development Environment Setup"
echo "  for Ubuntu"
echo "=============================================="
echo ""

# =============================================================================
# Update System
# =============================================================================
print_status "Updating system packages..."
sudo apt update && sudo apt upgrade -y

# =============================================================================
# Install Essential Development Tools
# =============================================================================
print_status "Installing essential development tools..."
sudo apt install -y \
    curl \
    git \
    wget \
    unzip \
    xz-utils \
    zip \
    libglu1-mesa \
    clang \
    cmake \
    ninja-build \
    pkg-config \
    libgtk-3-dev \
    liblzma-dev \
    libstdc++-12-dev \
    default-jdk \
    build-essential

# =============================================================================
# Install Flutter
# =============================================================================
print_status "Installing Flutter SDK..."

FLUTTER_VERSION="3.24.0"
FLUTTER_DIR="$HOME/development/flutter"

# Create development directory
mkdir -p "$HOME/development"

# Download and extract Flutter if not already installed
if [ ! -d "$FLUTTER_DIR" ]; then
    print_status "Downloading Flutter $FLUTTER_VERSION..."
    cd "$HOME/development"
    wget -q --show-progress "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
    print_status "Extracting Flutter..."
    tar xf "flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
    rm "flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
    print_success "Flutter installed to $FLUTTER_DIR"
else
    print_warning "Flutter already installed at $FLUTTER_DIR"
fi

# =============================================================================
# Install Android Studio & SDK (for Android builds and emulator)
# =============================================================================
print_status "Setting up Android development tools..."

ANDROID_SDK_DIR="$HOME/Android/Sdk"
CMDLINE_TOOLS_VERSION="11076708"

# Create Android SDK directory
mkdir -p "$ANDROID_SDK_DIR/cmdline-tools"

# Download command line tools if not present
if [ ! -d "$ANDROID_SDK_DIR/cmdline-tools/latest" ]; then
    print_status "Downloading Android command line tools..."
    cd /tmp
    wget -q --show-progress "https://dl.google.com/android/repository/commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip"
    unzip -q commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip
    mv cmdline-tools "$ANDROID_SDK_DIR/cmdline-tools/latest"
    rm commandlinetools-linux-${CMDLINE_TOOLS_VERSION}_latest.zip
    print_success "Android command line tools installed"
else
    print_warning "Android command line tools already installed"
fi

# =============================================================================
# Install libimobiledevice (iOS device communication)
# =============================================================================
print_status "Installing libimobiledevice for iOS device communication..."
sudo apt install -y \
    libimobiledevice6 \
    libimobiledevice-utils \
    ideviceinstaller \
    ifuse \
    usbmuxd

print_success "libimobiledevice installed"

# =============================================================================
# Install Node.js (for React Native alternative)
# =============================================================================
print_status "Installing Node.js..."
if ! command -v node &> /dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
    sudo apt install -y nodejs
    print_success "Node.js $(node --version) installed"
else
    print_warning "Node.js already installed: $(node --version)"
fi

# =============================================================================
# Install CocoaPods alternative tools
# =============================================================================
print_status "Installing Ruby (for CocoaPods when building on macOS)..."
sudo apt install -y ruby-full
print_success "Ruby installed"

# =============================================================================
# Configure Environment Variables
# =============================================================================
print_status "Configuring environment variables..."

# Create or update shell profile
SHELL_PROFILE="$HOME/.bashrc"
if [ -f "$HOME/.zshrc" ]; then
    SHELL_PROFILE="$HOME/.zshrc"
fi

# Add Flutter to PATH
if ! grep -q "flutter/bin" "$SHELL_PROFILE"; then
    cat >> "$SHELL_PROFILE" << 'EOF'

# =============================================================================
# iPhone Development Environment
# =============================================================================

# Flutter
export PATH="$HOME/development/flutter/bin:$PATH"

# Android SDK
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$ANDROID_HOME/emulator"

# Java
export JAVA_HOME=$(dirname $(dirname $(readlink -f $(which java))))
EOF
    print_success "Environment variables added to $SHELL_PROFILE"
else
    print_warning "Environment variables already configured"
fi

# Source the profile for current session
export PATH="$HOME/development/flutter/bin:$PATH"
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"

# =============================================================================
# Accept Android Licenses and Install SDK Components
# =============================================================================
print_status "Installing Android SDK components..."
yes | "$ANDROID_SDK_DIR/cmdline-tools/latest/bin/sdkmanager" --licenses > /dev/null 2>&1 || true
"$ANDROID_SDK_DIR/cmdline-tools/latest/bin/sdkmanager" \
    "platform-tools" \
    "platforms;android-34" \
    "build-tools;34.0.0" \
    "emulator" \
    "system-images;android-34;google_apis;x86_64" || print_warning "Some SDK components may have failed to install"

print_success "Android SDK components installed"

# =============================================================================
# Configure Flutter
# =============================================================================
print_status "Configuring Flutter..."

# Disable analytics
"$FLUTTER_DIR/bin/flutter" config --no-analytics > /dev/null 2>&1 || true

# Accept licenses
yes | "$FLUTTER_DIR/bin/flutter" doctor --android-licenses > /dev/null 2>&1 || true

# Pre-download development binaries
"$FLUTTER_DIR/bin/flutter" precache

print_success "Flutter configured"

# =============================================================================
# Install VS Code Extensions (if VS Code is installed)
# =============================================================================
if command -v code &> /dev/null; then
    print_status "Installing VS Code extensions..."
    code --install-extension Dart-Code.dart-code || true
    code --install-extension Dart-Code.flutter || true
    code --install-extension ms-vscode.cpptools || true
    print_success "VS Code extensions installed"
else
    print_warning "VS Code not found. Install recommended extensions manually:"
    echo "  - Dart-Code.dart-code"
    echo "  - Dart-Code.flutter"
fi

# =============================================================================
# Final Status Check
# =============================================================================
echo ""
echo "=============================================="
echo "  Setup Complete!"
echo "=============================================="
echo ""
print_status "Running Flutter doctor to verify installation..."
echo ""
"$FLUTTER_DIR/bin/flutter" doctor

echo ""
echo "=============================================="
echo "  Next Steps"
echo "=============================================="
echo ""
echo "1. Restart your terminal or run: source $SHELL_PROFILE"
echo ""
echo "2. Create a new Flutter project:"
echo "   flutter create my_ios_app"
echo "   cd my_ios_app"
echo "   flutter run"
echo ""
echo "3. For iOS builds, you'll need access to macOS. Options:"
echo "   - Use GitHub Actions with macOS runner (see .github/workflows/)"
echo "   - Use a cloud Mac service (MacinCloud, MacStadium)"
echo "   - Use a physical Mac for final builds"
echo ""
echo "4. Read the documentation in docs/README.md for more details"
echo ""
print_success "Happy coding!"
