import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/exceptions.dart';
import '../../core/permissions/permission_service.dart';
import '../../core/utils/logger.dart';

/// Widget that handles permission requests with user-friendly UI
class PermissionHandlerWidget extends ConsumerStatefulWidget {
  final PermissionType permissionType;
  final Widget child;
  final VoidCallback? onPermissionGranted;
  final VoidCallback? onPermissionDenied;
  final bool showExplanation;
  final String? customTitle;
  final String? customMessage;

  const PermissionHandlerWidget({
    super.key,
    required this.permissionType,
    required this.child,
    this.onPermissionGranted,
    this.onPermissionDenied,
    this.showExplanation = true,
    this.customTitle,
    this.customMessage,
  });

  @override
  ConsumerState<PermissionHandlerWidget> createState() => _PermissionHandlerWidgetState();
}

class _PermissionHandlerWidgetState extends ConsumerState<PermissionHandlerWidget> {
  final PermissionService _permissionService = PermissionService.instance;
  bool _isCheckingPermission = false;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    if (_isCheckingPermission) return;
    
    setState(() {
      _isCheckingPermission = true;
    });

    try {
      bool hasPermission = false;
      
      switch (widget.permissionType) {
        case PermissionType.microphone:
          hasPermission = await _permissionService.hasMicrophonePermission();
          break;
        case PermissionType.storage:
          hasPermission = await _permissionService.hasStoragePermission();
          break;
        case PermissionType.notification:
          hasPermission = await _permissionService.hasNotificationPermission();
          break;
      }

      setState(() {
        _hasPermission = hasPermission;
        _isCheckingPermission = false;
      });

      if (hasPermission) {
        widget.onPermissionGranted?.call();
      }
    } catch (e) {
      Logger.error('Failed to check permission', error: e);
      setState(() {
        _isCheckingPermission = false;
        _hasPermission = false;
      });
    }
  }

  Future<void> _requestPermission() async {
    try {
      PermissionResult result;
      
      switch (widget.permissionType) {
        case PermissionType.microphone:
          result = await _permissionService.requestMicrophonePermission();
          break;
        case PermissionType.storage:
          result = await _permissionService.requestStoragePermission();
          break;
        case PermissionType.notification:
          result = await _permissionService.requestNotificationPermission();
          break;
      }

      if (result.isGranted) {
        setState(() {
          _hasPermission = true;
        });
        widget.onPermissionGranted?.call();
      } else {
        widget.onPermissionDenied?.call();
        
        if (result.isPermanentlyDenied) {
          _showPermanentlyDeniedDialog(result.message);
        } else if (result.shouldShowRationale) {
          _showRationaleDialog(result.message);
        }
      }
    } catch (e) {
      Logger.error('Failed to request permission', error: e);
      widget.onPermissionDenied?.call();
      _showErrorDialog(e.toString());
    }
  }

  void _showRationaleDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(_getPermissionTitle()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            if (widget.showExplanation) ...[
              const SizedBox(height: 16),
              Text(
                _getPermissionExplanation(),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onPermissionDenied?.call();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _requestPermission();
            },
            child: const Text('Grant Permission'),
          ),
        ],
      ),
    );
  }

  void _showPermanentlyDeniedDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('${_getPermissionTitle()} Required'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 16),
            Text(
              'To enable this permission, please:',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            const Text('1. Tap "Open Settings" below'),
            const Text('2. Find "Permissions" or "App Permissions"'),
            const Text('3. Enable the required permission'),
            const Text('4. Return to the app'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onPermissionDenied?.call();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _permissionService.openAppSettings();
              // Check permission again after user returns from settings
              Future.delayed(const Duration(seconds: 1), _checkPermission);
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Error'),
        content: Text('An error occurred while requesting permission: $error'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onPermissionDenied?.call();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _getPermissionTitle() {
    return widget.customTitle ?? _permissionService.getPermissionTitle(widget.permissionType);
  }

  String _getPermissionExplanation() {
    return widget.customMessage ?? _permissionService.getPermissionExplanation(widget.permissionType);
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingPermission) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (!_hasPermission && _permissionService.isEssentialPermission(widget.permissionType)) {
      return _buildPermissionRequestUI();
    }

    return widget.child;
  }

  Widget _buildPermissionRequestUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getPermissionIcon(),
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              _getPermissionTitle(),
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              _getPermissionExplanation(),
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _requestPermission,
              icon: const Icon(Icons.security),
              label: const Text('Grant Permission'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                widget.onPermissionDenied?.call();
              },
              child: const Text('Skip for now'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPermissionIcon() {
    switch (widget.permissionType) {
      case PermissionType.microphone:
        return Icons.mic;
      case PermissionType.storage:
        return Icons.storage;
      case PermissionType.notification:
        return Icons.notifications;
    }
  }
}

/// Simplified widget for quick permission checks
class QuickPermissionCheck extends ConsumerWidget {
  final PermissionType permissionType;
  final Widget child;
  final Widget? fallback;

  const QuickPermissionCheck({
    super.key,
    required this.permissionType,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<bool>(
      future: _checkPermission(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final hasPermission = snapshot.data ?? false;
        
        if (hasPermission) {
          return child;
        }

        return fallback ?? _buildNoPermissionWidget(context);
      },
    );
  }

  Future<bool> _checkPermission() async {
    final service = PermissionService.instance;
    
    switch (permissionType) {
      case PermissionType.microphone:
        return service.hasMicrophonePermission();
      case PermissionType.storage:
        return service.hasStoragePermission();
      case PermissionType.notification:
        return service.hasNotificationPermission();
    }
  }

  Widget _buildNoPermissionWidget(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.block,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Permission Required',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'This feature requires ${permissionType.name} permission.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}