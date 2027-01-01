import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/theme/hlp_theme.dart';
import 'features/shell/hlp_shell_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HolistoPulseApp());
}

class HolistoPulseApp extends StatelessWidget {
  const HolistoPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: HlpTheme.light(),
      home: const HlpShellScreen(),
    );
  }
}
