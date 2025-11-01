import 'package:flutter/material.dart';

/// A versatile settings tile widget that supports different types of controls
class SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool isDestructive;

  const SettingsTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.isDestructive = false,
  });

  /// Creates a switch tile
  factory SettingsTile.switch({
    Key? key,
    required String title,
    String? subtitle,
    Widget? leading,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return SettingsTile(
      key: key,
      title: title,
      subtitle: subtitle,
      leading: leading,
      enabled: enabled,
      trailing: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
      ),
      onTap: enabled ? () => onChanged(!value) : null,
    );
  }

  /// Creates a dropdown tile
  factory SettingsTile.dropdown<T>({
    Key? key,
    required String title,
    String? subtitle,
    Widget? leading,
    required T? value,
    required List<T> items,
    required String Function(T) itemBuilder,
    required ValueChanged<T> onChanged,
    bool enabled = true,
  }) {
    return SettingsTile(
      key: key,
      title: title,
      subtitle: subtitle,
      leading: leading,
      enabled: enabled,
      trailing: DropdownButton<T>(
        value: value,
        underline: const SizedBox(),
        items: items.map((item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(itemBuilder(item)),
          );
        }).toList(),
        onChanged: enabled ? onChanged : null,
      ),
    );
  }

  /// Creates a slider tile
  factory SettingsTile.slider({
    Key? key,
    required String title,
    String? subtitle,
    Widget? leading,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required ValueChanged<double> onChanged,
    bool enabled = true,
  }) {
    return SettingsTile(
      key: key,
      title: title,
      subtitle: subtitle,
      leading: leading,
      enabled: enabled,
      trailing: SizedBox(
        width: 150,
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: enabled ? onChanged : null,
        ),
      ),
    );
  }

  /// Creates an action tile
  factory SettingsTile.action({
    Key? key,
    required String title,
    String? subtitle,
    IconData? icon,
    required VoidCallback onTap,
    bool enabled = true,
    bool isDestructive = false,
  }) {
    return SettingsTile(
      key: key,
      title: title,
      subtitle: subtitle,
      leading: icon != null ? Icon(icon) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: enabled ? onTap : null,
      enabled: enabled,
      isDestructive: isDestructive,
    );
  }

  /// Creates a time picker tile
  factory SettingsTile.time({
    Key? key,
    required String title,
    String? subtitle,
    Widget? leading,
    required int hour,
    required int minute,
    required Function(int hour, int minute) onChanged,
    bool enabled = true,
  }) {
    return SettingsTile(
      key: key,
      title: title,
      subtitle: subtitle,
      leading: leading,
      enabled: enabled,
      trailing: Text(
        '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
        style: const TextStyle(fontSize: 16),
      ),
      onTap: enabled ? () async {
        // This would need to be implemented in the parent widget
        // For now, we'll just show a placeholder
      } : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return ListTile(
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: isDestructive && enabled 
              ? theme.colorScheme.error 
              : enabled 
                  ? null 
                  : theme.disabledColor,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: enabled ? null : theme.disabledColor,
              ),
            )
          : null,
      leading: leading,
      trailing: trailing,
      onTap: onTap,
      enabled: enabled,
    );
  }
}