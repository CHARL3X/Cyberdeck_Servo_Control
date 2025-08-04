# Cyberdeck Servo Control

Screen tilt control system for Raspberry Pi 5 with rotary encoder and servo motor.

## Hardware Setup

### Components
- Raspberry Pi 5
- PCA9685 16-channel PWM driver (I2C address 0x40)
- MG996R 270-degree servo motor
- Rotary encoder with push button

### Wiring
```
Rotary Encoder → Raspberry Pi GPIO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
GND  → GND
VCC  → 3.3V
CLK  → GPIO17 (Pin 11)
DT   → GPIO27 (Pin 13)  
SW   → GPIO22 (Pin 15)

PCA9685 → Raspberry Pi
━━━━━━━━━━━━━━━━━━━━━
VCC → 5V
GND → GND
SDA → GPIO2 (I2C SDA)
SCL → GPIO3 (I2C SCL)

Servo → PCA9685 Channel 0
```

## Installation

```bash
# Install required libraries
pip3 install adafruit-circuitpython-servokit gpiozero

# Clone and run
git clone <repo-url>
cd Cyberdeck_Servo_Control
python3 screen_tilt_control.py
```

## Usage

### Controls
- **Rotate encoder**: Tilt screen up/down
- **Single click**: Go to home position (250°)
- **Double click**: Change mode (direct → fine → range)
- **Long press**: Save current position

### Modes
1. **Direct**: 5 degrees per encoder step (fast movement)
2. **Fine**: 1 degree per encoder step (precise control)
3. **Range**: Limited to 90-180 degrees

### Configuration
Edit `config.json` to customize:
- `center_angle`: Home position (default 250°)
- `modes.direct.sensitivity`: Degrees per step in direct mode
- `modes.fine.sensitivity`: Degrees per step in fine mode
- `modes.range`: Min/max angles for range mode

## Files
- `screen_tilt_control.py` - Main control script
- `config.json` - User settings
- `position_state.json` - Saved position (auto-generated)
- `screen-tilt.service` - Systemd service file
- `service_manager.sh` - Service installation/management script

## Running as a System Service

The servo control can run automatically at boot using systemd.

### Install Service
```bash
# Install and start the service
sudo ./service_manager.sh install
```

This will:
- Copy the service file to systemd
- Enable auto-start on boot
- Start the service immediately

### Manage Service
```bash
# Check service status
./service_manager.sh status

# View real-time logs
./service_manager.sh logs

# Restart service
sudo systemctl restart screen-tilt

# Stop service temporarily
sudo systemctl stop screen-tilt
```

### Uninstall Service
```bash
# Completely remove the service
sudo ./service_manager.sh uninstall
```

This will:
- Stop the service
- Disable auto-start
- Remove service files
- Preserve your config and saved positions

### Troubleshooting

If the service fails to start:
1. Check I2C is enabled: `sudo raspi-config` → Interface Options → I2C
2. Verify servo is detected: `i2cdetect -y 1` (should show 40)
3. Check logs: `sudo journalctl -u screen-tilt -n 50`
4. Test manually: `python3 screen_tilt_control.py`

Common issues:
- **Permission denied**: Ensure user 'morph' can access I2C
- **Import error**: Install required Python libraries
- **I2C error**: Check wiring and I2C is enabled