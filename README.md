# iPhone Development Environment for Ubuntu

Develop iOS applications on Ubuntu Linux using Flutter and cross-platform tools.

## Quick Start

```bash
# Run the setup script
./setup.sh

# Restart terminal, then create your first app
flutter create my_app
cd my_app
flutter run
```

## What's Included

- **Setup Script** (`setup.sh`) - Automated installation of:
  - Flutter SDK
  - Android SDK & Emulator
  - libimobiledevice (iOS device tools)
  - Development dependencies

- **Sample App** (`sample_app/`) - A working Flutter application

- **CI/CD Workflows** (`.github/workflows/`)
  - `ios-build.yml` - Build iOS apps using GitHub Actions
  - `android-build.yml` - Build Android apps

- **Documentation** (`docs/`)
  - Complete guide to iOS development on Ubuntu
  - Manual installation instructions

## Development Workflow

| Task | Where |
|------|-------|
| Write code | Ubuntu (local) |
| Test on Android | Ubuntu (local emulator) |
| Run unit tests | Ubuntu (local) |
| Build Android APK | Ubuntu (local) |
| Build iOS app | GitHub Actions (cloud) |
| Submit to App Store | Requires macOS |

## Requirements

- Ubuntu 20.04+ (tested on 24.04)
- 8GB+ RAM recommended
- 20GB+ free disk space
- Internet connection

## Documentation

See [docs/README.md](docs/README.md) for complete documentation.

## License

MIT License
