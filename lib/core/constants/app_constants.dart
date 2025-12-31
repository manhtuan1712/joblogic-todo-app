class AppConstants {
  static const String appName = 'Joblogic Todo';

  // Sync status
  static const String syncPending = 'pending';
  static const String syncInProgress = 'in_progress';
  static const String syncCompleted = 'completed';
  static const String syncFailed = 'failed';

  // Sync actions
  static const String actionCreate = 'create';
  static const String actionUpdate = 'update';
  static const String actionDelete = 'delete';
  static const String actionSell = 'sell';

  // Shared preferences keys
  static const String lastSyncedKey = 'last_synced';
  static const String toCallLastSyncedKey = 'to_call_last_synced';
  static const String toBuyLastSyncedKey = 'to_buy_last_synced';
}
