import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DiscoveryResult {
  final String host;
  final int port;
  final String method;

  DiscoveryResult({required this.host, required this.port, required this.method});

  @override
  String toString() => '$host:$port (via $method)';
}

class DiscoveryService {
  static const String _serviceType = '_http._tcp';
  static const String _serviceName = 'bahn-display';
  static const int _defaultPort = 80;
  static const int _broadcastPort = 5000;
  static const String _prefsKey = 'bahn_display_host';

  static Future<DiscoveryResult?> discover({
    Duration timeout = const Duration(seconds: 5),
    void Function(String status)? onStatusChange,
  }) async {
    onStatusChange?.call('Trying mdns discovery...');
    final mdnsResult = await _tryMdns(timeout: timeout);
    if (mdnsResult != null) {
      await _saveHost(mdnsResult.host);
      return mdnsResult;
    }

    onStatusChange?.call('Trying broadcast discovery...');
    final broadcastResult = await _tryBroadcast(timeout: timeout);
    if (broadcastResult != null) {
      await _saveHost(broadcastResult.host);
      return broadcastResult;
    }

    onStatusChange?.call('Checking saved ip...');
    final savedResult = await _trySavedHost();
    if (savedResult != null) {
      return savedResult;
    }

    return null;
  }

  // mdns discovey
  static Future<DiscoveryResult?> _tryMdns({required Duration timeout}) async {
    try {
      final discovery = BonsoirDiscovery(type: _serviceType);
      await discovery.ready;

      final completer = Completer<DiscoveryResult?>();
      Timer? timeoutTimer;

      discovery.eventStream?.listen((event) {
        print('mdns event: ${event.type} - ${event.service?.name}');

        if (event.type == BonsoirDiscoveryEventType.discoveryServiceFound) {
          print('found service: ${event.service?.name}');
        }

        if (event.type == BonsoirDiscoveryEventType.discoveryServiceResolved) {
          final service = event.service as ResolvedBonsoirService;
          print('resolved service: ${service.name} at ${service.host}:${service.port}');

          if (service.name.toLowerCase().contains(_serviceName)) {
            timeoutTimer?.cancel();
            discovery.stop();
            if (!completer.isCompleted) {
              completer.complete(DiscoveryResult(
                host: service.host ?? service.name,
                port: service.port,
                method: 'mds',
              ));
            }
          }
        }
      });

      await discovery.start();

      timeoutTimer = Timer(timeout, () {
        print('mdns discovery timed out');
        discovery.stop();
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      });

      return await completer.future;
    } catch (e) {
      print('mdns discovery failed: $e');
      return null;
    }
  }

  static Future<DiscoveryResult?> _tryBroadcast({required Duration timeout}) async {
    try {
      print('starting broadcast discovery on port: $_broadcastPort');
      final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      socket.broadcastEnabled = true;

      final completer = Completer<DiscoveryResult?>();

      socket.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = socket.receive();
          if (datagram != null) {
            final response = String.fromCharCodes(datagram.data).trim();
            print('Broadcast received: $response from ${datagram.address.address}');
            if (response.startsWith('BAHN_DISPLAY:')) {
              final parts = response.split(':');
              if (parts.length >= 2) {
                socket.close();
                if (!completer.isCompleted) {
                  completer.complete(DiscoveryResult(
                    host: parts[1],
                    port: parts.length > 2 ? int.tryParse(parts[2]) ?? _defaultPort : _defaultPort,
                    method: 'broadcast',
                  ));
                }
              }
            }
          }
        }
      });

      final broadcastAddress = InternetAddress('255.255.255.255');
      socket.send('BAHN_DISPLAY_DISCOVER'.codeUnits, broadcastAddress, _broadcastPort);
      print('sent broadcast to 255.255.255.255:$_broadcastPort');

      try {
        final interfaces = await NetworkInterface.list();
        for (final interface in interfaces) {
          for (final addr in interface.addresses) {
            if (addr.type == InternetAddressType.IPv4) {
              final parts = addr.address.split('.');
              if (parts.length == 4) {
                final subnetBroadcast = InternetAddress('${parts[0]}.${parts[1]}.${parts[2]}.255');
                socket.send('BAHN_DISPLAY_DISCOVER'.codeUnits, subnetBroadcast, _broadcastPort);
                print('sent broadcast to ${subnetBroadcast.address}:$_broadcastPort');
              }
            }
          }
        }
      } catch (e) {
        print('dailed to get network interfaces: $e');
      }

      Timer(timeout, () {
        if (!completer.isCompleted) {
          print('broadcast discovery timed out');
          socket.close();
          completer.complete(null);
        }
      });

      return await completer.future;
    } catch (e) {
      print('broadcast discovery failed: $e');
      return null;
    }
  }

  static Future<DiscoveryResult?> _trySavedHost() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedHost = prefs.getString(_prefsKey);
      if (savedHost != null && savedHost.isNotEmpty) {
        return DiscoveryResult(
          host: savedHost,
          port: _defaultPort,
          method: 'saved',
        );
      }
    } catch (e) {
      print('failed to load stored host: $e');
    }
    return null;
  }

  static Future<void> _saveHost(String host) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, host);
    } catch (e) {
      print('failed to store host: $e');
    }
  }

  static Future<void> setManualHost(String host) async {
    await _saveHost(host);
  }

  static Future<String?> getSavedHost() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsKey);
  }

  static Future<void> clearSavedHost() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }
}
