import 'dart:convert';
import 'package:dio/dio.dart';
import '/core/alerts/app_alerts.dart';
import '/core/constants/app_constants.dart';
import '/features/base/view.dart';

class ExceptionHandler {
  static bool _isLoggingOut = false;
  static Response? handleDioError(DioException error) {
    if (error.response != null) {
      _handleResponseError(error.response!);
      final errorMessage = _extractErrorMessage(error.response!);
      if (errorMessage.isNotEmpty) {
        ShowToastDialog.showToast(errorMessage);
      }

      return error.response;
    } else {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          ShowToastDialog.showToast("Connection timeout. Please try again.");
          break;

        case DioExceptionType.badCertificate:
          ShowToastDialog.showToast("Security certificate error.");
          break;

        case DioExceptionType.cancel:
          // Request was cancelled, usually ignore
          break;

        case DioExceptionType.connectionError:
          ShowToastDialog.showToast(
              "No internet connection. Please check your network.");
          break;

        case DioExceptionType.unknown:
        default:
          ShowToastDialog.showToast(
              "An unexpected error occurred. Please try again.");
      }
      return null;
    }
  }

  static void _handleResponseError(Response response) {
    switch (response.statusCode) {
      case 400:
        ShowToastDialog.showToast(_extractErrorMessage(response));
        break;
      case 401:
        ShowToastDialog.showToast(_extractErrorMessage(response));
        final hadAuthHeader =
            response.requestOptions.headers['Authorization'] != null;
        if (hadAuthHeader && AppConstants.bearerToken.isNotEmpty) {
          _forceLogout();
        }
        break;
      case 403:
        ShowToastDialog.showToast("Forbidden: Access is denied.");
        break;
      case 404:
        ShowToastDialog.showToast(_extractErrorMessage(response));
        break;
      case 422:
        ShowToastDialog.showToast(_extractErrorMessage(response));
        break;
      case 500:
      case 503:
        ShowToastDialog.showToast("Server Error: Please try again later.");
        break;
      default:
        ShowToastDialog.showToast("Unexpected error: ${response.statusCode}");
    }
  }

  static String _extractErrorMessage(Response response) {
    try {
      final data = response.data;
      final decoded = data is String ? jsonDecode(data) : data;

      if (decoded is Map) {
        return decoded["ErrorMessage"]?.toString() ??
            decoded["Message"]?.toString() ??
            '';
      }
    } catch (_) {}
    return '';
  }

  static bool isSuccessResponse(Response response) {
    return response.statusCode == 200 || response.statusCode == 201;
  }

  /// Invalid/expired token: clear the session and drop the user back to
  /// [BaseScreen] (guest mode), wherever in the app they currently are.
  static void _forceLogout() {
    if (_isLoggingOut) return;
    _isLoggingOut = true;
    Future.microtask(() async {
      await AppConstants.clearSessionData();
      final ctx = appNavigatorKey.currentContext;
      if (ctx != null) {
        AppConstants.navigate(ctx, const BaseScreen());
      }
      _isLoggingOut = false;
    });
  }
}
