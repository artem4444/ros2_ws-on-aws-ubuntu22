# ROS2 Workspace with FastAPI Integration

This repository contains a ROS2 workspace with a FastAPI application for embedded ROS2 systems, including boot-up configuration and systemd service setup.

## Repository Structure

```
ros2_ws/
├── src/
│   └── FastAPI-for-Embedded-ROS2/  # FastAPI application for ROS2 bridge
├── boot_up/                         # Boot configuration and systemd service files
├── .gitignore                       # Git ignore rules for ROS2 workspace
└── ROS2 Boot-Up.md                  # Boot sequence documentation
```

## Components

### FastAPI-for-Embedded-ROS2
A FastAPI application that provides HTTP REST API endpoints to interact with ROS2 topics, services, and actions. See [src/FastAPI-for-Embedded-ROS2/README.md](src/FastAPI-for-Embedded-ROS2/README.md) for detailed documentation.

### Boot Configuration
The `boot_up/` directory contains:
- **ros2-fastapi.service**: Systemd service file for auto-starting the FastAPI application
- **ros2-fastapi-launch.sh**: Launch script that sources ROS2 and starts the FastAPI server
- **install.sh**: Automated installation script
- **README.md**: Installation and setup instructions
- **EXECUTION_ORDER.md**: Detailed boot sequence documentation

## Quick Start

### Prerequisites
- ROS2 Humble (or compatible version)
- Python 3.10+
- Systemd (for service management)

### Installation

1. Clone this repository:
```bash
git clone <repository-url>
cd ros2_ws
```

2. Build the workspace:
```bash
colcon build
source install/setup.bash
```

3. Install boot-up service (optional):
```bash
cd boot_up
sudo ./install.sh
```

4. Enable auto-start on boot:
```bash
sudo systemctl enable ros2-fastapi.service
sudo systemctl start ros2-fastapi.service
```

## Building the Workspace

```bash
cd ros2_ws
colcon build
source install/setup.bash
```

## Running the FastAPI Application

### Manual Start
```bash
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 run fastapi_embedded_ros2 main
```

### Using Systemd Service
```bash
sudo systemctl start ros2-fastapi.service
sudo systemctl status ros2-fastapi.service
```

## Documentation

- [ROS2 Boot-Up Documentation](ROS2%20Boot-Up.md) - Boot sequence and service configuration
- [FastAPI Application README](src/FastAPI-for-Embedded-ROS2/README.md) - API documentation and usage
- [Boot Configuration README](boot_up/README.md) - Installation and setup guide

## License

[Add your license here]

## Contributing

[Add contribution guidelines here]

