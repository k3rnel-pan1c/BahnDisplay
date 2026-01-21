import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/routes/routes.dart';
import '../config/themes/app_theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';

class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  final TextEditingController _ipController = TextEditingController();

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  Future<void> _goToHome() async {
    await ref.read(deviceConfigProvider.notifier).refresh();
    if (mounted) {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = ref.watch(connectionProvider);
    final isConnected = connectionState.status == ConnectionStatus.connected;
    final showManualInput = connectionState.status == ConnectionStatus.error;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Setup',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const SizedBox(height: 32),
            _buildStatusCard(context, connectionState, isConnected),
            const SizedBox(height: 24),
            if (isConnected)
              _buildNextButton()
            else if (showManualInput)
              _buildManualConnectionSection(context, connectionState)
            else
              _buildDiscoverButton(connectionState),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          'Connect to BahnDisplay',
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),


      ],
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    DeviceConnectionState connectionState,
    bool isConnected,
  ) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                const SizedBox(height: 8),
                Icon(
                  isConnected ? Icons.wifi_tethering : Icons.wifi_tethering_off,
                  size: 48,
                  color: isConnected ? AppTheme.success : AppTheme.muted,
                ),
                const SizedBox(height: 16),
                Text(
                  connectionState.message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Make sure your BahnDisplay is powered on and connected to the same network as your phone.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.muted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDiscoverButton(DeviceConnectionState connectionState) {
    return ElevatedButton.icon(
      onPressed: connectionState.isLoading
          ? null
          : () => ref.read(connectionProvider.notifier).discover(),
      icon: connectionState.isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.search),
      label: const Text('Discover Device'),
    );
  }

  Widget _buildNextButton() {
    return ElevatedButton.icon(
      onPressed: _goToHome,
      icon: const Icon(Icons.arrow_forward),
      label: const Text('Continue'),
    );
  }

  Widget _buildManualConnectionSection(
    BuildContext context,
    DeviceConnectionState connectionState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Enter IP Address',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _ipController,
          decoration: const InputDecoration(
            hintText: '192.168.x.x',
            labelText: 'IP Address',
          ),
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: connectionState.isLoading
              ? null
              : () => ref
                  .read(connectionProvider.notifier)
                  .connectManual(_ipController.text),
          child: const Text('Connect'),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: connectionState.isLoading
              ? null
              : () => ref.read(connectionProvider.notifier).discover(),
          child: const Text('Try Discovery Again'),
        ),
      ],
    );
  }
}
