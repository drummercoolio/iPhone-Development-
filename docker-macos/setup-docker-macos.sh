#!/bin/bash

# =============================================================================
# Docker macOS Setup for iPhone Development on Ubuntu
# =============================================================================
# This script sets up Docker-OSX to run macOS in a container for Xcode and
# iOS development. Uses sickcodes/Docker-OSX project.
#
# LEGAL NOTICE: Running macOS in a virtual environment requires compliance
# with Apple's Software License Agreement. You should own Apple hardware.
# This is intended for legitimate development purposes only.
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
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

print_header() {
    echo -e "${CYAN}$1${NC}"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_error "Please do not run this script as root. Run as normal user."
    exit 1
fi

echo ""
print_header "=============================================="
print_header "  Docker macOS Setup for iPhone Development"
print_header "=============================================="
echo ""

# =============================================================================
# Check System Requirements
# =============================================================================
print_status "Checking system requirements..."

# Check CPU virtualization support
if [ $(egrep -c '(vmx|svm)' /proc/cpuinfo) -eq 0 ]; then
    print_error "CPU virtualization (VT-x/AMD-V) not detected!"
    print_error "Enable virtualization in BIOS/UEFI settings."
    exit 1
fi
print_success "CPU virtualization supported"

# Check available RAM (recommend 16GB+)
TOTAL_RAM_GB=$(free -g | awk '/^Mem:/{print $2}')
if [ "$TOTAL_RAM_GB" -lt 8 ]; then
    print_error "Insufficient RAM. Minimum 8GB required, 16GB+ recommended."
    print_error "Detected: ${TOTAL_RAM_GB}GB"
    exit 1
elif [ "$TOTAL_RAM_GB" -lt 16 ]; then
    print_warning "Detected ${TOTAL_RAM_GB}GB RAM. 16GB+ recommended for smooth operation."
else
    print_success "RAM: ${TOTAL_RAM_GB}GB detected"
fi

# Check available disk space (need at least 80GB free)
FREE_SPACE_GB=$(df -BG / | awk 'NR==2 {print $4}' | sed 's/G//')
if [ "$FREE_SPACE_GB" -lt 80 ]; then
    print_warning "Low disk space: ${FREE_SPACE_GB}GB free. Recommend 100GB+ for macOS + Xcode."
else
    print_success "Disk space: ${FREE_SPACE_GB}GB free"
fi

# =============================================================================
# Install Dependencies
# =============================================================================
print_status "Installing system dependencies..."

sudo apt update
sudo apt install -y \
    qemu-kvm \
    libvirt-daemon-system \
    libvirt-clients \
    bridge-utils \
    virtinst \
    virt-manager \
    cpu-checker \
    libguestfs-tools \
    p7zip-full \
    wget \
    curl \
    git \
    x11-apps

print_success "System dependencies installed"

# =============================================================================
# Verify KVM
# =============================================================================
print_status "Verifying KVM installation..."

if ! kvm-ok > /dev/null 2>&1; then
    print_error "KVM is not properly configured"
    exit 1
fi
print_success "KVM is working"

# =============================================================================
# Install Docker
# =============================================================================
print_status "Installing Docker..."

if ! command -v docker &> /dev/null; then
    # Remove old versions
    sudo apt remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

    # Install prerequisites
    sudo apt install -y \
        ca-certificates \
        curl \
        gnupg \
        lsb-release

    # Add Docker's official GPG key
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

    # Set up the repository
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Install Docker Engine
    sudo apt update
    sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

    print_success "Docker installed"
else
    print_warning "Docker already installed: $(docker --version)"
fi

# =============================================================================
# Configure User Permissions
# =============================================================================
print_status "Configuring user permissions..."

# Add user to required groups
sudo usermod -aG docker $USER 2>/dev/null || true
sudo usermod -aG kvm $USER 2>/dev/null || true
sudo usermod -aG libvirt $USER 2>/dev/null || true

print_success "User added to docker, kvm, and libvirt groups"

# =============================================================================
# Configure KVM for Docker-OSX
# =============================================================================
print_status "Configuring KVM permissions..."

# Set permissions for /dev/kvm
sudo chmod 666 /dev/kvm 2>/dev/null || true

# Create udev rule for persistent permissions
sudo tee /etc/udev/rules.d/99-kvm.rules > /dev/null << 'EOF'
KERNEL=="kvm", GROUP="kvm", MODE="0666"
EOF

print_success "KVM permissions configured"

# =============================================================================
# Create Docker macOS Directory Structure
# =============================================================================
print_status "Creating directory structure..."

MACOS_DIR="$HOME/docker-macos"
mkdir -p "$MACOS_DIR"/{images,shared,xcode-projects}

print_success "Directory structure created at $MACOS_DIR"

# =============================================================================
# Pull Docker-OSX Images
# =============================================================================
print_status "Pulling Docker-OSX images (this may take a while)..."

# Start docker service
sudo systemctl start docker
sudo systemctl enable docker

# Use newgrp to apply group membership in current session
echo ""
print_warning "NOTE: You may need to log out and back in for group changes to take effect."
print_warning "If docker commands fail, run: newgrp docker"
echo ""

# Try to pull the image (may fail if user needs to relogin)
if groups | grep -q docker || [ -w /var/run/docker.sock ]; then
    print_status "Pulling macOS Sonoma image..."
    docker pull sickcodes/docker-osx:sonoma || {
        print_warning "Could not pull image. Please run after relogin:"
        echo "  docker pull sickcodes/docker-osx:sonoma"
    }
else
    print_warning "Docker group not yet active. After relogin, run:"
    echo "  docker pull sickcodes/docker-osx:sonoma"
fi

# =============================================================================
# Create Launch Scripts
# =============================================================================
print_status "Creating launch scripts..."

# Main launcher script
cat > "$MACOS_DIR/start-macos.sh" << 'LAUNCHER_EOF'
#!/bin/bash

# =============================================================================
# macOS Docker Launcher
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Configuration (customize these)
RAM="8G"          # RAM allocation (8G minimum, 16G recommended)
CPUS="4"          # CPU cores to allocate
DISK_SIZE="128G"  # Virtual disk size for macOS

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Starting macOS container...${NC}"
echo "RAM: $RAM | CPUs: $CPUS | Display: Host X11"
echo ""

# Check for existing disk image
if [ -f "$SCRIPT_DIR/images/mac_hdd_ng.img" ]; then
    echo -e "${GREEN}Using existing macOS installation...${NC}"
    docker run -it \
        --device /dev/kvm \
        -p 50922:10022 \
        -v "$SCRIPT_DIR/images/mac_hdd_ng.img:/image" \
        -v "$SCRIPT_DIR/shared:/mnt/shared" \
        -e "DISPLAY=${DISPLAY:-:0}" \
        -v /tmp/.X11-unix:/tmp/.X11-unix \
        -e RAM="$RAM" \
        -e CPUS="$CPUS" \
        -e EXTRA="-usb -device usb-host,vendorid=0x05ac,productid=0x12a8" \
        sickcodes/docker-osx:naked
else
    echo -e "${GREEN}Starting fresh macOS installation...${NC}"
    echo "This will download and install macOS. This takes 30-60 minutes."
    echo ""

    docker run -it \
        --device /dev/kvm \
        -p 50922:10022 \
        -v "$SCRIPT_DIR/images:/images" \
        -v "$SCRIPT_DIR/shared:/mnt/shared" \
        -e "DISPLAY=${DISPLAY:-:0}" \
        -v /tmp/.X11-unix:/tmp/.X11-unix \
        -e RAM="$RAM" \
        -e CPUS="$CPUS" \
        -e GENERATE_UNIQUE="true" \
        -e MASTER_PLIST_URL="https://raw.githubusercontent.com/sickcodes/osx-serial-generator/master/config-custom-sonoma.plist" \
        sickcodes/docker-osx:sonoma
fi
LAUNCHER_EOF

chmod +x "$MACOS_DIR/start-macos.sh"

# Headless mode launcher (for running without display)
cat > "$MACOS_DIR/start-macos-headless.sh" << 'HEADLESS_EOF'
#!/bin/bash

# =============================================================================
# macOS Docker Headless Launcher (VNC Access)
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

RAM="8G"
CPUS="4"

echo "Starting macOS in headless mode..."
echo "Connect via VNC to localhost:5999"
echo "SSH available at localhost:50922"
echo ""

docker run -it \
    --device /dev/kvm \
    -p 50922:10022 \
    -p 5999:5999 \
    -v "$SCRIPT_DIR/images/mac_hdd_ng.img:/image" \
    -v "$SCRIPT_DIR/shared:/mnt/shared" \
    -e RAM="$RAM" \
    -e CPUS="$CPUS" \
    -e "DISPLAY=${DISPLAY:-:0}" \
    -e EXTRA="-vnc 0.0.0.0:99,password=off" \
    sickcodes/docker-osx:naked
HEADLESS_EOF

chmod +x "$MACOS_DIR/start-macos-headless.sh"

# SSH connection helper
cat > "$MACOS_DIR/ssh-macos.sh" << 'SSH_EOF'
#!/bin/bash
# Connect to macOS via SSH (requires enabling SSH in macOS System Settings)
ssh -p 50922 user@localhost
SSH_EOF

chmod +x "$MACOS_DIR/ssh-macos.sh"

print_success "Launch scripts created"

# =============================================================================
# Create Helper Documentation
# =============================================================================
cat > "$MACOS_DIR/QUICK_START.txt" << 'DOC_EOF'
=============================================================================
DOCKER macOS QUICK START GUIDE
=============================================================================

1. FIRST RUN (Install macOS)
   --------------------------
   Run: ./start-macos.sh

   This will download and boot the macOS installer. Follow the on-screen
   installation (takes 30-60 minutes).

   IMPORTANT: After installation completes, the disk image is saved to:
   ./images/mac_hdd_ng.img

2. SUBSEQUENT RUNS
   ----------------
   Run: ./start-macos.sh

   This will boot your existing macOS installation.

3. INSTALL XCODE
   --------------
   Inside macOS:
   a) Open App Store
   b) Sign in with your Apple ID
   c) Search for "Xcode" and install
   d) After install, run: sudo xcode-select --install

