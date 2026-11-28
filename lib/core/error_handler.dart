import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String getMessage(dynamic error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Unable to connect to the server';
      }

      final data = error.response?.data;

      if (data is Map) {
        final message = data['message']?.toString();

        final errors = data['errors'];

        if (errors is List && errors.isNotEmpty) {
          final details = errors
              .whereType<Map>()
              .map((item) => item['message']?.toString() ?? '')
              .where((item) => item.isNotEmpty)
              .join('\n');

          if (details.isNotEmpty) {
            return [
              if (message != null && message.isNotEmpty) message,
              details,
            ].join('\n');
          }
        }

        if (message != null && message.isNotEmpty) {
          return message;
        }
      }
    }

    return 'Something went wrong. Please try again.';
  }
}