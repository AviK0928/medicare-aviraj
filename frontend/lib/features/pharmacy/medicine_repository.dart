import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';
import 'package:medicare_app/features/pharmacy/models/medicine.dart';

class MedicineRepository {
  MedicineRepository(this._dio);

  final Dio _dio;

  Future<Paged<Medicine>> search({
    String q = '',
    String category = '',
    bool lowStock = false,
    int page = 0,
  }) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/medicines',
        queryParameters: {
          if (q.isNotEmpty) 'q': q,
          if (category.isNotEmpty) 'category': category,
          if (lowStock) 'lowStock': true,
          'page': page,
        },
      );
      return Paged.fromJson(res.data!, Medicine.fromJson);
    });
  }

  Future<List<String>> categories() {
    return apiCall(() async {
      final res = await _dio.get<List<dynamic>>('/medicines/categories');
      return List<String>.from(res.data!);
    });
  }

  Future<void> create(Map<String, dynamic> body) async {
    await apiCall(() => _dio.post<void>('/medicines', data: body));
  }

  Future<void> update(int id, Map<String, dynamic> body) async {
    await apiCall(() => _dio.put<void>('/medicines/$id', data: body));
  }

  Future<void> delete(int id) async {
    await apiCall(() => _dio.delete<void>('/medicines/$id'));
  }
}
