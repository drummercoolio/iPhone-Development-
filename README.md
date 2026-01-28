# iPhone Development Environment for Ubuntu

Develop iOS applications on Ubuntu Linux with two approaches:
1. **Flutter cross-platform** - Write code locally, build iOS in the cloud
2. **Docker macOS** - Run macOS in a container for full Xcode development

## Quick Start

### Option 1: Flutter Development (Cross-Platform)

```bash
# Run the setup script
./setup.sh

# Restart terminal, then create your first app
flutter create my_app
cd my_app
flutter run
```

### Option 2: Docker macOS (Full Xcode)

Run macOS in a Docker container for native iOS development:

```bash
# Run the Docker macOS setup
cd docker-macos
chmod +x setup-docker-macos.sh
./setup-docker-macos.sh

# Log out and back in, then start macOS
./start-macos.sh
```

See [Docker macOS Guide](docs/DOCKER_MACOS.md) for complete instructions.

## What's Included

### Flutter Development
- **Setup Script** (`setup.sh`) - Automated installation of:
  - Flutter SDK
  - Android SDK & Emulator
  - libimobiledevice (iOS device tools)
  - Development dependencies

- **Sample App** (`sample_app/`) - A working Flutter application

- **CI/CD Workflows** (`.github/workflows/`)
  - `ios-build.yml` - Build iOS apps using GitHub Actions
  - `android-build.yml` - Build Android apps

### Docker macOS
- **Setup Script** (`docker-macos/setup-docker-macos.sh`) - Installs:
  - Docker and Docker Compose
  - KVM virtualization
  - Docker-OSX images
  - Launch scripts

- **Docker Compose** (`docker-macos/docker-compose.yml`) - Configurations for:
  - Fresh macOS installation
  - Booting existing installation
  - Headless mode (VNC access)

## Development Workflow Comparison

| Task | Flutter Approach | Docker macOS |
|------|------------------|--------------|
| Write code | Ubuntu (local) | Ubuntu or macOS |
| Test on Android | Local emulator | Local emulator |
| Test on iOS Simulator | Not available | macOS container |
| Build Android APK | Local | Local |
| Build iOS app | GitHub Actions | macOS container |
| Debug on iPhone | Limited | Full support |
| Submit to App Store | Requires real Mac | macOS container* |

*Note: App Store submission works but may have limitations with virtualized environments.

## System Requirements

### Flutter Development
- Ubuntu 20.04+
- 8GB+ RAM
- 20GB+ free disk space

### Docker macOS
- Ubuntu 20.04+
- **16GB+ RAM** (8GB minimum)
- **100GB+ free SSD space**
- CPU with VT-x/AMD-V virtualization
- KVM support

Check virtualization support:
```bash
egrep -c '(vmx|svm)' /proc/cpuinfo  # Should return > 0
```

## Documentation

- [docs/README.md](docs/README.md) - Flutter development guide
- [docs/DOCKER_MACOS.md](docs/DOCKER_MACOS.md) - Docker macOS setup and usage
- [docs/MANUAL_INSTALL.md](docs/MANUAL_INSTALL.md) - Manual installation steps

## Legal Notice

Running macOS in a virtual environment requires compliance with Apple's Software License Agreement. The Docker macOS approach is intended for users who own Apple hardware.

## License

MIT License
