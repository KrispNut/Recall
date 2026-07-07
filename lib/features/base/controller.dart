import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '/core/alerts/app_alerts.dart';
import '/core/utils/config.dart';
import '/core/local_db/shared_pref.dart';
import 'package:flutter/foundation.dart';
import 'repository.dart';
import '/core/constants/app_constants.dart';

class BaseController extends ChangeNotifier {
  BaseRepository apiHandler = BaseRepository();
  bool isLoading = false;
  int count = 0;
  int mCount = 0;
  List<String> list = [];
  List<String> imagePaths = [];
  bool isDeviceConnected = false;
  bool isAlertSet = false;
  // late StreamSubscription subscription;
  int _index = 0;

  int get index => _index;

  setIndex(val) {
    _index = val;
    notifyListeners();
  }

  Future<void> loadImagesFromFolder() async {
    try {
      isLoading = true;
      notifyListeners();

      String? folderPath = await SharedPref().getScreenshotsFolderPath();
      if (folderPath == null) {
        imagePaths = [];
        isLoading = false;
        notifyListeners();
        return;
      }

      final directory = Directory(folderPath);
      if (!directory.existsSync()) {
        imagePaths = [];
        isLoading = false;
        notifyListeners();
        return;
      }

      final entities = directory.listSync();
      imagePaths = entities
          .where((entity) =>
              entity is File &&
              _isImageFile(entity.path))
          .map((entity) => entity.path)
          .toList();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      print("Error loading images: $e");
      imagePaths = [];
      isLoading = false;
      notifyListeners();
    }
  }

  bool _isImageFile(String path) {
    final imageExtensions = ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'];
    final extension = path.split('.').last.toLowerCase();
    return imageExtensions.contains(extension);
  }

  Future<void> refreshForBranchChange() async {
    setIndex(0);
    notifyListeners();
  }

  set index(int newIndex) {
    _index = newIndex;
    notifyListeners();
  }

  void setAlert(bool status) {
    isAlertSet = status;
    notifyListeners();
  }
}
