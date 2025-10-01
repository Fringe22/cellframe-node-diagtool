#!/bin/bash
# Post-installation script for Cellframe Diagtool (RPM-based systems)

# Create cellframe user and group if they don't exist
if ! getent group cellframe >/dev/null 2>&1; then
    groupadd -r cellframe
fi

if ! getent passwd cellframe >/dev/null 2>&1; then
    useradd -r -g cellframe -d /opt/cellframe-node -s /sbin/nologin \
            -c "Cellframe Node Service" cellframe
fi

# Create necessary directories
mkdir -p /opt/cellframe-node/var
mkdir -p /opt/cellframe-node/etc
mkdir -p /var/log/cellframe

# Set proper ownership and permissions
chown -R cellframe:cellframe /opt/cellframe-node/var
chown -R cellframe:cellframe /var/log/cellframe
chmod 755 /opt/cellframe-node/var
chmod 755 /var/log/cellframe

# Set executable permissions
chmod +x /usr/bin/cellframe-diagtool

# Install and enable systemd service if systemd is available
if command -v systemctl >/dev/null 2>&1; then
    systemctl daemon-reload
    systemctl enable cellframe-diagtool.service
    
    echo "Cellframe Diagtool service has been installed and enabled."
    echo "To start the service, run: sudo systemctl start cellframe-diagtool"
fi

exit 0
