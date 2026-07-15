#!/bin/bash

ISO_PATH="/data/slitaz.iso"
DISK_PATH="/data/vm-disk.qcow2"
RAM_SIZE="512"

echo "-------------------------------------"
echo "   🕷️ SliTaz VM Launcher (Nested)   "
echo "-------------------------------------"

if [ ! -f "$DISK_PATH" ]; then
    echo "Virtual Disk not found!"
    echo "Creating 10GB Disk at $DISK_PATH..."
    qemu-img create -f qcow2 "$DISK_PATH" 10G
    echo "Disk created successfully."
fi

echo "1. Live Mode (Boot from ISO)"
echo "2. Disk Mode (Boot from Saved Disk)"
echo "-------------------------------------"
read -p "Select an option [1-2]: " OPTION

if [ "$OPTION" == "1" ]; then
    echo "Starting Live Desktop..."
    qemu-system-x86_64 \
        -m $RAM_SIZE \
        -cdrom $ISO_PATH \
        -hda $DISK_PATH \
        -boot d \
        -vga std \
        -usb -device usb-tablet \
        -net nic -net user

elif [ "$OPTION" == "2" ]; then
    echo "Starting from Disk..."
    qemu-system-x86_64 \
        -m $RAM_SIZE \
        -hda $DISK_PATH \
        -boot c \
        -vga std \
        -usb -device usb-tablet \
        -net nic -net user

else
    echo "Invalid option."
fi