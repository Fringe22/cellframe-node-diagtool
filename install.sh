#!/bin/bash -e

# Cellframe Diagtool installation script
DAP_APP_NAME="cellframe-diagtool"
DAP_PREFIX="/opt/cellframe-tools"

echo "[*] Installing Cellframe Diagtool..."

# Create necessary directories
echo "[*] Creating directories..."
mkdir -p $DAP_PREFIX/var/{run,lib} || true

# Set executable permissions
echo "[*] Setting executable permissions..."
chmod +x $DAP_PREFIX/bin/cellframe-diagtool || true

# Create systemd service files
echo "[*] Creating systemd service files..."

# Create diagtool service file
cat > /etc/systemd/system/cellframe-diagtool.service << EOF
[Unit]
Description=Cellframe DiagTool
After=network-online.target
Wants=network-online.target

[Service]
WorkingDirectory=$DAP_PREFIX/
ExecStart=$DAP_PREFIX/bin/cellframe-diagtool &
ExecStop=/bin/kill -SIGTERM \$MAINPID
Restart=always
User=root
Group=root
RestartSec=10
LogNamespace=cellframe
CapabilityBoundingSet=CAP_NET_BIND_SERVICE CAP_IPC_LOCK CAP_KILL CAP_LEASE CAP_MKNOD CAP_NET_ADMIN CAP_NET_BROADCAST CAP_NET_RAW CAP_SYS_NICE CAP_SYS_RAWIO CAP_SYSLOG CAP_WAKE_ALARM CAP_SYS_RESOURCE CAP_DAC_READ_SEARCH

[Install]
WantedBy=multi-user.target
EOF

# Create tray service file
cat > /etc/systemd/system/cellframe-tray.service << EOF
[Unit]
Description=CellframeNode Tray
PartOf=graphical-session.target
After=graphical-session.target

[Service]
Type=exec
Restart=no
ExecStart=$DAP_PREFIX/bin/cellframe-diagtool --tray
ExecStop=/bin/kill -SIGTERM \$MAINPID

[Install]
WantedBy=graphical-session.target
EOF

# Create user tray service file template
mkdir -p /etc/systemd/user/
cat > /etc/systemd/user/cellframe-tray.service << EOF
[Unit]
Description=CellframeNode Tray
PartOf=graphical-session.target
After=graphical-session.target

[Service]
Type=exec
Restart=no
ExecStart=$DAP_PREFIX/bin/cellframe-diagtool --tray
ExecStop=/bin/kill -SIGTERM \$MAINPID

[Install]
WantedBy=graphical-session.target
EOF

# Reload systemd
echo "[*] Reloading systemd..."
systemctl daemon-reload

# Enable and start services by default
echo "[*] Enabling cellframe-diagtool service..."
systemctl enable cellframe-diagtool.service || true

echo "[*] Starting cellframe-diagtool service..."
systemctl start cellframe-diagtool.service || true

# Enable user tray service if GUI environment is detected
if [ -n "$DISPLAY" ] || [ -n "$WAYLAND_DISPLAY" ]; then
    echo "[*] GUI environment detected, enabling tray service..."
    
    # Try to enable for current user if available
    if [ -n "$SUDO_USER" ] && [ -d "/run/user/$(id -u $SUDO_USER)" ]; then
        export XDG_RUNTIME_DIR="/run/user/$(id -u $SUDO_USER)"
        echo "Enabling tray service for user: $SUDO_USER"
        su $SUDO_USER -c "systemctl --user enable cellframe-tray.service" || true
        su $SUDO_USER -c "systemctl --user start cellframe-tray.service" || true
    else
        echo "No suitable user found for tray service. You can enable it manually with:"
        echo "  systemctl --user enable cellframe-tray.service"
        echo "  systemctl --user start cellframe-tray.service"
    fi
fi

echo "[*] Cellframe Diagtool installation completed successfully!"
echo "[*] Service status:"
systemctl status cellframe-diagtool.service --no-pager || true

echo ""
echo "Services available:"
echo "  - System service: systemctl [start|stop|restart|status] cellframe-diagtool"
echo "  - User tray service: systemctl --user [start|stop|restart|status] cellframe-tray"
echo ""
echo "Log files:"
echo "  - System logs: journalctl -u cellframe-diagtool"
echo "  - User logs: journalctl --user -u cellframe-tray"


