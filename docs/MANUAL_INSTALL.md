# Manual Installation Guide

If you prefer to install components manually, follow these steps.

## Prerequisites

Update your system first:

```bash
sudo apt update && sudo apt upgrade -y
```

## 1. Install Development Tools

```bash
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
```

## 2. Install Flutter

### Download Flutter SDK

```bash
# Create development directory
mkdir -p ~/development
cd ~/development

# Download Flutter (check https://flutter.dev for latest version)
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.0-stable.tar.xz

# Extract
tar xf flutter_linux_3.24.0-stable.tar.xz

# Clean up
rm flutter_linux_3.24.0-stable.tar.xz
```

### Add to PATH

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
```

Reload shell:

```bash
source ~/.bashrc
```

### Verify Installation

```bash
flutter --version
flutter doctor
```

## 3. Install Android SDK

### Download Command Line Tools

```bash
# Create SDK directory
mkdir -p ~/Android/Sdk/cmdline-tools

# Download
cd /tmp
wget https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip

# Extract
unzip commandlinetools-linux-11076708_latest.zip
mv cmdline-tools ~/Android/Sdk/cmdline-tools/latest

# Clean up
rm commandlinetools-linux-11076708_latest.zip
```

### Configure Environment

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$ANDROID_HOME/emulator"
```

### Install SDK Components

```bash
# Accept licenses
yes | sdkmanager --licenses

# Install required components
sdkmanager "platform-tools"
sdkmanager "platforms;android-34"
sdkmanager "build-tools;34.0.0"
sdkmanager "emulator"
sdkmanager "system-images;android-34;google_apis;x86_64"
```

## 4. Install iOS Device Tools

```bash
sudo apt install -y \
    libimobiledevice6 \
    libimobiledevice-utils \
    ideviceinstaller \
    ifuse \
    usbmuxd
```

## 5. Install Node.js (Optional)

For React Native development:

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
```

## 6. Install VS Code (Optional)

```bash
# Download and install
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
sudo install -D -o root -g root -m 644 packages.microsoft.gpg /etc/apt/keyrings/packages.microsoft.gpg
sudo sh -c 'echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list'
sudo apt update
sudo apt install code

# Install extensions
code --install-extension Dart-Code.dart-code
code --install-extension Dart-Code.flutter
```

## 7. Configure Flutter

```bash
# Accept Android licenses
flutter doctor --android-licenses

# Disable analytics (optional)
flutter config --no-analytics

# Pre-download binaries
flutter precache
```

## 8. Verify Complete Installation

```bash
flutter doctor -v
```

You should see checkmarks for:
- Flutter
- Android toolchain
- Linux toolchain

iOS toolchain will show issues (expected on Linux).

## Creating Android Emulator

```bash
# Create emulator
avdmanager create avd -n pixel_7 -k "system-images;android-34;google_apis;x86_64" -d pixel_7

# Or use Flutter command
flutter emulators --create --name pixel_7

# Launch emulator
flutter emulators --launch pixel_7
```

## KVM Setup (for Emulator Performance)

```bash
# Check CPU virtualization support
egrep -c '(vmx|svm)' /proc/cpuinfo
# Should return a number > 0

# Install KVM
sudo apt install qemu-kvm

# Add user to kvm group
sudo adduser $USER kvm

# Log out and back in for changes to take effect
```
