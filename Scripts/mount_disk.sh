#!/bin/bash

# Script to mount/unmount partitions using fzf

# List all partitions with mount status
devices=$(lsblk -r -o NAME,SIZE,TYPE,MOUNTPOINT | grep 'part' | awk '{
    if ($4 == "") {
        status = "[UNMOUNTED]"
    } else {
        status = "[MOUNTED at "$4"]"
    }
    print "/dev/"$1" "$2" "status
}')

if [ -z "$devices" ]; then
    echo "No partitions found."
    exit 1
fi

# Select with fzf
selected=$(echo "$devices" | fzf --prompt="Select partition to mount/unmount: " --height=10)

if [ -z "$selected" ]; then
    echo "No selection made."
    exit 1
fi

device=$(echo "$selected" | awk '{print $1}')
is_mounted=$(echo "$selected" | grep -c "\[MOUNTED")

if [ "$is_mounted" -eq 1 ]; then
    # Unmount
    mountpoint=$(echo "$selected" | sed 's/.*\[MOUNTED at \([^]]*\)\]/\1/')
    if sudo umount "$mountpoint"; then
        echo "Unmounted $mountpoint"
        # Remove mountpoint if empty
        if [ -d "$mountpoint" ] && [ -z "$(ls -A "$mountpoint" 2>/dev/null)" ]; then
            sudo rmdir "$mountpoint" 2>/dev/null
        fi
    else
        echo "Failed to unmount $mountpoint"
        exit 1
    fi
else
    # Mount
    label=$(blkid -s LABEL -o value "$device" 2>/dev/null)
    if [ -z "$label" ]; then
        label=$(basename "$device")
    fi
    mountpoint="/mnt/$label"
    sudo mkdir -p "$mountpoint"
    if sudo mount "$device" "$mountpoint"; then
        echo "Mounted $device at $mountpoint"
    else
        echo "Failed to mount $device"
        exit 1
    fi
fi