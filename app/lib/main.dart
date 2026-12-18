import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'store.dart';
import 'theme.dart';
import 'weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  WeatherState.instance.load();
  runApp(const PikMitraApp());
}

class PikMitraApp extends StatelessWidget {
  const PikMitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PikMitra',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}
