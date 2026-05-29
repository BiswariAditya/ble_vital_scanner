import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../provider/ble_provider.dart';
import 'device_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late Future<void> _permissionsFuture;

  @override
  void initState() {
    super.initState();
    _permissionsFuture = _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final provider = context.read<BleProvider>();
    final permissionsGranted = await provider.checkAndRequestBluetoothPermission();

    if (permissionsGranted && mounted) {
      await Permission.location.request();
    }
  }

  Future<void> _onRefresh() async {
    final provider = context.read<BleProvider>();
    provider.stopScan();
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) {
      provider.startScan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BleProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("BLE Vital Scanner"),
        elevation: 0,
        backgroundColor: Colors.blue.shade700,
      ),
      body: FutureBuilder<void>(
        future: _permissionsFuture,
        builder: (context, snapshot) {
          // Still requesting permissions
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text("Requesting permissions..."),
                ],
              ),
            );
          }

          // Permissions denied
          if (!provider.permissionsGranted) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bluetooth_disabled, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text("Bluetooth permission is required"),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      await openAppSettings();
                    },
                    child: const Text("Open Settings"),
                  ),
                ],
              ),
            );
          }

          // Permissions granted, now check Bluetooth state
          if (!provider.isBluetoothAvailable) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bluetooth_disabled, size: 64, color: Colors.orange),
                  const SizedBox(height: 16),
                  const Text("Bluetooth is turned off"),
                  const SizedBox(height: 8),
                  Text(
                    "Please turn on Bluetooth to scan for devices",
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () async {
                      // Opens system Bluetooth settings
                      await openAppSettings();
                    },
                    icon: const Icon(Icons.settings),
                    label: const Text("Open Bluetooth Settings"),
                  ),
                ],
              ),
            );
          }

          // Bluetooth is on, now show the device list
          // Start scanning if not already scanning
          if (!provider.isScanning && provider.devices.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                provider.startScan();
              }
            });
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: provider.devices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bluetooth_searching,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        const Text("Scanning for devices..."),
                        const SizedBox(height: 8),
                        Text(
                          "Pull down to refresh",
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: provider.devices.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      final device = provider.devices[index];
                      final signalStrength = _getSignalStrength(device.rssi);

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Container(
                            decoration: BoxDecoration(
                              color: signalStrength['color'],
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              Icons.bluetooth,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          title: Text(
                            device.name.isNotEmpty ? device.name : "Unknown Device",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                device.id,
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Signal: ${device.rssi} dBm",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          trailing: signalStrength['icon'],
                          onTap: () {
                            provider.stopScan();

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DeviceScreen(device: device),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  Map<String, dynamic> _getSignalStrength(int rssi) {
    if (rssi.abs() < 50) {
      return {
        'icon': const Icon(Icons.signal_cellular_alt_sharp, color: Colors.green),
        'color': Colors.green,
      };
    } else if (rssi.abs() < 70) {
      return {
        'icon': const Icon(Icons.signal_cellular_alt_2_bar_sharp, color: Colors.blue),
        'color': Colors.blue,
      };
    } else if (rssi.abs() < 85) {
      return {
        'icon': const Icon(Icons.signal_cellular_alt_1_bar_sharp, color: Colors.orange),
        'color': Colors.orange,
      };
    } else {
      return {
        'icon': const Icon(Icons.signal_cellular_0_bar_sharp, color: Colors.red),
        'color': Colors.red,
      };
    }
  }
}
