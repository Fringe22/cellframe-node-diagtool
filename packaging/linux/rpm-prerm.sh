#!/bin/bash
# Pre-removal script for Cellframe Diagtool (RPM-based systems)

# Stop and disable service if systemd is available
if command -v systemctl >/dev/null 2>&1; then
    if systemctl is-active --quiet cellframe-diagtool.service; then
        systemctl stop cellframe-diagtool.service
    fi
    
    if systemctl is-enabled --quiet cellframe-diagtool.service; then
        systemctl disable cellframe-diagtool.service
    fi
fi

exit 0
