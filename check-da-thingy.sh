#!/bin/bash

DEVICE="/dev/tdx_guest"

echo "Checking for TDX guest device..."

# 1. Verify the character device exists first
if [ ! -c "$DEVICE" ]; then
    echo "Error: $DEVICE not found."
    echo "The VM is not in a TDX enclave, or the tdx_guest module isn't loaded."
    exit 1
fi

echo "Found $DEVICE. Attempting ioctl command 0xC4405401..."

# 2. Run the Python ioctl call and save the output
sudo python3 -c "
import fcntl
import os

try:
    # Use os.open (O_RDWR) instead of open() to prevent Python from attempting to seek()
    fd = os.open('$DEVICE', os.O_RDWR)
    
    # Create the 1088-byte buffer (64 bytes input + 1024 bytes output)
    buf = bytearray(1088)
    
    # Send the ioctl command
    fcntl.ioctl(fd, 0xC4405401, buf)
    
    # Slice off the first 64 bytes (the input) to isolate the 1024-byte report
    tdreport = buf[64:]
    
    # Write the raw bytes to a file on your hard drive
    with open('my_tdx_report.bin', 'wb') as out_file:
        out_file.write(tdreport)
        
    print('Success! The hardware report was successfully saved to my_tdx_report.bin')
    print('You can view the raw hex dump by running: xxd my_tdx_report.bin')
    
    # Clean up
    os.close(fd)
    
except Exception as e:
    print(f'Failed: {e}')
"
