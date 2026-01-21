import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../services/discovery_service.dart';

enum ConfigStatus {
  loading,
  configured,
  notConfigured,
  unreachable,
}

class DeviceConfigState {
  final ConfigStatus status;
  final String? host;

  const DeviceConfigState({
    this.status = ConfigStatus.loading,
    this.host,
  });

  bool get isConfigured => status == ConfigStatus.configured && host != null;
  bool get isUnreachable => status == ConfigStatus.unreachable && host != null;

  DeviceConfigState copyWith({
    ConfigStatus? status,
    String? host,
  }) {
    return DeviceConfigState(
      status: status ?? this.status,
      host: host ?? this.host,
    );
  }
}

class DeviceConfigNotifier extends AsyncNotifier<DeviceConfigState> {
  static const int _defaultPort = 80;

  @override
  Future<DeviceConfigState> build() async {
    return _loadAndVerifyConfig();
  }

  Future<DeviceConfigState> _loadAndVerifyConfig() async {
    final savedHost = await DiscoveryService.getSavedHost();
    if (savedHost == null || savedHost.isEmpty) {
      print('[DeviceConfig] No saved device found');
      return const DeviceConfigState(status: ConfigStatus.notConfigured);
    }

    print('[DeviceConfig] Found saved device: $savedHost');
    print('[DeviceConfig] Pinging device...');

    // Ping the saved device to verify it's reachable
    final isReachable = await _pingDevice(savedHost);
    if (isReachable) {
      print('[DeviceConfig] Device is reachable');
      return DeviceConfigState(
        status: ConfigStatus.configured,
        host: savedHost,
      );
    } else {
      print('[DeviceConfig] Device is unreachable');
      return DeviceConfigState(
        status: ConfigStatus.unreachable,
        host: savedHost,
      );
    }
  }

  Future<bool> _pingDevice(String host) async {
    final url = 'http://$host:$_defaultPort/ping';
    print('[DeviceConfig] GET $url');
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 3));
      print('[DeviceConfig] Response: ${response.statusCode} - ${response.body}');
      return response.statusCode == 200 && response.body == 'ok';
    } catch (e) {
      print('[DeviceConfig] Ping failed: $e');
      return false;
    }
  }

  Future<void> saveDevice(String host) async {
    await DiscoveryService.setManualHost(host);
    state = AsyncValue.data(DeviceConfigState(
      status: ConfigStatus.configured,
      host: host,
    ));
  }

  Future<void> clearDevice() async {
    await DiscoveryService.clearSavedHost();
    state = const AsyncValue.data(
      DeviceConfigState(status: ConfigStatus.notConfigured),
    );
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _loadAndVerifyConfig());
  }

  Future<void> retry() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _loadAndVerifyConfig());
  }
}

final deviceConfigProvider =
    AsyncNotifierProvider<DeviceConfigNotifier, DeviceConfigState>(
  DeviceConfigNotifier.new,
);

final isDeviceConfiguredProvider = Provider<bool>((ref) {
  final config = ref.watch(deviceConfigProvider);
  return config.whenOrNull(data: (data) => data.isConfigured) ?? false;
});
