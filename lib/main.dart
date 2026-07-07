import '/features/splash/view.dart';
import 'core/theme/app_colors.dart';
import 'core/alerts/app_alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/core/theme/theme_service.dart';
import 'core/network/network_monitor.dart';
import '/features/base/controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  NetworkMonitor().startMonitoring();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.0),
      ),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeService()),
          ChangeNotifierProvider(create: (_) => BaseController()),
        ],
        child: Consumer<ThemeService>(
          builder: (context, themeService, _) {
            SystemChrome.setSystemUIOverlayStyle(AppColors.systemOverlayStyle);
            return MaterialApp(
              title: 'Recall',
              debugShowCheckedModeBanner: false,
              navigatorKey: appNavigatorKey,
              themeMode: themeService.themeMode,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
                useMaterial3: true,
              ),
              darkTheme: ThemeData.dark(),
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}
