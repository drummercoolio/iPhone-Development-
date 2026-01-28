# iOS Development on Ubuntu - Complete Guide

This guide explains how to develop iPhone applications on Ubuntu Linux using cross-platform frameworks.

## Overview

While native iOS development requires macOS and Xcode, you can develop iOS apps on Ubuntu using cross-platform frameworks. This setup uses **Flutter** as the primary framework, which allows you to:

- Write code once, deploy to iOS and Android
- Develop and test on Ubuntu using Android emulators
- Build iOS versions using cloud CI/CD services

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    Your Ubuntu Development Machine              │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐ │
│  │   Flutter   │  │   VS Code   │  │   Android Emulator      │ │
│  │     SDK     │  │    IDE      │  │   (Local Testing)       │ │
│  └─────────────┘  └─────────────┘  └─────────────────────────┘ │
│                            │                                    │
│                            ▼                                    │
│                    ┌───────────────┐                           │
│                    │  Your App     │                           │
│                    │  Source Code  │                           │
│                    └───────────────┘                           │
│                            │                                    │
│              ┌─────────────┴─────────────┐                     │
│              ▼                           ▼                     │
└──────────────────────────────────────────────────────────────┘
               │                           │
               ▼                           ▼
    ┌─────────────────┐         ┌─────────────────┐
    │  GitHub Actions │         │  Local Android  │
    │  (macOS Runner) │         │     Build       │
    │  iOS Build      │         │                 │
    └─────────────────┘         └─────────────────┘
               │                           │
               ▼                           ▼
    ┌─────────────────┐         ┌─────────────────┐
    │   iOS App       │         │  Android App    │
    │   (.ipa)        │         │   (.apk)        │
    └─────────────────┘         └─────────────────┘
```

## What You Can Do Locally

| Task | Supported | Notes |
|------|-----------|-------|
| Write Flutter/Dart code | ✅ | Full support |
| Hot reload development | ✅ | With Android emulator |
| Run unit tests | ✅ | Full support |
| Run widget tests | ✅ | Full support |
| Run integration tests | ✅ | Android only |
| Build Android APK | ✅ | Full support |
| Build iOS app | ❌ | Requires macOS |
| Connect to physical iPhone | ⚠️ | Limited (read files only) |
| Deploy to App Store | ❌ | Requires macOS |

## What Requires macOS

- Compiling iOS binaries (`.ipa` files)
- Running iOS simulator
- Signing apps with Apple certificates
- Submitting to App Store

### Solutions for iOS Builds

1. **GitHub Actions (Recommended)** - Free tier includes macOS runners
2. **Codemagic** - CI/CD with generous free tier for Flutter
3. **MacinCloud** - Rent a cloud Mac
4. **MacStadium** - Dedicated Mac hosting
5. **Physical Mac** - For final builds and debugging

## Installation

### Quick Start

```bash
# Clone this repository
git clone <your-repo-url>
cd iPhone-Development-

# Run the setup script
./setup.sh

# Restart terminal or reload shell
source ~/.bashrc  # or ~/.zshrc
```

### Manual Installation

If you prefer manual installation, see [MANUAL_INSTALL.md](./MANUAL_INSTALL.md).

## Creating Your First App

### 1. Create a New Flutter Project

```bash
flutter create my_iphone_app
cd my_iphone_app
```

### 2. Run on Android Emulator

```bash
# Create an Android emulator
flutter emulators --create --name pixel_7

# Launch the emulator
flutter emulators --launch pixel_7

# Run your app
flutter run
```

### 3. Project Structure

```
my_iphone_app/
├── android/          # Android-specific code
├── ios/              # iOS-specific code (edited on macOS)
├── lib/              # Dart source code (main development)
│   └── main.dart     # App entry point
├── test/             # Unit and widget tests
├── pubspec.yaml      # Dependencies
└── README.md
```

## Development Workflow

### Daily Development (Ubuntu)

1. Write code in `lib/` directory
2. Test with Android emulator: `flutter run`
3. Use hot reload: Press `r` in terminal
4. Run tests: `flutter test`

### iOS Build (CI/CD)

1. Push code to GitHub
2. GitHub Actions builds iOS version
3. Download artifact or auto-deploy to TestFlight

## Setting Up CI/CD for iOS Builds

See the `.github/workflows/ios-build.yml` file for a complete GitHub Actions workflow.

### Required Secrets

Add these to your GitHub repository secrets:

| Secret | Description |
|--------|-------------|
| `APPLE_CERTIFICATE_BASE64` | Base64-encoded .p12 certificate |
| `APPLE_CERTIFICATE_PASSWORD` | Certificate password |
| `APPLE_PROVISIONING_PROFILE_BASE64` | Base64-encoded provisioning profile |
| `APPLE_TEAM_ID` | Your Apple Developer Team ID |

### Getting Apple Certificates

1. Enroll in [Apple Developer Program](https://developer.apple.com/programs/) ($99/year)
2. Create certificates in Apple Developer Portal
3. Create provisioning profile
4. Export and encode in Base64

## iOS Device Communication

### Connect iPhone to Ubuntu

```bash
# List connected devices
idevice_id -l

# Get device info
ideviceinfo

# View system logs
idevicesyslog

# Mount app documents
ifuse ~/iphone_mount
```

### Limitations

- Cannot install development apps without macOS signing
- Cannot run iOS simulator
- Read-only access to device files

## Recommended VS Code Extensions

- **Dart** - Dart language support
- **Flutter** - Flutter development tools
- **Awesome Flutter Snippets** - Code snippets
- **Bracket Pair Colorizer** - Better code readability
- **Error Lens** - Inline error display

## Troubleshooting

### Flutter doctor shows issues

```bash
# Run diagnostics
flutter doctor -v

# Upgrade Flutter
flutter upgrade

# Clean project
flutter clean
flutter pub get
```

### Android emulator won't start

```bash
# Check KVM support
egrep -c '(vmx|svm)' /proc/cpuinfo

# Enable KVM
sudo apt install qemu-kvm
sudo adduser $USER kvm
# Log out and back in
```

### libimobiledevice issues

```bash
# Restart usbmuxd
sudo systemctl restart usbmuxd

# Check device connection
lsusb | grep Apple
```

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language](https://dart.dev)
- [Apple Developer](https://developer.apple.com)
- [GitHub Actions for Flutter](https://github.com/subosito/flutter-action)
- [Codemagic CI/CD](https://codemagic.io)

## License

MIT License - See LICENSE file for details.
