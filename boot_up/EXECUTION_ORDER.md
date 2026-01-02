# Boot-Up Execution Order

This document details the exact order of file execution when the system boots up.

## File Locations and Execution Sequence

### 1. System Boot (Kernel Level)
**File:** Kernel itself  
**Location:** `/boot/vmlinuz-*`  
**Execution Order:** 1  
**Description:** Linux kernel initializes hardware and drivers

---

### 2. systemd Init Process
**File:** systemd binary  
**Location:** `/lib/systemd/systemd` or `/usr/lib/systemd/systemd`  
**Execution Order:** 2  
**Description:** systemd becomes PID 1 and starts managing all services

---

### 3. systemd Service File
**File:** `ros2-fastapi.service`  
**Location:** `/etc/systemd/system/ros2-fastapi.service`  
**Execution Order:** 3  
**Description:** systemd reads this service file to know how to start the ROS2 FastAPI service

**Key Sections:**
- `[Unit]` - Defines dependencies (starts AFTER network.target)
- `[Service]` - Defines how to run the service
- `[Install]` - Defines when to start (multi-user.target = after boot completes)

---

### 4. Network Initialization
**File:** Network service files  
**Location:** `/lib/systemd/system/network*.service`  
**Execution Order:** 4  
**Description:** Network interfaces are configured (required before our service starts due to `After=network.target`)

---

### 5. ExecStartPre Command
**File:** Inline bash command in service file  
**Location:** Defined in `/etc/systemd/system/ros2-fastapi.service`  
**Execution Order:** 5  
**Command:** `/bin/bash -c 'source /opt/ros/humble/setup.bash'`  
**Description:** Sources ROS2 environment before main script runs

---

### 6. Launch Script Execution
**File:** `ros2-fastapi-launch.sh`  
**Location:** `/usr/local/bin/ros2-fastapi-launch.sh`  
**Execution Order:** 6  
**Description:** Main launch script that:
1. Sources ROS2 environment (`/opt/ros/humble/setup.bash`)
2. Sources workspace setup (if exists)
3. Verifies dependencies
4. Starts FastAPI application

**Execution Flow:**
```bash
# Step 6.1: Source system ROS2
source /opt/ros/humble/setup.bash

# Step 6.2: Source workspace (if exists)
source /home/ubuntu/ros2_ws/install/setup.bash

# Step 6.3: Change directory
cd /home/ubuntu/ros2_ws/src/FastAPI-for-Embedded-ROS2

# Step 6.4: Verify dependencies
# (checks for ros2, fastapi, uvicorn, rclpy)

# Step 6.5: Start FastAPI
python3 -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

---

### 7. FastAPI Application Startup
**File:** `app/main.py`  
**Location:** `/home/ubuntu/ros2_ws/src/FastAPI-for-Embedded-ROS2/app/main.py`  
**Execution Order:** 7  
**Description:** FastAPI application lifecycle:
1. `lifespan()` function starts
2. `rclpy.init()` initializes ROS2
3. `ROS2FastapiBridgeNode` is created
4. ROS2 executor thread starts
5. FastAPI server starts listening on port 8000

---

## Complete Execution Timeline

```
Time    Order   Component                    File/Location
─────────────────────────────────────────────────────────────────
T+0s    1       Kernel Boot                  /boot/vmlinuz-*
T+1s    2       systemd Init                 /lib/systemd/systemd
T+2s    3       Service File Read            /etc/systemd/system/ros2-fastapi.service
T+3s    4       Network Initialization       (system services)
T+5s    5       ExecStartPre                 (inline bash command)
T+6s    6       Launch Script                /usr/local/bin/ros2-fastapi-launch.sh
T+7s    7       FastAPI App                   /home/ubuntu/ros2_ws/src/FastAPI-for-Embedded-ROS2/app/main.py
T+8s    -       Service Running               (listening on 0.0.0.0:8000)
```

---

## File Dependencies

```
ros2-fastapi.service
    │
    ├──> ExecStartPre: source /opt/ros/humble/setup.bash
    │
    └──> ExecStart: /usr/local/bin/ros2-fastapi-launch.sh
            │
            ├──> Sources: /opt/ros/humble/setup.bash
            ├──> Sources: /home/ubuntu/ros2_ws/install/setup.bash (if exists)
            │
            └──> Executes: python3 -m uvicorn app.main:app
                    │
                    └──> Loads: /home/ubuntu/ros2_ws/src/FastAPI-for-Embedded-ROS2/app/main.py
                            │
                            └──> Initializes ROS2 and starts FastAPI server
```

---

## Verification Commands

Check if service is enabled (will start on boot):
```bash
sudo systemctl is-enabled ros2-fastapi.service
```

Check service status:
```bash
sudo systemctl status ros2-fastapi.service
```

View execution logs:
```bash
sudo journalctl -u ros2-fastapi.service -f
```

Test if service is running:
```bash
curl http://localhost:8000/api/v1/health
```

---

## Notes

- All times are approximate and depend on system load
- The service waits for network to be ready (`After=network.target`)
- If the service fails, systemd will restart it after 10 seconds (`RestartSec=10`)
- Service runs as user `ubuntu` (not root) for security
- Logs are sent to systemd journal (view with `journalctl`)

