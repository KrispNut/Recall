import 'dart:io';
import 'dart:async';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import '/core/alerts/app_alerts.dart';

class NetworkMonitor {
  static final NetworkMonitor _instance = NetworkMonitor._internal();
  factory NetworkMonitor() => _instance;
  NetworkMonitor._internal();

  bool _isDialogVisible = false;
  bool _hasDetectedDisconnect = false;
  bool _paused = false;
  Timer? _timer;

  // Screens like splash run their own connectivity flow (a plain loader
  // during a retry window, then their own "connection lost" dialog). Pause
  // the global auto-popup there so the two don't fight over the same
  // dialog. startMonitoring() always auto-resumes, since explicitly
  // (re)starting monitoring is itself a request to be active again.
  void pause() => _paused = true;
  void resume() => _paused = false;

  void startMonitoring({VoidCallback? onReconnected}) {
    _timer?.cancel();
    _paused = false;
    // Real internet may never have dropped (e.g. the dialog was shown
    // because an API call failed/timed out, not because of a real outage).
    // Only fire onReconnected once we've actually witnessed a disconnect -
    // otherwise the very first ping below would look like a "reconnect"
    // and immediately retrigger the caller in a loop.
    _hasDetectedDisconnect = false;
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (_paused) return;
      bool isConnected = await hasInternet();
      final context = appNavigatorKey.currentContext;

      if (context == null) return;

      if (!isConnected) {
        _hasDetectedDisconnect = true;
        if (!_isDialogVisible) showNoInternetDialog(context);
      } else if (_isDialogVisible && _hasDetectedDisconnect) {
        Navigator.of(context, rootNavigator: true).pop();
        _isDialogVisible = false;
        onReconnected?.call();
      }
    });
  }

  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('www.google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void showNoInternetDialog(BuildContext context) {
    if (_isDialogVisible) return;
    _isDialogVisible = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.8),
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                    height: 150,
                    child: Lottie.asset('assets/lottie/no_internet.json')),
                const SizedBox(height: 20),
                Text(
                  'Connection Lost',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Please check your internet connection to continue using the app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }
}
