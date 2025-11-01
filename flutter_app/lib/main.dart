import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/services/app_service_locator.dart';
import 'core/services/firebase_service.dart';
import 'core/ui/feedback_widgets.dart';
import 'core/utils/logger.dart';
import 'core/startup/startup_optimizer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase services for crash reporting and analytics
    await FirebaseService.instance.initialize();
    Logger.info('Firebase services initialized');
    
    // Initialize app services with proper configuration
    await AppServiceLocator().initialize();
    Logger.info('App services initialized');
    
    // Initialize startup optimizer for better performance
    await StartupOptimizer().initialize();
    Logger.info('App startup optimization completed');
    
    // Log app startup
    await FirebaseService.instance.logAppLifecycle('app_started');
    
  } catch (e, stackTrace) {
    Logger.error('App initialization failed', error: e, stackTrace: stackTrace);
    // Log initialization error to Firebase if available
    await FirebaseService.instance.logError(e, stackTrace, reason: 'App initialization failed');
    // Continue with app startup even if initialization fails
  }
  
  runApp(
    const ProviderScope(
      child: OratorApp(),
    ),
  );
}

class OratorApp extends ConsumerWidget {
  const OratorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    
    return MaterialApp.router(
      title: 'Oratore',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Column(
          children: [
            // Offline banner at the top
            const OfflineBanner(),
            // Main app content
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },
    );
  }
}