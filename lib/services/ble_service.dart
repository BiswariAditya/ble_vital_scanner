import 'dart:async';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';

class BleService {
  final FlutterReactiveBle ble = FlutterReactiveBle();

  StreamSubscription<ConnectionStateUpdate>? connection;

  Stream<DiscoveredDevice> scanDevices() {
    return ble.scanForDevices(
      withServices: [],
      scanMode: ScanMode.lowLatency,
    );
  }

  Stream<ConnectionStateUpdate> connect(String deviceId) {
    return ble.connectToDevice(
      id: deviceId,
      connectionTimeout: const Duration(seconds: 10),
    );
  }

  Future<List<DiscoveredService>> discoverServices(
      String deviceId,
      ) async {
    return await ble.discoverServices(deviceId);
  }

  Stream<List<int>> subscribeToCharacteristic(
      QualifiedCharacteristic characteristic,
      ) {
    return ble.subscribeToCharacteristic(characteristic);
  }
}