import 'package:dio/dio.dart';

import '../../domain/entities/activity_query.dart';
import '../models/activity_model.dart';

class ActivityRemoteDataSource {
  const ActivityRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<ActivityModel>> getActivities(ActivityQuery query) async {
    final isSeller = query.isSeller;
    final res = await _dio.get<List<dynamic>>(
      '/activities',
      queryParameters: {
        if (isSeller != null) 'kind': isSeller ? 'seller' : 'buyer',
        if (query.search.isNotEmpty) 'q': query.search,
        'limit': query.limit,
        'offset': query.offset,
      },
    );
    return [
      for (final item in res.data!)
        ActivityModel.fromJson(item as Map<String, dynamic>),
    ];
  }
}
