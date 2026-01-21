import 'device.dart';

enum ConnectionStatus {
  disconnected,
  discovering,
  connecting,
  connected,
  error,
}

class DeviceConnectionState {
  final ConnectionStatus status;
  final Device? device;
  final String message;

  const DeviceConnectionState({
    this.status = ConnectionStatus.disconnected,
    this.device,
    this.message = 'Not connected',
  });

  bool get isLoading =>
      status == ConnectionStatus.discovering ||
      status == ConnectionStatus.connecting;

  bool get isConnected => status == ConnectionStatus.connected;

  DeviceConnectionState copyWith({
    ConnectionStatus? status,
    Device? device,
    String? message,
  }) {
    return DeviceConnectionState(
      status: status ?? this.status,
      device: device ?? this.device,
      message: message ?? this.message,
    );
  }
}
