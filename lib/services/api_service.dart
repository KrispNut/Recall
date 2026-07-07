import 'package:dio/dio.dart';
import '/core/constants/app_constants.dart';
import '/services/exception_handler.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: Duration(seconds: 35),
      receiveTimeout: Duration(seconds: 35),
      responseType: ResponseType.json,
    ),
  );

  Future<Response?> getRequestResponse(String url,
      {bool applyAuth = true, bool silent = false}) async {
    try {
      final response = await _dio.get(
        url,
        options: Options(
          headers: applyAuth
              ? {
                  'Authorization': 'Bearer ${AppConstants.bearerToken}',
                }
              : {},
        ),
      );
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        // handle the Dio error first
        ExceptionHandler.handleDioError(e);
        return e.response; // return the actual response
      } else {
        // Silent callers (e.g. splash's retry-every-2s loop) already show
        // their own loader/dialog for a dropped connection - skip the
        // generic "no internet" toast so it doesn't spam on every retry.
        final isSilencedConnectionError =
            silent && e.type == DioExceptionType.connectionError;
        if (!isSilencedConnectionError) {
          ExceptionHandler.handleDioError(e);
        }
        return null; // network / unknown errors
      }
    }
  }

  Future<Response?> postRequestResponse(
    String url, {
    Map<String, dynamic>? body,
    bool applyAuth = true,
  }) async {
    try {
      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          headers: applyAuth
              ? {
                  'Authorization': 'Bearer ${AppConstants.bearerToken}',
                  'Content-Type': 'application/json',
                }
              : {
                  'Content-Type': 'application/json',
                },
        ),
      );
      return response;
    } on DioException catch (e) {
      if (e.response != null) {
        // handle the Dio error first
        ExceptionHandler.handleDioError(e);
        return e.response; // return the actual response
      } else {
        ExceptionHandler.handleDioError(e);
        return null; // network / unknown errors
      }
    }
  }

  static bool handleResponseStatus(Response response) {
    return ExceptionHandler.isSuccessResponse(response);
  }
}
