# BLE Device Scanner App

A simple Flutter application that scans nearby BLE (Bluetooth Low Energy) devices, connects to a selected device, discovers available services and characteristics, and displays live-streaming characteristic data. O also tried implementing a Python BLE peripheral simulator, but faced compatibility issues on Windows. The app was tested using the nRF Connect mobile application for reliable BLE functionality validation.

Github link: https://github.com/BiswariAditya/ble_vital_scanner

The project was built using only `flutter_reactive_ble` for BLE-related functionality as required in the assignment.

---

# Features

* BLE device scanning
* Real-time nearby device discovery
* Device connection handling
* Service and characteristic discovery
* Live notification streaming
* Disconnect functionality
* Simple and clean UI
* Android 10+ support

---

# Tech Stack

## Flutter

* Flutter SDK
* Dart

## BLE Package

* flutter_reactive_ble

## State Management

* Provider

## Permissions

* permission_handler

---

# Project Structure

```txt
lib/
│
├── main.dart
│
├── services/
│   └── ble_service.dart
│
├── providers/
│   └── ble_provider.dart
│
├── screens/
│   ├── scan_screen.dart
│   └── device_screen.dart
```

---

# Application Flow

## 1. Permission Handling

On app launch:

* Bluetooth permissions are requested
* Location permission is requested (required for BLE scanning on Android)

## 2. BLE Scanning

The app continuously scans for nearby BLE devices using:

```dart
flutterReactiveBle.scanForDevices()
```

Discovered devices are displayed in real-time.

## 3. Device Connection

When a user taps a device:

* scanning stops
* app connects to the selected BLE device

Connection is established using:

```dart
flutterReactiveBle.connectToDevice()
```

## 4. Service Discovery

After successful connection:

* available BLE services
* characteristics

are discovered using:

```dart
flutterReactiveBle.discoverServices()
```

## 5. Notification Subscription

The app subscribes to a notify characteristic and receives live-streaming data using:

```dart
flutterReactiveBle.subscribeToCharacteristic()
```

## 6. Disconnect

User can disconnect and return to the scanning screen.

---

# Setup Instructions

## Flutter Setup

### 1. Clone Repository

```bash
git clone <your-repository-link>
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run Application

```bash
flutter run
```

### 4. Build Release APK

```bash
flutter build apk --release
```

APK location:

```txt
build/app/outputs/flutter-apk/app-release.apk
```

---

# Android Permissions

The following permissions were added in `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.BLUETOOTH"/>
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN"/>
<uses-permission android:name="android.permission.BLUETOOTH_SCAN"/>
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

---

# BLE UUIDs Used

## Service UUID

```txt
12345678-1234-5678-1234-56789abcdef0
```

## Characteristic UUID

```txt
12345678-1234-5678-1234-56789abcdef1
```

---

# Usage of flutter_reactive_ble

The following BLE operations were implemented using `flutter_reactive_ble`:

| Feature                    | Method Used                   |
| -------------------------- | ----------------------------- |
| Scan devices               | `scanForDevices()`            |
| Connect device             | `connectToDevice()`           |
| Discover services          | `discoverServices()`          |
| Subscribe to notifications | `subscribeToCharacteristic()` |

---

# BLE Testing

## Python BLE Simulator Attempt

A Python BLE peripheral simulator was initially attempted using:

* bless
* bleak
* bleak-winrt

The simulator was designed to:

* advertise a BLE device
* expose custom services and characteristics
* stream live temperature values

Example simulated values:

```txt
Temp: 24
Temp: 28
Temp: 31
```

## Windows BLE Peripheral Limitation

During implementation, Windows BLE peripheral support presented compatibility issues related to:

* WinRT backend dependencies
* pysetupdi package availability
* Bluetooth adapter support limitations

Since BLE peripheral support on Windows can vary depending on hardware and drivers, BLE functionality was additionally tested using the nRF Connect mobile application.

This allowed successful validation of:

* BLE scanning
* device connection
* service discovery
* characteristic notifications
* live-streaming data

---

# Issues Faced and Solutions

## 1. BLE Permissions on Android

### Issue

BLE scanning did not work initially.

### Solution

Added:

* Bluetooth permissions
* Location permission

and requested runtime permissions.

---

## 2. Windows BLE Peripheral Simulation

### Issue

Python BLE peripheral simulator faced WinRT compatibility issues on Windows.

### Solution

Used nRF Connect mobile application for reliable BLE peripheral testing and validation.

---

## 3. Devices Without Names

### Issue

Some BLE devices do not broadcast names.

### Solution

Handled empty names by displaying:

```txt
Unknown Device
```

---

# What I Learned

* BLE communication workflow
* Service and characteristic discovery
* Real-time BLE notifications
* BLE permissions on Android
* Stream handling in Flutter
* Device connection lifecycle management

---

# Interesting BLE Observations

* Many BLE devices advertise without readable names
* BLE notification streams are highly efficient for live updates
* BLE behavior can vary across platforms and adapters
* Windows BLE peripheral support is less stable compared to mobile platforms

---

# Improvements With More Time

* Automatic reconnection support
* Better BLE error handling
* Device filtering
* Better UI/UX
* Device history
* Background BLE scanning
* Improved packet decoding
* iOS support
* Unit and widget testing

---

# Real-World Production Improvements

For production-scale BLE applications, the following improvements could be added:

* BLE reconnection strategies
* State persistence
* Background services
* Device pairing management
* Better packet parsers
* Secure BLE communication
* OTA firmware updates
* Advanced logging and analytics
* Multi-device support

---

# Screenshots

Add screenshots here.

Example:

* Scan screen
* Device details screen
* Live data streaming screen

---

# Screen Recording

The screen recording demonstrates:

* permission handling
* BLE scanning
* device connection
* service discovery
* live notification streaming
* disconnect flow

---

# Conclusion

This assignment provided hands-on experience with BLE communication using Flutter and `flutter_reactive_ble`. The project successfully demonstrates BLE scanning, connection handling, service discovery, and real-time data streaming with a clean and minimal implementation.
The markdown file and UI is generated with the help of AI.
