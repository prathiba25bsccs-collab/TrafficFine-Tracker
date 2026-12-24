import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/feedback_widgets.dart';
import '../routing/app_router.dart';
import '../services/app_state.dart';

class TrafficFineTrackerApp extends StatelessWidget {
  const TrafficFineTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = AppTheme.light();

    if (!appState.initialized) {
      return MaterialApp(
        title: 'TrafficFine Tracker',
        theme: theme,
        home: const Scaffold(
            body: LoadingIndicator(message: 'Starting TrafficFine Tracker...')),
      );
    }

    final router = createRouter(appState);

    return MaterialApp.router(
      title: 'TrafficFine Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: appState.themeMode,
      routerConfig: router,
    );
  }
}
