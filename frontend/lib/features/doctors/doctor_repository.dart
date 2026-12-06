import 'package:dio/dio.dart';
import 'package:medicare_app/core/api/api_error.dart';
import 'package:medicare_app/core/api/paged.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';

class DoctorQuery {
  String q = '';
  String spec = '';
  int? minFee;
  int? maxFee;
  double? minRating;
  int? minExp;
  String? available;
  String sort = 'rating';

  Map<String, dynamic> toParams(int page) => {
    if (q.isNotEmpty) 'q': q,
    if (spec.isNotEmpty) 'spec': spec,
    'minFee': ?minFee,
    'maxFee': ?maxFee,
    'minRating': ?minRating,
    'minExp': ?minExp,
    'available': ?available,
    'sort': sort,
    'page': page,
  };
}

class DoctorRepository {
  DoctorRepository(this._dio);

  final Dio _dio;

  Future<Paged<DoctorCard>> search(DoctorQuery query, int page) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/doctors',
        queryParameters: query.toParams(page),
      );
      return Paged.fromJson(res.data!, DoctorCard.fromJson);
    });
  }

  Future<DoctorProfile> byId(int id) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>('/doctors/$id');
      return DoctorProfile.fromJson(res.data!);
    });
  }

  Future<Paged<Review>> reviews(int id, int page) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/doctors/$id/reviews',
        queryParameters: {'page': page},
      );
      return Paged.fromJson(res.data!, Review.fromJson);
    });
  }

  Future<void> addReview(int id, int rating, String comment) async {
    await apiCall(
      () => _dio.post<void>(
        '/doctors/$id/reviews',
        data: {'rating': rating, if (comment.isNotEmpty) 'comment': comment},
      ),
    );
  }

  Future<SlotDay> slots(int id, DateTime date) {
    return apiCall(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        '/doctors/$id/slots',
        queryParameters: {'date': apiDate(date)},
      );
      return SlotDay.fromJson(res.data!);
    });
  }

  Future<List<String>> specializations() {
    return apiCall(() async {
      final res = await _dio.get<List<dynamic>>('/specializations');
      return List<String>.from(res.data!);
    });
  }
}
