#!/bin/bash
#
# Service Manager for Screen Tilt Control
# Usage: ./service_manager.sh [install|uninstall|status|logs]
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Service details
SERVICE_NAME="screen-tilt.service"
SERVICE_FILE="$(dirname "$0")/${SERVICE_NAME}"
SYSTEMD_PATH="/etc/systemd/system/${SERVICE_NAME}"
SCRIPT_PATH="$(dirname "$0")/screen_tilt_control.py"

# Check if running as sudo (required for systemctl)
check_sudo() {
    if [ "$EUID" -ne 0 ]; then 
        echo -e "${RED}Please run with sudo${NC}"
        exit 1
    fi
}

# Install the service
install_service() {
    echo -e "${YELLOW}Installing Screen Tilt Control Service...${NC}"
    
    # Check if service file exists
    if [ ! -f "$SERVICE_FILE" ]; then
        echo -e "${RED}Error: Service file not found at $SERVICE_FILE${NC}"
        exit 1
    fi
    
    # Check if Python script exists
    if [ ! -f "$SCRIPT_PATH" ]; then
        echo -e "${RED}Error: Python script not found at $SCRIPT_PATH${NC}"
        exit 1
    fi
    
    # Copy service file
    echo "Copying service file..."
    cp "$SERVICE_FILE" "$SYSTEMD_PATH"
    
    # Reload systemd
    echo "Reloading systemd daemon..."
    systemctl daemon-reload
    
    # Enable service
    echo "Enabling service to start on boot..."
    systemctl enable "$SERVICE_NAME"
    
    # Start service
    echo "Starting service..."
    systemctl start "$SERVICE_NAME"
    
    # Check status
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        echo -e "${GREEN}✓ Service installed and running successfully!${NC}"
        echo ""
        echo "Commands you can use:"
        echo "  sudo systemctl status $SERVICE_NAME    # Check status"
        echo "  sudo systemctl restart $SERVICE_NAME   # Restart service"
        echo "  sudo journalctl -u $SERVICE_NAME -f    # View logs"
    else
        echo -e "${RED}✗ Service installed but failed to start${NC}"
        echo "Check logs with: sudo journalctl -u $SERVICE_NAME -n 50"
        exit 1
    fi
}

# Uninstall the service
uninstall_service() {
    echo -e "${YELLOW}Uninstalling Screen Tilt Control Service...${NC}"
    
    # Confirm
    read -p "Are you sure you want to uninstall the service? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Uninstall cancelled"
        exit 0
    fi
    
    # Stop service if running
    if systemctl is-active --quiet "$SERVICE_NAME"; then
        echo "Stopping service..."
        systemctl stop "$SERVICE_NAME"
    fi
    
    # Disable service
    if systemctl is-enabled --quiet "$SERVICE_NAME" 2>/dev/null; then
        echo "Disabling service..."
        systemctl disable "$SERVICE_NAME"
    fi
    
    # Remove service file
    if [ -f "$SYSTEMD_PATH" ]; then
        echo "Removing service file..."
        rm "$SYSTEMD_PATH"
    fi
    
    # Reload systemd
    echo "Reloading systemd daemon..."
    systemctl daemon-reload
    systemctl reset-failed
    
    echo -e "${GREEN}✓ Service uninstalled successfully!${NC}"
    echo "Note: Config and state files have been preserved"
}

# Show service status
show_status() {
    echo -e "${YELLOW}Screen Tilt Control Service Status${NC}"
    echo "=================================="
    
    if [ -f "$SYSTEMD_PATH" ]; then
        systemctl status "$SERVICE_NAME" --no-pager || true
        echo ""
        echo -e "${YELLOW}Recent logs:${NC}"
        journalctl -u "$SERVICE_NAME" -n 10 --no-pager || true
    else
        echo -e "${RED}Service is not installed${NC}"
        echo "Run '$0 install' to install the service"
    fi
}

# Show logs
show_logs() {
    if [ -f "$SYSTEMD_PATH" ]; then
        echo -e "${YELLOW}Following logs for $SERVICE_NAME (Ctrl+C to exit)${NC}"
        journalctl -u "$SERVICE_NAME" -f
    else
        echo -e "${RED}Service is not installed${NC}"
    fi
}

# Main script logic
case "$1" in
    install)
        check_sudo
        install_service
        ;;
    uninstall|remove)
        check_sudo
        uninstall_service
        ;;
    status)
        show_status
        ;;
    logs)
        show_logs
        ;;
    *)
        echo "Screen Tilt Control Service Manager"
        echo ""
        echo "Usage: $0 [command]"
        echo ""
        echo "Commands:"
        echo "  install    - Install and start the service"
        echo "  uninstall  - Stop and remove the service"
        echo "  status     - Show service status and recent logs"
        echo "  logs       - Follow service logs in real-time"
        echo ""
        echo "Example:"
        echo "  sudo $0 install"
        exit 1
        ;;
esac