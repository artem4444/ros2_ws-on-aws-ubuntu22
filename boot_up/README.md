# ROS2 Boot-Up Configuration Files

This directory contains files needed to launch the ROS2 FastAPI system on boot.

## Files and Their Target Locations

### 1. `ros2-fastapi.service`
**Target Location:** `/etc/systemd/system/ros2-fastapi.service`

**Description:** Systemd service file that defines how the ROS2 FastAPI bridge should start on boot.

**Installation:**
```bash
sudo cp ros2-fastapi.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable ros2-fastapi.service
```

---

### 2. `ros2-fastapi-launch.sh`
**Target Location:** `/usr/local/bin/ros2-fastapi-launch.sh`

**Description:** Bash wrapper script that sources ROS2 environment and starts the FastAPI application.

**Installation:**
```bash
sudo cp ros2-fastapi-launch.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/ros2-fastapi-launch.sh
```

---

## Boot Sequence and Execution Order

### Complete Boot Sequence:

```
1. KERNEL BOOTS
   └─> Linux kernel initializes hardware and drivers

2. SYSTEMD STARTS (PID 1)
   └─> systemd becomes the first process
   └─> Reads systemd unit files from:
       - /etc/systemd/system/        (highest priority - our service goes here)
       - /run/systemd/system/
       - /lib/systemd/system/         (package-installed services)

3. NETWORK INITIALIZATION
   └─> network.target is reached
   └─> Network interfaces are configured

4. ROS2-FASTAPI SERVICE STARTS
   └─> systemd reads /etc/systemd/system/ros2-fastapi.service
   └─> Checks dependencies (After=network.target)
   └─> ExecStartPre runs:
       └─> Sources ROS2 environment: source /opt/ros/humble/setup.bash

5. LAUNCH SCRIPT EXECUTES
   └─> ExecStart runs: /usr/local/bin/ros2-fastapi-launch.sh
   └─> Script execution order:
       a. Sources /opt/ros/humble/setup.bash
       b. Sources workspace setup (if exists): /home/ubuntu/ros2_ws/install/setup.bash
       c. Changes to application directory
       d. Verifies ROS2 and Python dependencies
       e. Starts FastAPI: python3 -m uvicorn app.main:app

6. FASTAPI APPLICATION STARTS
   └─> FastAPI lifespan context manager runs
   └─> ROS2 initialization: rclpy.init()
   └─> ROS2FastapiBridgeNode is created
   └─> ROS2 executor thread starts
   └─> FastAPI server listens on 0.0.0.0:8000
```

---

## Installation Steps

### Step 1: Copy Service File
```bash
sudo cp /home/ubuntu/ros2_ws/boot_up/ros2-fastapi.service /etc/systemd/system/
```

### Step 2: Copy Launch Script
```bash
sudo cp /home/ubuntu/ros2_ws/boot_up/ros2-fastapi-launch.sh /usr/local/bin/
sudo chmod +x /usr/local/bin/ros2-fastapi-launch.sh
```

### Step 3: Reload systemd
```bash
sudo systemctl daemon-reload
```

### Step 4: Enable Service (auto-start on boot)
```bash
sudo systemctl enable ros2-fastapi.service
```

### Step 5: Start Service (optional - test immediately)
```bash
sudo systemctl start ros2-fastapi.service
```

### Step 6: Check Status
```bash
sudo systemctl status ros2-fastapi.service
```

---

## Verification

### Check Service Status
```bash
sudo systemctl status ros2-fastapi.service
```

### View Service Logs
```bash
sudo journalctl -u ros2-fastapi.service -f
```

### Test API Endpoint
```bash
curl http://localhost:8000/api/v1/health
```

### Check if Service Starts on Boot
```bash
sudo systemctl is-enabled ros2-fastapi.service
# Should output: enabled
```

---

## Troubleshooting

### Service Fails to Start
1. Check logs: `sudo journalctl -u ros2-fastapi.service -n 50`
2. Verify ROS2 is installed: `source /opt/ros/humble/setup.bash && ros2 --version`
3. Verify script permissions: `ls -l /usr/local/bin/ros2-fastapi-launch.sh`
4. Test script manually: `sudo -u ubuntu /usr/local/bin/ros2-fastapi-launch.sh`

### Service Not Starting on Boot
1. Verify service is enabled: `sudo systemctl is-enabled ros2-fastapi.service`
2. Check service file syntax: `sudo systemd-analyze verify ros2-fastapi.service`
3. Check dependencies: `systemctl list-dependencies ros2-fastapi.service`

### Port Already in Use
```bash
sudo lsof -i :8000
# Kill the process or change port in config
```

---

## File Permissions

- Service file: `644` (rw-r--r--)
- Launch script: `755` (rwxr-xr-x) - must be executable

---

## Disabling Auto-Start

To disable the service from starting on boot:
```bash
sudo systemctl disable ros2-fastapi.service
```

To stop the service:
```bash
sudo systemctl stop ros2-fastapi.service
```

---

## Notes

- The service runs as user `ubuntu` (not root) for security
- Logs are sent to systemd journal (view with `journalctl`)
- Service automatically restarts on failure (RestartSec=10)
- Network must be available before service starts (After=network.target)

