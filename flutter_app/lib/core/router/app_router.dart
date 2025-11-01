import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/practice/presentation/screens/practice_setup_screen.dart';
import '../../features/practice/presentation/screens/practice_recording_screen.dart';
import '../../features/practice/presentation/screens/results_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';
import '../../features/progress/presentation/screens/progress_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

/// Router configuration provider
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    routes: [
      // Home route
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      
      // Practice flow routes
      GoRoute(
        path: '/practice-setup',
        name: 'practice-setup',
        builder: (context, state) => const PracticeSetupScreen(),
      ),
      
      GoRoute(
        path: '/practice',
        name: 'practice',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return PracticeRecordingScreen(
            mode: extra?['mode'],
            duration: extra?['duration'],
            difficulty: extra?['difficulty'],
            topic: extra?['topic'],
          );
        },
      ),
      
      GoRoute(
        path: '/results/:sessionId',
        name: 'results',
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId']!;
          return ResultsScreen(sessionId: sessionId);
        },
      ),
      
      // History route
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const HistoryScreen(),
      ),
      
      // Progress route
      GoRoute(
        path: '/progress',
        name: 'progress',
        builder: (context, state) => const ProgressScreen(),
      ),
      
      // Settings route
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    
    // Error handling
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              state.error?.toString() ?? 'Unknown error',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

/// Router extension for easier navigation
extension AppRouterExtension on GoRouter {
  void goToHome() => go('/');
  
  void goToPracticeSetup() => go('/practice-setup');
  
  void goToPractice({
    required String mode,
    required int duration,
    required String difficulty,
    String? topic,
  }) {
    go('/practice', extra: {
      'mode': mode,
      'duration': duration,
      'difficulty': difficulty,
      'topic': topic,
    });
  }
  
  void goToResults(String sessionId) => go('/results/$sessionId');
  
  void goToHistory() => go('/history');
  
  void goToProgress() => go('/progress');
  
  void goToSettings() => go('/settings');
}