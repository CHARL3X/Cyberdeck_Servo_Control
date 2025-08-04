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