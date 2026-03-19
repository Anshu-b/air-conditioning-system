# Smart Air Conditioning System

![Smart AC System](ac_system.png)

A fully integrated cyber-physical system that monitors environmental conditions and dynamically controls airflow using embedded processing and real-time visualization. This project combines hardware (Arduino-based control system) with a Processing visualization interface, creating an interactive feedback loop between the physical and digital worlds.

### **High-Level System Overview**: 
The humiture sensor feeds environmental data into the Arduino, which processes and filters it. Based on the processed value, the Arduino sends control signals to the L293D motor driver, which powers the fan. The LCD provides real-time feedback, while the button allows the user to toggle system behavior.

This system acts as a mini smart air conditioning unit:
- 🌡️ Reads temperature + humidity using a sensor
- 🧠 Applies real-time signal processing to smooth noisy data
- 🌪️ Controls a fan (DC motor) based on environmental conditions and user-set thresholds
- 🖥️ Streams structured data to a Processing app for live visualization
- 🎮 Allows user interaction (threshold tuning, mode switching)

### **Hardware Stack**
- Microcontroller: ELEGOO Mega (Arduino-compatible)
- Sensor: Humiture sensor (temperature + humidity)
- Actuator: DC motor + fan attachment (cooling system)
- Transducer: LCD display (live system feedback)
- Button (mode switching / system control)
- L293D motor driver (safe motor control)
- Breadboard + Power Module + jumper wires

### **System Architecture**
```
[Sensor] → [Arduino Processing + Filtering] → [Control Logic]
                  ↓
             [LCD Display]
                  ↓
          [Serial Communication]
                  ↓
        [Processing Visualization]
                  ↑
        [User Interaction Input]
```