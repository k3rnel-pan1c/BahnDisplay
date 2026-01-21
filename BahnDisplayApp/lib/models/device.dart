class Device {
  final String host;
  final int port;
  final String method;

  const Device({
    required this.host,
    required this.port,
    required this.method,
  });

  String get address => '$host:$port';

  Device copyWith({
    String? host,
    int? port,
    String? method,
  }) {
    return Device(
      host: host ?? this.host,
      port: port ?? this.port,
      method: method ?? this.method,
    );
  }

  @override
  String toString() => '$host:$port (via $method)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Device &&
          runtimeType == other.runtimeType &&
          host == other.host &&
          port == other.port;

  @override
  int get hashCode => host.hashCode ^ port.hashCode;
}
