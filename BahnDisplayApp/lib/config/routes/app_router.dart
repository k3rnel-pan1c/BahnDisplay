import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../pages/home_page.dart';
import '../../pages/setup_page.dart';
import '../../providers/device_config_provider.dart';
import 'routes.dart';

class AppRouter {
  static Page<dynamic> _buildPage(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    return NoTransitionPage(
      key: state.pageKey,
      child: child,
    );
  }

  static GoRouter router(Ref ref) {
    final configNotifier = ValueNotifier<int>(0);
    ref.listen(deviceConfigProvider, (previous, current) {
      configNotifier.value++;
    });

    return GoRouter(
      initialLocation: Routes.home,
      debugLogDiagnostics: true,
      refreshListenable: configNotifier,
      redirect: (context, state) {
        final configAsync = ref.read(deviceConfigProvider);

        if (configAsync.isLoading) {
          return null;
        }

        final configState = configAsync.valueOrNull;
        final isConfigured = configState?.isConfigured ?? false;
        final isUnreachable = configState?.isUnreachable ?? false;
        final hasDevice = isConfigured || isUnreachable;

        final isOnSetup = state.matchedLocation == Routes.setup;

        if (!hasDevice && !isOnSetup) {
          return Routes.setup;
        }

        if (hasDevice && isOnSetup) {
          return Routes.home;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: Routes.home,
          name: 'home',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const HomePage(),
          ),
        ),
        GoRoute(
          path: Routes.setup,
          name: 'setup',
          pageBuilder: (context, state) => _buildPage(
            context,
            state,
            const SetupPage(),
          ),
        ),
      ],
    );
  }
}