import 'package:joblogic_todo_app/core/constants/api_constants.dart';
import 'package:joblogic_todo_app/core/network/api_client.dart';
import 'package:joblogic_todo_app/features/sync/data/models/sync_item_model.dart';

abstract class SyncRemoteDataSource {
  Future<void> syncItem(SyncItemModel item);
  Future<void> syncBatch(List<SyncItemModel> items);
}

class SyncRemoteDataSourceImpl implements SyncRemoteDataSource {
  final ApiClient apiClient;

  SyncRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<void> syncItem(SyncItemModel item) async {
    await apiClient.post(
      ApiConstants.syncItems,
      data: {
        'action': item.action,
        'payload': item.payload,
        'createdAt': item.createdAt.toIso8601String(),
      },
    );
  }

  @override
  Future<void> syncBatch(List<SyncItemModel> items) async {
    await apiClient.post(
      '${ApiConstants.syncItems}/batch',
      data: {
        'items': items.map((item) => {
          'action': item.action,
          'payload': item.payload,
          'createdAt': item.createdAt.toIso8601String(),
        }).toList(),
      },
    );
  }
}

