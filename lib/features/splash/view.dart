import 'dart:io';
import 'dart:async';
import '/generated/assets.dart';
import '/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '/core/theme/theme_service.dart';
import 'package:provider/provider.dart';
import '/core/local_db/shared_pref.dart';
import '/core/constants/app_constants.dart';
import '/core/network/network_monitor.dart';
import 'package:recall/features/base/view.dart';
import 'package:recall/core/widgets/loader.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    NetworkMonitor().pause();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeApp());
  }

  @override
  void dispose() {
    NetworkMonitor().resume();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    await Future.wait([
      _bootstrap(),
      _requestStoragePermission(),
      Future.delayed(const Duration(seconds: 5)),
    ]);

    if (!mounted) return;

    String? savedPath = await SharedPref().getScreenshotsFolderPath();
    if (savedPath == null) {
      await _selectScreenshotsFolder();
    }

    if (!mounted) return;
    AppConstants.navigate(context, const BaseScreen());
  }

  Future<void> _requestStoragePermission() async {
    PermissionStatus status;

    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      if (androidInfo.version.sdkInt >= 33) {
        status = await Permission.photos.request();
      } else {
        status = await Permission.storage.request();
      }
    } else {
      status = await Permission.photos.request();
    }

    if (status.isGranted) {
      print("Permission Granted! You can now access the screenshots.");
    } else if (status.isDenied) {
      print("Permission Denied.");
    } else if (status.isPermanentlyDenied) {
      print("Permission Permanently Denied. Directing to settings.");
      await openAppSettings();
    }
  }

  Future<void> _selectScreenshotsFolder() async {
    String? selectedPath = await FilePicker.platform.getDirectoryPath();

    if (selectedPath != null) {
      await SharedPref().setScreenshotsFolderPath(selectedPath);
      print("Screenshots folder selected: $selectedPath");
    } else {
      print("No folder selected.");
    }
  }

  Future<void> _bootstrap() async {
    final targetTheme = AppConstants.currentTheme;
    await SharedPref()
        .setTheme(targetTheme == ThemeMode.dark ? 'dark' : 'light');

    AppConstants.currentTheme = targetTheme;
    if (!mounted) return;

    Provider.of<ThemeService>(context, listen: false).setTheme(targetTheme);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              Assets.images.splash.path,
              fit: BoxFit.cover,
              gaplessPlayback: true,
            )
                .animate()
                .fadeIn(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                )
                .scale(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  begin: const Offset(1.03, 1.03),
                  end: const Offset(1.0, 1.0),
                ),
            Positioned(
              top: screenHeight * 0.7,
              left: 0,
              right: 0,
              child: Center(
                child: const Loader(
                  variant: LoaderVariant.dotMatrix,
                  size: 40.0,
                ).animate().fadeIn(
                    delay: const Duration(milliseconds: 350),
                    duration: const Duration(milliseconds: 400)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
