import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/ble_service.dart';

class BleProvider extends ChangeNotifier {
  final BleService bleService = BleService();

  List<DiscoveredDevice> devices = [];

  bool isScanning = false;

  StreamSubscription? scanSubscription;

  ConnectionStateUpdate? connectionState;

  List<DiscoveredService> services = [];

  String latestData = '';

  StreamSubscription<List<int>>? notifySubscription;

  bool isBluetoothEnabled = false;

  bool isBluetoothAvailable = false;

  bool permissionsGranted = false;

  StreamSubscription? bluetoothStateSubscription;

  BleProvider() {
    _initializeBluetoothState();
  }

  void _initializeBluetoothState() {
    bluetoothStateSubscription = bleService.ble.statusStream.listen((status) {
      isBluetoothAvailable = status == BleStatus.ready;
      notifyListeners();
    });
  }

  Future<bool> checkAndRequestBluetoothPermission() async {
    if (await Permission.bluetoothScan.isDenied) {
      await [
        Permission.bluetooth,
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
      ].request();
    }

    // Check if Bluetooth scan permission is granted
    final scanStatus = await Permission.bluetoothScan.status;
    final connectStatus = await Permission.bluetoothConnect.status;

    permissionsGranted = scanStatus.isGranted && connectStatus.isGranted;
    notifyListeners();
    return permissionsGranted;
  }

  void startScan() {
    devices.clear();

    isScanning = true;
    notifyListeners();

    scanSubscription = bleService.scanDevices().listen((device) {
      final exists = devices.any((d) => d.id == device.id);

      if (!exists) {
        devices.add(device);
        notifyListeners();
      }
    });
  }

  void stopScan() {
    scanSubscription?.cancel();

    isScanning = false;
    notifyListeners();
  }

  void connectToDevice(String deviceId) {
    bleService.connect(deviceId).listen((state) async {
      connectionState = state;
      notifyListeners();

      if (state.connectionState == DeviceConnectionState.connected) {
        services = await bleService.discoverServices(deviceId);

        notifyListeners();

        subscribeToNotify(deviceId);
      }
    });
  }

  void subscribeToNotify(String deviceId) {
    try {
      final characteristic = QualifiedCharacteristic(
        serviceId: Uuid.parse(
          "12345678-1234-5678-1234-56789abcdef0",
        ),
        characteristicId: Uuid.parse(
          "12345678-1234-5678-1234-56789abcdef1",
        ),
        deviceId: deviceId,
      );

      notifySubscription = bleService
          .subscribeToCharacteristic(characteristic)
          .listen((data) {
        latestData = String.fromCharCodes(data);

        notifyListeners();
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void disconnect() {
    notifySubscription?.cancel();

    connectionState = null;

    latestData = '';

    notifyListeners();
  }

  @override
  void dispose() {
    scanSubscription?.cancel();
    notifySubscription?.cancel();
    bluetoothStateSubscription?.cancel();
    super.dispose();
  }
}