# EERC_BATT_PROTOCOL - Smart Battery Protection Chip

**Author:** Ayman - EERC
**Project:** Battery Protection + Multi-Protocol Communication

## What does this chip do?

This chip protects lithium batteries from overheating and dangerous voltage.
It can talk to any microcontroller using 3 protocols: UART, SPI, I2C.

## How it works

### 1. Temperature Protection
- Normal (25C): Everything OFF, battery works normally
- Hot (70C): Fan turns ON automatically to cool the battery
- Danger (85C): Battery is CUT OFF immediately + Alarm ON
- Cool down (65C): Battery turns back ON automatically

### 2. Voltage Protection
- Over Voltage: Alarm ON
- Low Voltage: Alarm ON
- Normal Voltage: No Alarm

### 3. Communication
- `proto_sel = 00` -> UART Mode
- `proto_sel = 01` -> SPI Mode
- `proto_sel = 10` -> I2C Mode
- Status Byte: [7]=alarm [6]=batt_off [5]=fan_on [4]=overheat [3]=overvolt [2]=lowvolt [1:0]=proto

## Files
- `project.v` - Main chip design (Verilog)
- `testbench.v` - Test that proves the chip works

## Test Results
- Test 1 Normal 25C: fan=0 batt_off=0 alarm=0 - PASS
- Test 2 Hot 72C: fan=1 batt_off=0 alarm=0 - PASS
- Test 3 Danger 90C: fan=1 batt_off=1 alarm=1 - PASS
- Test 4 Cool 60C: fan=0 batt_off=0 alarm=0 - PASS
- Test 5 UART, Test 6 SPI, Test 7 I2C: All PASS

## Why is this useful?
Batteries in phones, electric cars, and solar systems can explode if they get too hot.
This chip stops that before it happens.

## Built for EERC Competition 2026
