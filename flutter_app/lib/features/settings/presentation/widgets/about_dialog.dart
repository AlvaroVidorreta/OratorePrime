import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dialog showing app information, version, and credits
class AboutAppDialog extends StatelessWidget {
  const AboutAppDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.mic,
            color: theme.colorScheme.primary,
            size: 32,
          ),
          const SizedBox(width: 12),
          const Text('Oratore'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Versión', '1.0.0+1'),
            const SizedBox(height: 8),
            _buildInfoRow('Plataforma', 'Flutter'),
            const SizedBox(height: 16),
            
            Text(
              'Descripción',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Oratore es una aplicación de entrenamiento de voz que utiliza '
              'inteligencia artificial para proporcionar retroalimentación '
              'detallada sobre tus habilidades de comunicación y retórica.',
            ),
            const SizedBox(height: 16),
            
            Text(
              'Características',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '• Múltiples modos de práctica\n'
              '• Análisis de IA con Gemini\n'
              '• Seguimiento de progreso\n'
              '• Historial de sesiones\n'
              '• Interfaz intuitiva',
            ),
            const SizedBox(height: 16),
            
            Text(
              'Tecnologías',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '• Flutter & Dart\n'
              '• Google Gemini AI\n'
              '• SQLite\n'
              '• Riverpod\n'
              '• Material Design 3',
            ),
            const SizedBox(height: 16),
            
            Text(
              'Desarrollado con ❤️ para mejorar tus habilidades de comunicación',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _showLicenses(context),
          child: const Text('Licencias'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  void _showLicenses(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'Oratore',
      applicationVersion: '1.0.0+1',
      applicationIcon: Icon(
        Icons.mic,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
      applicationLegalese: '© 2024 Oratore. Todos los derechos reservados.',
    );
  }
}