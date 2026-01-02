#!/bin/bash
# ============================================================================
# INSTALLATION SCRIPT FOR ROS2 BOOT-UP FILES
# ============================================================================
#
# This script copies all boot-up files to their target locations
# and sets up the systemd service for auto-start on boot.
#
# Usage: sudo ./install.sh
#
# ============================================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Error: This script must be run as root (use sudo)${NC}"
    exit 1
fi

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo -e "${GREEN}Installing ROS2 FastAPI Boot-Up Files...${NC}"
echo ""

# Step 1: Copy service file
echo -e "${YELLOW}[1/4] Copying systemd service file...${NC}"
cp "$SCRIPT_DIR/ros2-fastapi.service" /etc/systemd/system/
chmod 644 /etc/systemd/system/ros2-fastapi.service
echo -e "${GREEN}✓ Service file installed to /etc/systemd/system/ros2-fastapi.service${NC}"

# Step 2: Copy launch script
echo -e "${YELLOW}[2/4] Copying launch script...${NC}"
cp "$SCRIPT_DIR/ros2-fastapi-launch.sh" /usr/local/bin/
chmod 755 /usr/local/bin/ros2-fastapi-launch.sh
echo -e "${GREEN}✓ Launch script installed to /usr/local/bin/ros2-fastapi-launch.sh${NC}"

# Step 3: Reload systemd
echo -e "${YELLOW}[3/4] Reloading systemd daemon...${NC}"
systemctl daemon-reload
echo -e "${GREEN}✓ systemd daemon reloaded${NC}"

# Step 4: Enable service (optional - ask user)
echo -e "${YELLOW}[4/4] Enabling service for auto-start on boot...${NC}"
systemctl enable ros2-fastapi.service
echo -e "${GREEN}✓ Service enabled for auto-start on boot${NC}"

echo ""
echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo "Next steps:"
echo "  - Start service now:     sudo systemctl start ros2-fastapi.service"
echo "  - Check service status:  sudo systemctl status ros2-fastapi.service"
echo "  - View service logs:     sudo journalctl -u ros2-fastapi.service -f"
echo "  - Test API endpoint:     curl http://localhost:8000/api/v1/health"
echo ""

