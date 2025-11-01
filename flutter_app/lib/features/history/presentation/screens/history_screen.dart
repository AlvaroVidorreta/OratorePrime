import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/session_history_tile.dart';
import '../providers/history_providers.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSelectionMode = false;
  final Set<String> _selectedSessions = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final searchQuery = ref.watch(searchQueryProvider);
    final selectedFilter = ref.watch(selectedFilterProvider);

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(
          _isSelectionMode 
              ? '${_selectedSessions.length} seleccionadas'
              : 'Historial',
          style: AppTextStyles.titleLarge.copyWith(
            color: colorScheme.onBackground,
          ),
        ),
        backgroundColor: colorScheme.background,
        elevation: 0,
        leading: _isSelectionMode
            ? IconButton(
                onPressed: _exitSelectionMode,
                icon: Icon(
                  Icons.close,
                  color: colorScheme.onBackground,
                ),
              )
            : IconButton(
                onPressed: () => context.pop(),
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: colorScheme.onBackground,
                ),
              ),
        actions: [
          if (_isSelectionMode) ...[
            IconButton(
              onPressed: _selectedSessions.isNotEmpty ? _deleteSelectedSessions : null,
              icon: Icon(
                Icons.delete_outline,
                color: _selectedSessions.isNotEmpty 
                    ? AppColors.error 
                    : colorScheme.onBackground.withOpacity(0.5),
              ),
            ),
          ] else ...[
            IconButton(
              onPressed: () => _showFilterDialog(),
              icon: Icon(
                Icons.filter_list_outlined,
                color: selectedFilter != HistoryFilter.all 
                    ? AppColors.primary 
                    : colorScheme.onBackground,
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: colorScheme.onBackground,
              ),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'select',
                  child: Row(
                    children: [
                      Icon(Icons.checklist),
                      SizedBox(width: 8),
                      Text('Seleccionar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'export',
                  child: Row(
                    children: [
                      Icon(Icons.download_outlined),
                      SizedBox(width: 8),
                      Text('Exportar'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'clear_all',
                  child: Row(
                    children: [
                      Icon(Icons.clear_all),
                      SizedBox(width: 8),
                      Text('Limpiar todo'),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'select':
                    _enterSelectionMode();
                    break;
                  case 'export':
                    _showExportDialog();
                    break;
                  case 'clear_all':
                    _showClearAllDialog();
                    break;
                }
              },
            ),
          ],
        ],
        bottom: _isSelectionMode 
            ? null 
            : PreferredSize(
                preferredSize: const Size.fromHeight(120),
                child: Column(
                  children: [
                    // Search Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingXl,
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Buscar sesiones...',
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                          suffixIcon: searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    ref.read(searchQueryProvider.notifier).state = '';
                                  },
                                  icon: const Icon(Icons.clear),
                                )
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                            borderSide: BorderSide(
                              color: colorScheme.outline.withOpacity(0.3),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingLg,
                            vertical: AppDimensions.paddingMd,
                          ),
                        ),
                        onChanged: (value) {
                          ref.read(searchQueryProvider.notifier).state = value;
                        },
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),

                    // Filter Tabs
                    TabBar(
                      controller: _tabController,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: colorScheme.onBackground.withOpacity(0.6),
                      indicatorColor: AppColors.primary,
                      indicatorWeight: 3,
                      labelStyle: AppTextStyles.labelLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: AppTextStyles.labelLarge,
                      tabs: const [
                        Tab(text: 'Todas'),
                        Tab(text: 'Completadas'),
                        Tab(text: 'Pendientes'),
                        Tab(text: 'Favoritas'),
                      ],
                      onTap: (index) {
                        final filter = HistoryFilter.values[index];
                        ref.read(selectedFilterProvider.notifier).state = filter;
                      },
                    ),
                  ],
                ),
              ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSessionsList(HistoryFilter.all),
          _buildSessionsList(HistoryFilter.completed),
          _buildSessionsList(HistoryFilter.incomplete),
          _buildSessionsList(HistoryFilter.favorites),
        ],
      ),
    );
  }

  Widget _buildSessionsList(HistoryFilter filter) {
    final sessionsAsync = ref.watch(filteredSessionsProvider(filter));

    return sessionsAsync.when(
      data: (sessions) {
        if (sessions.isEmpty) {
          return _buildEmptyState(filter);
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(filteredSessionsProvider(filter));
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.paddingMd,
            ),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              final isSelected = _selectedSessions.contains(session.id);

              return SessionHistoryTile(
                session: session,
                isSelected: isSelected,
                showDeleteButton: _isSelectionMode,
                onTap: _isSelectionMode
                    ? () => _toggleSessionSelection(session.id)
                    : () => context.go('/results/${session.id}'),
                onDelete: () => _deleteSession(session.id),
              );
            },
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) => _buildErrorState(error),
    );
  }

  Widget _buildEmptyState(HistoryFilter filter) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String title;
    String subtitle;
    IconData icon;

    switch (filter) {
      case HistoryFilter.all:
        title = 'No hay sesiones';
        subtitle = 'Comienza tu primera práctica para ver tu historial aquí';
        icon = Icons.history;
        break;
      case HistoryFilter.completed:
        title = 'No hay sesiones completadas';
        subtitle = 'Las sesiones con análisis completo aparecerán aquí';
        icon = Icons.check_circle_outline;
        break;
      case HistoryFilter.incomplete:
        title = 'No hay sesiones pendientes';
        subtitle = 'Las sesiones sin completar aparecerán aquí';
        icon = Icons.pending_outlined;
        break;
      case HistoryFilter.favorites:
        title = 'No hay favoritas';
        subtitle = 'Marca sesiones como favoritas para acceso rápido';
        icon = Icons.favorite_outline;
        break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: colorScheme.onBackground.withOpacity(0.5),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Text(
              title,
              style: AppTextStyles.titleLarge.copyWith(
                color: colorScheme.onBackground,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              subtitle,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colorScheme.onBackground.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            if (filter == HistoryFilter.all) ...[
              const SizedBox(height: AppDimensions.spacing2xl),
              ElevatedButton(
                onPressed: () => context.go('/practice-setup'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Comenzar Práctica'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Text(
              'Error al cargar historial',
              style: AppTextStyles.titleLarge.copyWith(
                color: colorScheme.onBackground,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              'No pudimos cargar tu historial de sesiones. Por favor, inténtalo de nuevo.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colorScheme.onBackground.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacing2xl),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(filteredSessionsProvider);
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  void _enterSelectionMode() {
    setState(() {
      _isSelectionMode = true;
      _selectedSessions.clear();
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedSessions.clear();
    });
  }

  void _toggleSessionSelection(String sessionId) {
    setState(() {
      if (_selectedSessions.contains(sessionId)) {
        _selectedSessions.remove(sessionId);
      } else {
        _selectedSessions.add(sessionId);
      }
    });
  }

  void _deleteSession(String sessionId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar sesión?'),
        content: const Text(
          'Esta acción no se puede deshacer. ¿Estás seguro de que quieres eliminar esta sesión?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await ref.read(historyActionsProvider.notifier).deleteSession(sessionId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sesión eliminada'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error al eliminar: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _deleteSelectedSessions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar ${_selectedSessions.length} sesiones?'),
        content: const Text(
          'Esta acción no se puede deshacer. ¿Estás seguro de que quieres eliminar las sesiones seleccionadas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await ref.read(historyActionsProvider.notifier)
                    .deleteMultipleSessions(_selectedSessions.toList());
                _exitSelectionMode();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${_selectedSessions.length} sesiones eliminadas'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error al eliminar: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtrar por',
              style: AppTextStyles.titleLarge.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            ...PracticeMode.values.map((mode) => ListTile(
              leading: Icon(Icons.mic_outlined),
              title: Text(mode.title),
              onTap: () {
                Navigator.of(context).pop();
                // Apply mode filter
              },
            )),
            const SizedBox(height: AppDimensions.spacingMd),
            ...DifficultyLevel.values.map((difficulty) => ListTile(
              leading: Icon(Icons.speed_outlined),
              title: Text(difficulty.label),
              onTap: () {
                Navigator.of(context).pop();
                // Apply difficulty filter
              },
            )),
          ],
        ),
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar Historial'),
        content: const Text(
          'Esta función estará disponible próximamente. Podrás exportar tu historial en formato CSV o PDF.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Limpiar todo el historial?'),
        content: const Text(
          'Esta acción eliminará permanentemente todas tus sesiones de práctica. ¿Estás seguro?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await ref.read(historyActionsProvider.notifier).clearAllSessions();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Historial limpiado'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error al limpiar: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Limpiar Todo'),
          ),
        ],
      ),
    );
  }
}