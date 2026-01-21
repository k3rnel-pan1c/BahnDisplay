import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/themes/app_theme.dart';
import '../providers/providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configAsync = ref.watch(deviceConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BahnDisplay',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DeviceCard(configAsync: configAsync),

          ],
        ),
      ),
    );
  }
}

class _DeviceCard extends ConsumerWidget {
  final AsyncValue<DeviceConfigState> configAsync;

  const _DeviceCard({required this.configAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return configAsync.when(
      loading: () => _buildCard(
        context,
        ref,
        isLoading: true,
        host: null,
      ),
      error: (error, _) => _buildCard(
        context,
        ref,
        hasError: true,
        errorMessage: error.toString(),
        host: null,
      ),
      data: (config) => _buildCard(
        context,
        ref,
        isConnected: config.isConfigured,
        isUnreachable: config.isUnreachable,
        host: config.host,
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    WidgetRef ref, {
    bool isLoading = false,
    bool isConnected = false,
    bool isUnreachable = false,
    bool hasError = false,
    String? errorMessage,
    String? host,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            _buildIcon(isLoading, isConnected, isUnreachable),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getStatusText(isLoading, isConnected, isUnreachable, hasError),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getStatusColor(isLoading, isConnected, isUnreachable),
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isLoading ? 'Checking connection...' : (host ?? 'Unknown'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  
                ],
              ),
            ),
            if (isUnreachable)
              IconButton(
                onPressed: () => ref.read(deviceConfigProvider.notifier).retry(),
                icon: const Icon(Icons.refresh),
                tooltip: 'Retry connection',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(bool isLoading, bool isConnected, bool isUnreachable) {
    if (isLoading) {
      return const _PulsingWifiIcon();
    }
    if (isUnreachable) {
      return const Icon(Icons.wifi_off, color: AppTheme.error, size: 32);
    }
    if (isConnected) {
      return const Icon(Icons.wifi, color: AppTheme.success, size: 32);
    }
    return const Icon(Icons.wifi_off, color: AppTheme.muted, size: 32);
  }

  String _getStatusText(bool isLoading, bool isConnected, bool isUnreachable, bool hasError) {
    if (isLoading) return 'Connecting';
    if (hasError) return 'Error';
    if (isUnreachable) return 'Unreachable';
    if (isConnected) return 'Connected';
    return 'Not configured';
  }

  Color _getStatusColor(bool isLoading, bool isConnected, bool isUnreachable) {
    if (isLoading) return AppTheme.muted;
    if (isUnreachable) return AppTheme.error;
    if (isConnected) return AppTheme.success;
    return AppTheme.muted;
  }
}

class _PulsingWifiIcon extends StatefulWidget {
  const _PulsingWifiIcon();

  @override
  State<_PulsingWifiIcon> createState() => _PulsingWifiIconState();
}

class _PulsingWifiIconState extends State<_PulsingWifiIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value,
          child: const Icon(Icons.wifi, color: AppTheme.muted, size: 32),
        );
      },
    );
  }
}
