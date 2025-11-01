import 'package:flutter/material.dart';

/// Dialog for managing user data (export, import, clear)
class DataManagementDialog extends StatelessWidget {
  final VoidCallback onExport;
  final VoidCallback onImport;
  final VoidCallback onClearCache;
  final VoidCallback onDeleteAllData;

  const DataManagementDialog({
    super.key,
    required this.onExport,
    required this.onImport,
    required this.onClearCache,
    required this.onDeleteAllData,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Gestión de Datos'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Administra tus datos de la aplicación. Puedes exportar tus sesiones, importar datos de respaldo, o limpiar el almacenamiento.',
          ),
          const SizedBox(height: 16),
          _buildDataOption(
            context,
            icon: Icons.file_download,
            title: 'Exportar datos',
            subtitle: 'Guardar sesiones y configuración',
            onTap: () {
              Navigator.of(context).pop();
              onExport();
            },
          ),
          _buildDataOption(
            context,
            icon: Icons.file_upload,
            title: 'Importar datos',
            subtitle: 'Restaurar desde respaldo',
            onTap: () {
              Navigator.of(context).pop();
              onImport();
            },
          ),
          _buildDataOption(
            context,
            icon: Icons.cleaning_services,
            title: 'Limpiar caché',
            subtitle: 'Liberar espacio temporal',
            onTap: () {
              Navigator.of(context).pop();
              onClearCache();
            },
          ),
          _buildDataOption(
            context,
            icon: Icons.delete_forever,
            title: 'Eliminar todos los datos',
            subtitle: 'Borrar sesiones y configuración',
            isDestructive: true,
            onTap: () {
              Navigator.of(context).pop();
              _showDeleteConfirmation(context);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }

  Widget _buildDataOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? theme.colorScheme.error : null,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? theme.colorScheme.error : null,
        ),
      ),
      subtitle: Text(subtitle),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar todos los datos'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar todos los datos? '
          'Esto incluye todas las sesiones de práctica, configuración y caché. '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onDeleteAllData();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar todo'),
          ),
        ],
      ),
    );
  }
}