import 'package:joblogic_todo_app/core/constants/api_constants.dart';
import 'package:joblogic_todo_app/core/network/api_client.dart';
import 'package:joblogic_todo_app/features/to_call/data/models/person_to_call_model.dart';

abstract class ToCallRemoteDataSource {
  Future<List<PersonToCallModel>> getPersonsToCall({
    int page = 1,
    int limit = 10,
    String? filter,
    String? priority,
  });

  Future<PersonToCallModel> markAsCalled(String id);
}

class ToCallRemoteDataSourceImpl implements ToCallRemoteDataSource {
  final ApiClient apiClient;

  ToCallRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<PersonToCallModel>> getPersonsToCall({
    int page = 1,
    int limit = 10,
    String? filter,
    String? priority,
  }) async {
    final queryParams = <String, dynamic>{
      '_page': page,
      '_limit': limit,
    };

    if (filter != null && filter.isNotEmpty) {
      queryParams['q'] = filter;
    }

    if (priority != null && priority.isNotEmpty) {
      queryParams['priority'] = priority;
    }

    final response = await apiClient.get<List<dynamic>>(
      ApiConstants.personsToCall,
      queryParameters: queryParams,
    );

    return (response.data as List)
        .map((json) => PersonToCallModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<PersonToCallModel> markAsCalled(String id) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '${ApiConstants.personsToCall}/$id',
      data: {
        'isCalled': true,
        'lastCalledAt': DateTime.now().toIso8601String(),
      },
    );

    return PersonToCallModel.fromJson(response.data!);
  }
}

