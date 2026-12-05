import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';
import 'package:medicare_app/features/pharmacy/cart_provider.dart';
import 'package:medicare_app/features/pharmacy/models/order.dart';

class OrderRepository {
  OrderRepository(this._dio);

  final Dio _dio;

  Future<Order> place(List<CartLine> lines, int? prescriptionId) {
    return apiCall(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/orders',
        data: {
          'items': [
            for (final l in lines) {'medicineId': l.medicineId, 'qty': l.qty},
          ],
          'prescriptionId': ?prescriptionId,
        },
      );
      return Order.fromJson(res.data!);
    });
  }

  Future<Paged<Order>> list({
    OrderStatus? status,
    String q = '',
    int page = 0,
  }) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/orders',
        queryParameters: {
          'status': ?status?.api,
          if (q.isNotEmpty) 'q': q,
          'page': page,
        },
      );
      return Paged.fromJson(res.data!, Order.fromJson);
    });
  }

  Future<void> setStatus(int id, OrderStatus status) async {
    await apiCall(
      () =>
          _dio.patch<void>('/orders/$id/status', data: {'status': status.api}),
    );
  }
}
