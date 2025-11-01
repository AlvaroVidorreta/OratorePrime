import 'package:flutter/material.dart';

/// Widget for selecting the app language
class LanguageSelector extends StatelessWidget {
  final String currentLocale;
  final ValueChanged<String> onChanged;

  const LanguageSelector({
    super.key,
    required this.currentLocale,
    required this.onChanged,
  });

  static const Map<String, String> _languages = {
    'es': 'Español',
    'en': 'English',
    'fr': 'Français',
    'pt': 'Português',
  };

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Idioma'),
      subtitle: Text(_languages[currentLocale] ?? currentLocale),
      leading: const Icon(Icons.language),
      trailing: DropdownButton<String>(
        value: currentLocale,
        underline: const SizedBox(),
        items: _languages.entries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(entry.value),
          );
        }).toList(),
        onChanged: (String? newLocale) {
          if (newLocale != null) {
            onChanged(newLocale);
          }
        },
      ),
    );
  }
}