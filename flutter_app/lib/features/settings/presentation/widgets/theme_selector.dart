import 'package:flutter/material.dart';

/// Widget for selecting between light and dark themes
class ThemeSelector extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onChanged;

  const ThemeSelector({
    super.key,
    required this.isDarkMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Tema'),
      subtitle: Text(isDarkMode ? 'Modo oscuro' : 'Modo claro'),
      leading: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
      trailing: SegmentedButton<bool>(
        segments: const [
          ButtonSegment<bool>(
            value: false,
            icon: Icon(Icons.light_mode, size: 16),
            label: Text('Claro'),
          ),
          ButtonSegment<bool>(
            value: true,
            icon: Icon(Icons.dark_mode, size: 16),
            label: Text('Oscuro'),
          ),
        ],
        selected: {isDarkMode},
        onSelectionChanged: (Set<bool> selection) {
          onChanged(selection.first);
        },
      ),
    );
  }
}