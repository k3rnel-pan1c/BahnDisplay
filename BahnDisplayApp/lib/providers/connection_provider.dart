import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/models.dart';
import '../services/discovery_service.dart';

class ConnectionNotifier extends Notifier<DeviceConnectionState> {
  @override
  DeviceConnectionState build() {
    return const DeviceConnectionState();
  }

  Future<void> discover() async {
    state = const DeviceConnectionState(
      status: ConnectionStatus.discovering,
      message: 'Starting discovery...',
    );

    final result = await DiscoveryService.discover(
      timeout: const Duration(seconds: 5),
      onStatusChange: (status) {
        state = state.copyWith(message: status);
      },
    );

    if (result != null) {
      final device = Device(
        host: result.host,
        port: result.port,
        method: result.method,
      );

      state = DeviceConnectionState(
        status: ConnectionStatus.connecting,
        device: device,
        message: 'Found: ${result.host}:${result.port} (${result.method})',
      );

      await _testConnection(device);
    } else {
      state = const DeviceConnectionState(
        status: ConnectionStatus.error,
        message: 'Device not found. Please enter IP manually.',
      );
    }
  }

  Future<void> connectManual(String ip) async {
    if (ip.trim().isEmpty) return;

    state = DeviceConnectionState(
      status: ConnectionStatus.connecting,
      message: 'Connecting to $ip...',
    );

    final device = Device(host: ip.trim(), port: 80, method: 'manual');

    try {
      final response = await http
          .get(Uri.parse('http://${device.host}:${device.port}/ping'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 && response.body == 'ok') {
        await DiscoveryService.setManualHost(ip);
        state = DeviceConnectionState(
          status: ConnectionStatus.connected,
          device: device,
          message: 'Connected to $ip (manual)',
        );
      } else {
        state = DeviceConnectionState(
          status: ConnectionStatus.error,
          message: 'Invalid response from $ip',
        );
      }
    } catch (e) {
      state = DeviceConnectionState(
        status: ConnectionStatus.error,
        message: 'Failed to connect to $ip',
      );
    }
  }

  Future<void> _testConnection(Device device) async {
    try {
      final response = await http
          .get(Uri.parse('http://${device.host}:${device.port}/ping'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 && response.body == 'ok') {
        state = DeviceConnectionState(
          status: ConnectionStatus.connected,
          device: device,
          message: 'Connected to ${device.host} (${device.method})',
        );
      } else {
        state = DeviceConnectionState(
          status: ConnectionStatus.error,
          device: device,
          message: 'Device responded with: ${response.statusCode}',
        );
      }
    } catch (e) {
      state = DeviceConnectionState(
        status: ConnectionStatus.error,
        message: 'Connection failed: $e',
      );
    }
  }

  void disconnect() {
    state = const DeviceConnectionState(
      status: ConnectionStatus.disconnected,
      message: 'Disconnected',
    );
  }
}

final connectionProvider =
    NotifierProvider<ConnectionNotifier, DeviceConnectionState>(
  ConnectionNotifier.new,
);
