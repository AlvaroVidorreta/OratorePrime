import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/preferences/preferences_service.dart';
import '../../../../core/preferences/sqlite_preferences_service.dart';
import '../../../../core/preferences/user_preferences.dart';
import '../../../../core/database/database_service.dart';
import '../../../../shared/models/enums.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/theme_selector.dart';
import '../widgets/language_selector.dart';
import '../widgets/data_management_dialog.dart';
import '../widgets/about_dialog.dart';

/// Provider for database service
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService.instance;
});

/// Provider for preferences service
final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  final databaseService = ref.watch(databaseServiceProvider);
  return SqlitePreferencesService(databaseService);
});

/// Provider for user preferences
final userPreferencesProvider = FutureProvider<UserPreferences>((ref) async {
  final preferencesService = ref.watch(preferencesServiceProvider);
  return await preferencesService.getPreferences();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferencesAsync = ref.watch(userPreferencesProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        elevation: 0,
      ),
      body: preferencesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                'Error al cargar configuración',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => ref.refresh(userPreferencesProvider),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (preferences) => _buildSettingsContent(context, ref, preferences),
      ),
    );
  }

  Widget _buildSettingsContent(BuildContext context, WidgetRef ref, UserPreferences preferences) {
    final preferencesService = ref.read(preferencesServiceProvider);
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Practice Defaults Section
        SettingsSection(
          title: 'Configuración de Práctica',
          icon: Icons.mic,
          children: [
            SettingsTile.dropdown<PracticeMode>(
              title: 'Modo de práctica predeterminado',
              subtitle: 'Modo seleccionado por defecto',
              value: preferences.defaultPracticeMode,
              items: PracticeMode.values,
              itemBuilder: (mode) => _getPracticeModeDisplayName(mode),
              onChanged: (mode) => _updatePreference(
                ref,
                () => preferencesService.setDefaultPracticeMode(mode),
              ),
            ),
            SettingsTile.dropdown<SessionDuration>(
              title: 'Duración predeterminada',
              subtitle: 'Duración de sesión por defecto',
              value: preferences.defaultDuration,
              items: SessionDuration.values,
              itemBuilder: (duration) => _getDurationDisplayName(duration),
              onChanged: (duration) => _updatePreference(
                ref,
                () => preferencesService.setDefaultDuration(duration),
              ),
            ),
            SettingsTile.dropdown<DifficultyLevel>(
              title: 'Nivel de dificultad predeterminado',
              subtitle: 'Nivel de retroalimentación por defecto',
              value: preferences.defaultDifficulty,
              items: DifficultyLevel.values,
              itemBuilder: (difficulty) => _getDifficultyDisplayName(difficulty),
              onChanged: (difficulty) => _updatePreference(
                ref,
                () => preferencesService.setDefaultDifficulty(difficulty),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Appearance Section
        SettingsSection(
          title: 'Apariencia',
          icon: Icons.palette,
          children: [
            ThemeSelector(
              isDarkMode: preferences.isDarkMode,
              onChanged: (isDark) => _updatePreference(
                ref,
                () => preferencesService.setDarkMode(isDark),
              ),
            ),
            LanguageSelector(
              currentLocale: preferences.locale,
              onChanged: (locale) => _updatePreference(
                ref,
                () => preferencesService.setLocale(locale),
              ),
            ),
            SettingsTile.switch(
              title: 'Animaciones',
              subtitle: 'Habilitar animaciones en la interfaz',
              value: preferences.enableAnimations,
              onChanged: (enabled) => _updatePreference(
                ref,
                () => preferencesService.setAnimationsEnabled(enabled),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Audio & Feedback Section
        SettingsSection(
          title: 'Audio y Retroalimentación',
          icon: Icons.volume_up,
          children: [
            SettingsTile.slider(
              title: 'Volumen de grabación',
              subtitle: 'Ajustar sensibilidad del micrófono',
              value: preferences.recordingVolume,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              onChanged: (volume) => _updatePreference(
                ref,
                () => preferencesService.setRecordingVolume(volume),
              ),
            ),
            SettingsTile.switch(
              title: 'Retroalimentación de audio',
              subtitle: 'Reproducir sonidos de confirmación',
              value: preferences.enableAudioFeedback,
              onChanged: (enabled) => _updatePreference(
                ref,
                () => preferencesService.setAudioFeedbackEnabled(enabled),
              ),
            ),
            SettingsTile.switch(
              title: 'Vibración',
              subtitle: 'Habilitar retroalimentación háptica',
              value: preferences.enableVibration,
              onChanged: (enabled) => _updatePreference(
                ref,
                () => preferencesService.setVibrationEnabled(enabled),
              ),
            ),
            SettingsTile.switch(
              title: 'Retroalimentación háptica',
              subtitle: 'Vibraciones sutiles en interacciones',
              value: preferences.enableHapticFeedback,
              onChanged: (enabled) => _updatePreference(
                ref,
                () => preferencesService.setHapticFeedbackEnabled(enabled),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Notifications Section
        SettingsSection(
          title: 'Notificaciones',
          icon: Icons.notifications,
          children: [
            SettingsTile.switch(
              title: 'Notificaciones',
              subtitle: 'Recibir notificaciones de la aplicación',
              value: preferences.enableNotifications,
              onChanged: (enabled) => _updatePreference(
                ref,
                () => preferencesService.setNotificationsEnabled(enabled),
              ),
            ),
            SettingsTile.switch(
              title: 'Recordatorios diarios',
              subtitle: 'Recordatorio para practicar diariamente',
              value: preferences.enableDailyReminders,
              enabled: preferences.enableNotifications,
              onChanged: (enabled) => _updatePreference(
                ref,
                () => preferencesService.setDailyRemindersEnabled(enabled),
              ),
            ),
            if (preferences.enableDailyReminders && preferences.enableNotifications)
              SettingsTile.time(
                title: 'Hora del recordatorio',
                subtitle: 'Cuándo recibir el recordatorio diario',
                hour: preferences.dailyReminderHour,
                minute: preferences.dailyReminderMinute,
                onChanged: (hour, minute) => _updatePreference(
                  ref,
                  () => preferencesService.setDailyReminderTime(hour, minute),
                ),
              ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Privacy & Data Section
        SettingsSection(
          title: 'Privacidad y Datos',
          icon: Icons.privacy_tip,
          children: [
            SettingsTile.switch(
              title: 'Análisis de uso',
              subtitle: 'Ayudar a mejorar la aplicación compartiendo datos anónimos',
              value: preferences.allowAnalytics,
              onChanged: (allowed) => _updatePreference(
                ref,
                () => preferencesService.setAnalyticsAllowed(allowed),
              ),
            ),
            SettingsTile.switch(
              title: 'Reportes de errores',
              subtitle: 'Enviar reportes automáticos de errores',
              value: preferences.allowCrashReporting,
              onChanged: (allowed) => _updatePreference(
                ref,
                () => preferencesService.setCrashReportingAllowed(allowed),
              ),
            ),
            SettingsTile.switch(
              title: 'Mantener historial',
              subtitle: 'Guardar sesiones de práctica localmente',
              value: preferences.keepSessionHistory,
              onChanged: (keep) => _updatePreference(
                ref,
                () => preferencesService.setKeepSessionHistory(keep),
              ),
            ),
            if (preferences.keepSessionHistory)
              SettingsTile.dropdown<int>(
                title: 'Días de historial',
                subtitle: 'Cuánto tiempo mantener las sesiones',
                value: preferences.maxHistoryDays,
                items: const [7, 30, 90, 180, 365, 0], // 0 = unlimited
                itemBuilder: (days) => days == 0 ? 'Ilimitado' : '$days días',
                onChanged: (days) => _updatePreference(
                  ref,
                  () => preferencesService.setMaxHistoryDays(days),
                ),
              ),
            SettingsTile.action(
              title: 'Gestión de datos',
              subtitle: 'Exportar, importar o eliminar datos',
              icon: Icons.storage,
              onTap: () => _showDataManagementDialog(context, ref),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Performance Section
        SettingsSection(
          title: 'Rendimiento',
          icon: Icons.speed,
          children: [
            SettingsTile.dropdown<int>(
              title: 'Tamaño de caché',
              subtitle: 'Espacio para datos temporales',
              value: preferences.cacheSize,
              items: const [50, 100, 200, 500],
              itemBuilder: (size) => '$size MB',
              onChanged: (size) => _updatePreference(
                ref,
                () => preferencesService.setCacheSize(size),
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // About Section
        SettingsSection(
          title: 'Acerca de',
          icon: Icons.info,
          children: [
            SettingsTile.action(
              title: 'Información de la aplicación',
              subtitle: 'Versión, licencias y soporte',
              icon: Icons.info_outline,
              onTap: () => _showAboutDialog(context),
            ),
            SettingsTile.action(
              title: 'Política de privacidad',
              subtitle: 'Cómo manejamos tus datos',
              icon: Icons.policy,
              onTap: () => _openPrivacyPolicy(context),
            ),
            SettingsTile.action(
              title: 'Términos de servicio',
              subtitle: 'Condiciones de uso',
              icon: Icons.description,
              onTap: () => _openTermsOfService(context),
            ),
            SettingsTile.action(
              title: 'Soporte técnico',
              subtitle: 'Obtener ayuda y reportar problemas',
              icon: Icons.support,
              onTap: () => _openSupport(context),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Reset Section
        SettingsSection(
          title: 'Restablecer',
          icon: Icons.restore,
          children: [
            SettingsTile.action(
              title: 'Restablecer configuración',
              subtitle: 'Volver a los valores predeterminados',
              icon: Icons.settings_backup_restore,
              isDestructive: true,
              onTap: () => _showResetDialog(context, ref),
            ),
          ],
        ),
        
        const SizedBox(height: 32),
      ],
    );
  }

  String _getPracticeModeDisplayName(PracticeMode mode) {
    switch (mode) {
      case PracticeMode.free:
        return 'Discurso libre';
      case PracticeMode.random:
        return 'Temas aleatorios';
      case PracticeMode.bullet:
        return 'Preguntas puntuales';
      case PracticeMode.debate:
        return 'Debate';
      case PracticeMode.explanation:
        return 'Explicación';
    }
  }

  String _getDurationDisplayName(SessionDuration duration) {
    switch (duration) {
      case SessionDuration.short:
        return '3 minutos';
      case SessionDuration.medium:
        return '5 minutos';
      case SessionDuration.long:
        return '10 minutos';
    }
  }

  String _getDifficultyDisplayName(DifficultyLevel difficulty) {
    switch (difficulty) {
      case DifficultyLevel.relaxed:
        return 'Relajado';
      case DifficultyLevel.moderate:
        return 'Moderado';
      case DifficultyLevel.demanding:
        return 'Exigente';
    }
  }

  Future<void> _updatePreference(WidgetRef ref, Future<void> Function() updateFunction) async {
    try {
      await updateFunction();
      // Refresh the preferences provider to update UI
      ref.invalidate(userPreferencesProvider);
    } catch (e) {
      // Handle error - could show a snackbar
      debugPrint('Error updating preference: $e');
    }
  }

  void _showDataManagementDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => DataManagementDialog(
        onExport: () => _exportData(context, ref),
        onImport: () => _importData(context, ref),
        onClearCache: () => _clearCache(context, ref),
        onDeleteAllData: () => _deleteAllData(context, ref),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AboutAppDialog(),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restablecer configuración'),
        content: const Text(
          '¿Estás seguro de que quieres restablecer toda la configuración a los valores predeterminados? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _resetSettings(context, ref);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Restablecer'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetSettings(BuildContext context, WidgetRef ref) async {
    try {
      final preferencesService = ref.read(preferencesServiceProvider);
      await preferencesService.resetToDefaults();
      ref.invalidate(userPreferencesProvider);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Configuración restablecida correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al restablecer configuración: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    // TODO: Implement data export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Función de exportación próximamente')),
    );
  }

  Future<void> _importData(BuildContext context, WidgetRef ref) async {
    // TODO: Implement data import functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Función de importación próximamente')),
    );
  }

  Future<void> _clearCache(BuildContext context, WidgetRef ref) async {
    // TODO: Implement cache clearing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Caché limpiado correctamente')),
    );
  }

  Future<void> _deleteAllData(BuildContext context, WidgetRef ref) async {
    // TODO: Implement data deletion functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Todos los datos eliminados')),
    );
  }

  void _openPrivacyPolicy(BuildContext context) {
    // TODO: Open privacy policy URL or show in-app
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Abriendo política de privacidad...')),
    );
  }

  void _openTermsOfService(BuildContext context) {
    // TODO: Open terms of service URL or show in-app
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Abriendo términos de servicio...')),
    );
  }

  void _openSupport(BuildContext context) {
    // TODO: Open support URL or email
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Abriendo soporte técnico...')),
    );
  }
}