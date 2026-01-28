# Docker macOS for iPhone Development

Run macOS in a Docker container on Ubuntu for full Xcode and iOS development.

## Legal Notice

Running macOS in a virtual environment requires compliance with Apple's Software License Agreement. According to Apple's EULA, macOS may only be virtualized on Apple-branded hardware. This guide is intended for users who own Apple hardware and need a development environment.

## System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| CPU | Intel VT-x / AMD-V enabled | 8+ cores |
| RAM | 8 GB | 16+ GB |
| Storage | 80 GB free | 200+ GB SSD |
| OS | Ubuntu 20.04+ | Ubuntu 22.04/24.04 |

### Check Virtualization Support

```bash
# Should return a number > 0
egrep -c '(vmx|svm)' /proc/cpuinfo

# Verify KVM works
sudo apt install cpu-checker
kvm-ok
```

## Quick Start

### 1. Run the Setup Script

```bash
cd docker-macos
chmod +x setup-docker-macos.sh
./setup-docker-macos.sh
```

This script will:
- Install Docker and KVM
- Configure required permissions
- Pull the Docker-OSX image
- Create launch scripts

### 2. Log Out and Back In

Group permission changes require a new login session:

```bash
# Log out
exit
# Log back in, then verify
groups | grep -E "docker|kvm"
```

### 3. Start macOS

```bash
cd ~/docker-macos
./start-macos.sh
```

First run will boot the macOS installer. Follow the on-screen installation.

## Installation Walkthrough

### macOS Installation Steps

1. **Boot from Installer**: When the VM starts, you'll see the macOS boot picker
2. **Disk Utility**: First, open Disk Utility and erase the main disk (format as APFS)
3. **Install macOS**: Return to installer and select the erased disk
4. **Wait**: Installation takes 30-60 minutes
5. **Setup Assistant**: Complete the initial macOS setup
6. **Shutdown**: After setup, shutdown gracOS. The disk image is now saved.

### Install Xcode

After macOS is running:

1. Open **App Store**
2. Sign in with your Apple ID
3. Search for **Xcode** and install (15+ GB download)
4. After installation, open Terminal and run:
   ```bash
   sudo xcode-select --install
   sudo xcodebuild -license accept
   ```

### Enable SSH Access

For easier file transfer and remote access:

1. Open **System Settings** > **General** > **Sharing**
2. Enable **Remote Login**
3. From Ubuntu, connect with:
   ```bash
   ssh -p 50922 your-username@localhost
   ```

## Using Docker Compose

For more control, use the provided docker-compose.yml:

```bash
cd docker-macos

# First-time installation
docker compose up macos-install

# After installation, boot existing macOS
docker compose up macos

# Headless mode (VNC access)
docker compose up macos-headless
```

### Customizing Resources

Set environment variables before starting:

```bash
# Allocate more resources
export MACOS_RAM=16G
export MACOS_CPUS=8
docker compose up macos
```

## iPhone Development Workflow

### Connecting Your iPhone

1. Connect iPhone to Ubuntu via USB
2. The container is configured for USB passthrough
3. In macOS, trust the computer when prompted
4. Verify in Xcode: Window > Devices and Simulators

### File Sharing

The `shared` folder is mounted in macOS at `/mnt/shared`:

```bash
# From Ubuntu, copy files to shared folder
cp -r my-project ~/docker-macos/shared/

# In macOS, access at /mnt/shared/my-project
```

### Building iOS Apps

1. Open your project in Xcode
2. Select your connected iPhone as the target
3. Configure signing (requires Apple Developer account)
4. Build and run (Cmd + R)

## iOS Simulator

The iOS Simulator runs inside the macOS container:

1. In Xcode: Open Developer Tool > Simulator
2. Or run from Terminal:
   ```bash
   open -a Simulator
   ```
3. Performance depends on host resources

## Remote Development with VS Code

You can use VS Code on Ubuntu to edit code that runs in macOS:

### Option 1: Shared Folder

1. Keep your project in `~/docker-macos/shared/`
2. Edit on Ubuntu with VS Code
3. Build in macOS Xcode

### Option 2: Remote SSH

1. Install VS Code Remote - SSH extension
2. Add SSH config:
   ```
   Host macos-docker
     HostName localhost
     Port 50922
     User your-username
   ```
3. Connect: Remote-SSH > Connect to Host > macos-docker

## Troubleshooting

### Permission Denied on /dev/kvm

```bash
# Temporary fix
sudo chmod 666 /dev/kvm

# Permanent fix (already done by setup script)
sudo usermod -aG kvm $USER
# Then log out and back in
```

### Docker Permission Denied

```bash
sudo usermod -aG docker $USER
newgrp docker
# Or log out and back in
```

### Display Issues (X11)

```bash
# Allow Docker containers to access X11
xhost +local:docker

# If no display, use headless mode
./start-macos-headless.sh
# Connect via VNC to localhost:5999
```

### Slow Performance

1. **Check KVM**: Run `kvm-ok` to verify acceleration
2. **Allocate more resources**: Edit `start-macos.sh` to increase RAM/CPUs
3. **Use SSD**: macOS performs poorly on HDDs
4. **Close other VMs**: Only one KVM guest should use hardware acceleration

### iPhone Not Detected

```bash
# Check USB devices
lsusb | grep Apple

# Ensure USB passthrough is configured
# Edit start-macos.sh and update vendorid/productid if needed
```

### Network Issues in macOS

```bash
# Restart container with host networking
docker run --network host ...
```

## Advanced Configuration

### Persistent macOS Installation

Your macOS installation is saved to:
```
~/docker-macos/images/mac_hdd_ng.img
```

Back up this file to preserve your installation.

### Resize Disk Image

If you need more space:

```bash
# Increase image size (example: add 50GB)
qemu-img resize ~/docker-macos/images/mac_hdd_ng.img +50G

# Then in macOS, use Disk Utility to expand the partition
```

### Multiple macOS Versions

You can run different macOS versions:

```bash
# Pull different versions
docker pull sickcodes/docker-osx:ventura
docker pull sickcodes/docker-osx:monterey

# Create separate directories for each
```

### GPU Passthrough

For Metal development, you can pass through a GPU (advanced):

1. Enable IOMMU in BIOS
2. Configure VFIO on host
3. Use the `macos-gpu` profile in docker-compose

## Performance Tips

1. **Use an SSD**: Required for acceptable performance
2. **Allocate adequate RAM**: 8GB minimum, 16GB+ recommended
3. **Multiple CPU cores**: 4+ cores for Xcode compilation
4. **Disable Spotlight indexing**: In macOS, reduces disk I/O
5. **Use wired connection**: For iPhone debugging

## Security Considerations

- The container runs with `privileged: true` for hardware access
- SSH is exposed on port 50922 (change password from default)
- VNC has no password by default (add one for production use)
- Keep your macOS installation updated

## Useful Commands

```bash
# Check running containers
docker ps

# Stop macOS container
docker stop macos-dev

# View container logs
docker logs macos-dev

# Enter container shell
docker exec -it macos-dev bash

# Clean up unused images
docker system prune
```

## Resources

- [Docker-OSX Project](https://github.com/sickcodes/Docker-OSX)
- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [Xcode Help](https://help.apple.com/xcode/)
