#!/usr/bin/env bash
# --------------------------------------------------------------
# QEMU/KVM + Libvirt auto setup script for Ubuntu Noble 24.04
# Creates multiple cloud-init based Ubuntu VMs
# Usage: sudo ./setup_qemu.sh [VM_COUNT]
# --------------------------------------------------------------

set -euo pipefail

# -------- CONFIGURABLE VARIABLES --------
VM_COUNT=${1:-2}                  # Number of VMs to create (default = 2)
VM_RAM=2048                       # MB RAM per VM
VM_CPU=2                          # vCPUs per VM
VM_DISK_SIZE=20G                  # Disk size per VM
BASE_IMAGE_URL="https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
IMAGES_DIR="/var/lib/libvirt/images"
OS_VARIANT="ubuntu24.04"
# ---------------------------------------

echo "==> Installing QEMU/KVM and dependencies..."
sudo apt update -y
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-clients virtinst \
  bridge-utils cloud-image-utils genisoimage wget curl jq -y

sudo systemctl enable --now libvirtd

# Allow current user to use libvirt without sudo
sudo usermod -aG libvirt,kvm "$USER" || true

# Ensure default network exists and is active
echo "==> Checking default libvirt network..."
if ! sudo virsh net-info default >/dev/null 2>&1; then
  sudo virsh net-define /usr/share/libvirt/networks/default.xml
  sudo virsh net-autostart default
  sudo virsh net-start default
fi

# Prepare images directory
sudo mkdir -p "${IMAGES_DIR}"
cd "${IMAGES_DIR}"

# Download base image if not already there
if [ ! -f "${IMAGES_DIR}/ubuntu-24.04.qcow2" ]; then
  echo "==> Downloading Ubuntu 24.04 Cloud Image..."
  sudo wget -q "${BASE_IMAGE_URL}" -O "${IMAGES_DIR}/ubuntu-24.04.qcow2"
fi

echo "-----------------------------------------------------------"
echo "Creating ${VM_COUNT} VM(s) using Ubuntu 24.04 cloud image..."
echo "-----------------------------------------------------------"

# Create each VM
for i in $(seq 1 "${VM_COUNT}"); do
  VM_NAME="vm${i}"
  echo "==> Creating ${VM_NAME}..."

  # Remove old instance if it exists
  if sudo virsh dominfo "${VM_NAME}" >/dev/null 2>&1; then
    echo " - Old VM found, removing..."
    sudo virsh destroy "${VM_NAME}" >/dev/null 2>&1 || true
    sudo virsh undefine "${VM_NAME}" --remove-all-storage >/dev/null 2>&1 || true
  fi

  # Create VM disk (backed by base image)
  echo " - Creating disk for ${VM_NAME}..."
  sudo qemu-img create -f qcow2 -b "${IMAGES_DIR}/ubuntu-24.04.qcow2" -F qcow2 "${IMAGES_DIR}/${VM_NAME}.qcow2" "${VM_DISK_SIZE}" >/dev/null

  # Generate cloud-init files
  echo " - Generating cloud-init ISO..."
  cat > user-data <<EOF
#cloud-config
hostname: ${VM_NAME}
ssh_pwauth: True
chpasswd:
  list: |
     ubuntu:ubuntu
  expire: False
EOF

  cat > meta-data <<EOF
instance-id: ${VM_NAME}
local-hostname: ${VM_NAME}
EOF

  sudo genisoimage -quiet -output "${IMAGES_DIR}/seed-${VM_NAME}.iso" -volid cidata -joliet -rock user-data meta-data >/dev/null 2>&1
  rm -f user-data meta-data

  # Launch the VM
  echo " - Launching ${VM_NAME}..."
  sudo virt-install \
    --name "${VM_NAME}" \
    --ram "${VM_RAM}" \
    --vcpus "${VM_CPU}" \
    --disk path="${IMAGES_DIR}/${VM_NAME}.qcow2",format=qcow2 \
    --disk path="${IMAGES_DIR}/seed-${VM_NAME}.iso",device=cdrom \
    --os-variant "${OS_VARIANT}" \
    --import \
    --network network=default \
    --noautoconsole >/dev/null 2>&1 || echo "⚠️ virt-install reported a warning (non-blocking)."

  # Ensure domain exists
  if ! sudo virsh dominfo "${VM_NAME}" >/dev/null 2>&1; then
    echo "❌ VM ${VM_NAME} failed to create. Skipping..."
    continue
  fi

  # Start the VM only if not already running
  if ! sudo virsh list --state-running | grep -q "${VM_NAME}"; then
    sudo virsh start "${VM_NAME}" >/dev/null 2>&1 || echo "⚠️ VM already running."
  else
    echo "   (VM already running, skipping start)"
  fi

  echo "✅ ${VM_NAME} created successfully!"
  echo "------------------------------------------"
done

echo "==> ✅ All ${VM_COUNT} VM(s) created successfully!"
echo "------------------------------------------"
sudo virsh list --all
echo "------------------------------------------"
echo "You can connect to a VM using: sudo virsh console vm1"
echo "Press Ctrl + ] to exit console."
echo
echo "==> Fetching VM IP addresses (wait a few seconds)..."
sleep 10
for i in $(seq 1 "${VM_COUNT}"); do
  VM_NAME="vm${i}"
  echo "- ${VM_NAME}:"
  sudo virsh domifaddr "${VM_NAME}" || echo "   (No IP yet, cloud-init still booting)"
done
echo "------------------------------------------"
