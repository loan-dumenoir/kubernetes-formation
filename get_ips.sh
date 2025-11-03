#!/usr/bin/env bash

set -euo pipefail

VM_COUNT=${1:-2}

for i in $(seq 1 "${VM_COUNT}"); do
  VM_NAME="vm${i}"
  echo "- ${VM_NAME}:"
  sudo virsh domifaddr "${VM_NAME}" || echo "   (No IP yet, cloud-init still booting)"
done
