import 'package:flutter/material.dart';
import 'package:recall/core/local_db/shared_pref.dart';

class AppConstants {
  //
  static const bearerToken = "";
  static ThemeMode currentTheme = ThemeMode.light;

  static String formatToTwoDecimalPlaces(dynamic value) {
    if (value == null) return "0.00";

    try {
      double parsedValue = double.parse(value.toString());
      return parsedValue.toStringAsFixed(2);
    } catch (e) {
      return "0.00";
    }
  }

  static String uppercaseToLowercase(String value) {
    if (value.isEmpty) return "";
    return value
        .split(' ')
        .map((word) => word.isEmpty
            ? ""
            : "${word[0].toUpperCase()}${word.substring(1).toLowerCase()}")
        .join(' ');
  }

  static Future<void> clearSessionData({
    bool clearAllPrefs = false,
  }) async {
    SharedPref sp = SharedPref();
    await sp.clearAll();
  }

  static Future<T?> navigate<T>(
    BuildContext context,
    Widget page, {
    String type = 'rightToLeft',
    bool keep = false,
    bool replacement = false,
    RoutePredicate? removeUntil,
  }) {
    Offset startOffset;

    switch (type) {
      case 'leftToRight':
        startOffset = const Offset(-2.0, 0.0);
        break;
      case 'bottomToTop':
        startOffset = const Offset(0.0, 2.0);
        break;
      case 'topToBottom':
        startOffset = const Offset(0.0, -2.0);
        break;
      case 'rightToLeft':
      default:
        startOffset = const Offset(2.0, 0.0);
        break;
    }

    final route = PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, anim, __, child) {
        final tween = Tween(begin: startOffset, end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeInOut));

        return SlideTransition(position: anim.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );

    if (replacement) {
      return Navigator.pushReplacement<T, T>(context, route);
    }
    if (keep) {
      return Navigator.push<T>(context, route);
    }
    return Navigator.pushAndRemoveUntil<T>(
      context,
      route,
      removeUntil ?? (_) => false,
    );
  }
}
