import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:joblogic_todo_app/core/theme/app_theme.dart';
import 'package:joblogic_todo_app/core/utils/date_formatter.dart';
import 'package:joblogic_todo_app/features/sync/presentation/bloc/sync_bloc.dart';

class SyncPage extends StatefulWidget {
  const SyncPage({super.key});

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _syncIconController;

  @override
  void initState() {
    super.initState();
    _syncIconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    context.read<SyncBloc>().add(CheckPendingSync());
  }

  @override
  void dispose() {
    _syncIconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackground,
      appBar: AppBar(
        title: const Text(
          'Sync',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.syncColor,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: BlocConsumer<SyncBloc, SyncState>(
        listener: (context, state) {
          if (state is SyncInProgress) {
            _syncIconController.repeat();
          } else {
            _syncIconController.stop();
            _syncIconController.reset();
          }

          if (state is SyncSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Sync completed successfully!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
          }

          if (state is SyncError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSyncStatus(state),
                const SizedBox(height: 24),
                _buildConnectionStatus(state),
                const SizedBox(height: 24),
                _buildPendingItems(state),
                const SizedBox(height: 24),
                _buildSyncButton(state),
                const SizedBox(height: 24),
                _buildInfoCard(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSyncStatus(SyncState state) {
    String statusText = 'Unknown';
    IconData statusIcon = Icons.help_outline;
    Color statusColor = AppTheme.textLight;

    if (state is SyncIdle) {
      if (state.pendingCount == 0) {
        statusText = 'All synced';
        statusIcon = Icons.check_circle;
        statusColor = AppTheme.successColor;
      } else {
        statusText = '${state.pendingCount} items pending';
        statusIcon = Icons.pending;
        statusColor = AppTheme.warningColor;
      }
    } else if (state is SyncInProgress) {
      statusText = 'Syncing...';
      statusIcon = Icons.sync;
      statusColor = AppTheme.syncColor;
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.syncColor, AppTheme.syncColor.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.syncColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          RotationTransition(
            turns: _syncIconController,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                statusIcon,
                size: 48,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            statusText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (state is SyncIdle && state.lastSyncTime != null) ...[
            const SizedBox(height: 8),
            Text(
              'Last synced: ${DateFormatter.formatRelative(state.lastSyncTime!)}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConnectionStatus(SyncState state) {
    bool isOnline = true;
    if (state is SyncIdle) {
      isOnline = state.isOnline;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isOnline
                  ? AppTheme.successColor.withOpacity(0.1)
                  : AppTheme.errorColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isOnline ? Icons.wifi : Icons.wifi_off,
              color: isOnline ? AppTheme.successColor : AppTheme.errorColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  isOnline
                      ? 'Ready to sync data'
                      : 'Changes will sync when online',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: isOnline ? AppTheme.successColor : AppTheme.errorColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingItems(SyncState state) {
    int pendingCount = 0;
    if (state is SyncIdle) {
      pendingCount = state.pendingCount;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.pending_actions,
                  color: AppTheme.warningColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pending Sync Items',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '$pendingCount items waiting to sync',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: pendingCount > 0
                      ? AppTheme.warningColor.withOpacity(0.1)
                      : AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$pendingCount',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: pendingCount > 0
                        ? AppTheme.warningColor
                        : AppTheme.successColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSyncButton(SyncState state) {
    final bool isLoading = state is SyncInProgress;
    bool isOnline = true;
    int pendingCount = 0;

    if (state is SyncIdle) {
      isOnline = state.isOnline;
      pendingCount = state.pendingCount;
    }

    final bool canSync = isOnline && pendingCount > 0 && !isLoading;

    return ElevatedButton.icon(
      onPressed: canSync
          ? () {
              context.read<SyncBloc>().add(StartSync());
            }
          : null,
      icon: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(Colors.white),
              ),
            )
          : const Icon(Icons.sync),
      label: Text(
        isLoading
            ? 'Syncing...'
            : pendingCount == 0
                ? 'All Synced'
                : 'Sync Now',
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.syncColor,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppTheme.textLight,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.infoColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.infoColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: AppTheme.infoColor,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Offline Mode',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.infoColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'When offline, your changes are saved locally and will automatically sync when you\'re back online.',
                  style: TextStyle(
                    color: AppTheme.infoColor.withOpacity(0.8),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

