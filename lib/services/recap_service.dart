
import 'package:dio/dio.dart';

import '../models/recap.dart';

class RecapService {
  final Dio dio;

  RecapService({required this.dio});

  Future<Recap> getTodayRecap() async {
    try {
      final response = await dio.get('/api/recap/today');

      return Recap.fromJson(
        Map<String, dynamic>.from(response.data['data']),
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  Future<Recap> getRecap({
    String? from,
    String? to,
  }) async {
    try {
      final response = await dio.get(
        '/api/recap',
        queryParameters: {
          'from': ?from,
          'to': ?to,
        },
      );

      return Recap.fromJson(
        Map<String, dynamic>.from(response.data['data']),
      );
    } on DioException catch (e) {
      throw Exception(_getErrorMessage(e));
    }
  }

  String _getErrorMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return e.message ?? 'Failed to load recap.';
  }
}