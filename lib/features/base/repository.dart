import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '/core/constants/app_constants.dart';
import '/services/api_end_points.dart';
import '/services/api_service.dart';

class BaseRepository {
  final ApiService _apiService = ApiService();
}
