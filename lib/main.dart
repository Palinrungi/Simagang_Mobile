import 'package:flutter/material.dart';
import 'theme/theme.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIMAGANG Absensi',
      debugShowCheckedModeBanner: false,
      theme: getAppTheme(),
      home: const MainNavigation(),
    );
  }
}