4. CONNECT iPhone
   ---------------
   Connect your iPhone via USB. The container is configured to pass through
   Apple devices. You may need to trust the computer on your iPhone.

5. FILE SHARING
   -------------
   The ./shared folder is mounted inside macOS at /mnt/shared
   Use this to transfer files between Ubuntu and macOS.

6. SSH ACCESS
   -----------
   Enable SSH in macOS: System Settings > General > Sharing > Remote Login
   Then connect from Ubuntu: ./ssh-macos.sh (or: ssh -p 50922 user@localhost)

7. HEADLESS MODE
   --------------
   Run: ./start-macos-headless.sh
   Connect via VNC client to: localhost:5999

=============================================================================
TROUBLESHOOTING
=============================================================================

- "Permission denied" on /dev/kvm
  Run: sudo chmod 666 /dev/kvm
  Or logout and login again to apply group changes

- Slow performance
  - Ensure KVM is working: kvm-ok
  - Allocate more RAM in start-macos.sh
  - Enable hardware acceleration in BIOS

- Display issues
  Run: xhost +local:docker

- iPhone not detected
  Check USB passthrough: lsusb | grep Apple

=============================================================================
DOC_EOF

print_success "Quick start documentation created"

# =============================================================================
# Allow X11 forwarding for Docker
# =============================================================================
print_status "Configuring X11 forwarding..."
xhost +local:docker 2>/dev/null || print_warning "Could not configure X11 (no display?)"

# =============================================================================
# Final Instructions
# =============================================================================
echo ""
print_header "=============================================="
print_header "  Setup Complete!"
print_header "=============================================="
echo ""
print_success "Docker macOS environment is ready!"
echo ""
echo "Directory: $MACOS_DIR"
echo ""
echo "IMPORTANT: Log out and log back in for group changes to take effect!"
echo ""
echo "After relogin, start macOS with:"
echo "  cd $MACOS_DIR"
echo "  ./start-macos.sh"
echo ""
echo "First run will install macOS (30-60 minutes)."
echo "Subsequent runs will boot your existing installation."
echo ""
print_warning "LEGAL: Ensure you comply with Apple's Software License Agreement."
echo ""
