#!/bin/bash
# ============================================================================
# ROS2 FASTAPI LAUNCH SCRIPT
# ============================================================================
#
# TARGET LOCATION IN UBUNTU 22:
#   /usr/local/bin/ros2-fastapi-launch.sh
#
# EXECUTION ORDER ON BOOT:
#   1. Called by systemd service (ros2-fastapi.service)
#   2. After ExecStartPre has sourced ROS2 environment
#   3. This script sources ROS2 setup files
#   4. Starts the FastAPI application
#
# INSTALLATION:
#   sudo cp ros2-fastapi-launch.sh /usr/local/bin/
#   sudo chmod +x /usr/local/bin/ros2-fastapi-launch.sh
#
# ============================================================================

set -e  # Exit on error

# Log script start
echo "$(date): Starting ROS2 FastAPI Bridge Launch Script" >&2

# Source ROS2 environment
# Order matters: system ROS2 first, then workspace
source /opt/ros/humble/setup.bash

# Optional: Source workspace if it exists
if [ -f /home/ubuntu/ros2_ws/install/setup.bash ]; then
    source /home/ubuntu/ros2_ws/install/setup.bash
fi

# Change to application directory
cd /home/ubuntu/ros2_ws/src/FastAPI-for-Embedded-ROS2

# Verify ROS2 is available
if ! command -v ros2 &> /dev/null; then
    echo "ERROR: ROS2 not found in PATH" >&2
    exit 1
fi

# Verify Python dependencies
if ! python3 -c "import fastapi, uvicorn, rclpy" 2>/dev/null; then
    echo "ERROR: Required Python packages not found" >&2
    exit 1
fi

# Start FastAPI application
# Using python3 -m uvicorn for better error handling
exec python3 -m uvicorn app.main:app \
    --host 0.0.0.0 \
    --port 8000 \
    --no-access-log \
    --log-level info

