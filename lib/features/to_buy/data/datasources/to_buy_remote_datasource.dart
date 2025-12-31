import 'package:joblogic_todo_app/core/constants/api_constants.dart';
import 'package:joblogic_todo_app/core/network/api_client.dart';
import 'package:joblogic_todo_app/features/to_buy/data/models/item_to_buy_model.dart';

abstract class ToBuyRemoteDataSource {
  Future<List<ItemToBuyModel>> getItemsToBuy({
    int page = 1,
    int limit = 10,
    String? category,
    String? sortBy,
    bool ascending = true,
  });

  Future<ItemToBuyModel> getItemDetails(String id);
}

class ToBuyRemoteDataSourceImpl implements ToBuyRemoteDataSource {
  final ApiClient apiClient;

  ToBuyRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<ItemToBuyModel>> getItemsToBuy({
    int page = 1,
    int limit = 10,
    String? category,
    String? sortBy,
    bool ascending = true,
  }) async {
    final queryParams = <String, dynamic>{
      '_page': page,
      '_limit': limit,
    };

    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }

    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['_sort'] = sortBy;
      queryParams['_order'] = ascending ? 'asc' : 'desc';
    }

    final response = await apiClient.get<List<dynamic>>(
      ApiConstants.itemsToBuy,
      queryParameters: queryParams,
    );

    return (response.data as List)
        .map((json) => ItemToBuyModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ItemToBuyModel> getItemDetails(String id) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '${ApiConstants.itemsToBuy}/$id',
    );

    return ItemToBuyModel.fromJson(response.data!);
  }
}

