import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lottie/lottie.dart';
import '/core/theme/app_colors.dart';
import '/core/theme/textfont_styles.dart';
import '/generated/assets.dart';

/// Global navigator key so toasts/loaders can be shown without a [BuildContext].
/// Must be attached to the [MaterialApp]'s `navigatorKey`.
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

enum ToastPosition { top, bottom, center }

/// Drop-in replacement for the old flutter_easyloading based dialog.
/// Keeps the same static API (`showToast`, `showLoader`, `closeLoader`,
/// `funcShowSnackBar`) so existing call sites don't need to change.
class ShowToastDialog {
  static OverlayEntry? _loaderEntry;
  static OverlayEntry? _toastEntry;
  static Timer? _toastTimer;

  static OverlayState? get _overlay => appNavigatorKey.currentState?.overlay;

  /// Inserting into the Overlay calls setState on it, which isn't allowed
  /// while the widget tree is mid-build (e.g. from a controller constructor
  /// triggered by a Consumer). In that case, defer until after the frame.
  static void _insert(OverlayState overlay, OverlayEntry entry) {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        overlay.insert(entry);
      });
    } else {
      overlay.insert(entry);
    }
  }

  /// Mirrors [_insert]: only remove once the entry is actually mounted,
  /// otherwise wait until after the frame that inserts it.
  static void _remove(OverlayEntry entry) {
    if (entry.mounted) {
      entry.remove();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (entry.mounted) entry.remove();
      });
    }
  }

  static void showToast(
    String? errorMessage, {
    ToastPosition position = ToastPosition.top,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (errorMessage == null) return;
    final overlay = _overlay;
    if (overlay == null) return;

    final message = extractErrorMessage(errorMessage);

    _toastTimer?.cancel();
    if (_toastEntry != null) _remove(_toastEntry!);

    final entry = OverlayEntry(
      builder: (context) => _ToastWidget(message: message, position: position),
    );
    _toastEntry = entry;
    _insert(overlay, entry);

    _toastTimer = Timer(duration, () {
      _remove(entry);
      if (_toastEntry == entry) _toastEntry = null;
    });
  }

  static void showLoader(String message) {
    final overlay = _overlay;
    if (overlay == null) return;

    closeLoader();
    final entry = OverlayEntry(
      builder: (context) => _LoaderWidget(message: message),
    );
    _loaderEntry = entry;
    _insert(overlay, entry);
  }

  static void closeLoader() {
    final entry = _loaderEntry;
    _loaderEntry = null;
    if (entry != null) _remove(entry);
  }

  static String extractErrorMessage(String error) {
    if (error.contains(']')) {
      return error.split(']').last.trim();
    }
    return error;
  }

  static void funcShowSnackBar(BuildContext context, String messageStr) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        width: 200,
        duration: const Duration(milliseconds: 500),
        backgroundColor: AppColors.primaryColor1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        behavior: SnackBarBehavior.floating,
        content: Center(
          child: Text(
            messageStr,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textColor),
          ),
        ),
      ),
    );
  }
}

class _ToastWidget extends StatefulWidget {
  final String message;
  final ToastPosition position;

  const _ToastWidget({required this.message, required this.position});

  @override
  State<_ToastWidget> createState() => _ToastWidgetState();
}

class _ToastWidgetState extends State<_ToastWidget> {
  double _opacity = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _opacity = 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final alignment = switch (widget.position) {
      ToastPosition.top => Alignment.topCenter,
      ToastPosition.bottom => Alignment.bottomCenter,
      ToastPosition.center => Alignment.center,
    };

    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          child: Align(
            alignment: alignment,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: AnimatedOpacity(
                opacity: _opacity,
                duration: const Duration(milliseconds: 200),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: getRegularStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoaderWidget extends StatelessWidget {
  final String message;

  const _LoaderWidget({required this.message});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.black26,
        child: Center(
          child: Material(
            color: AppColors.bgColor,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset(
                    Assets.lottie.loading.path,
                    width: 150,
                    height: 150,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: getSemiBoldStyle(
                        color: AppColors.textColor, fontSize: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
