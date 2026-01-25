import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'services/storage_service.dart';
import 'services/audio_service.dart';
import 'screens/menu_screen.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.instance.init();
  await AudioService.instance.init();
  AudioService.instance.setEnabled(StorageService.instance.soundEnabled);
  runApp(const CyberRunnerApp());
}

class CyberRunnerApp extends StatelessWidget {
  const CyberRunnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cyber Runner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: GameColors.background,
        textTheme: GoogleFonts.rajdhaniTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: GameColors.primary),
        useMaterial3: true,
      ),
      home: const MenuScreen(),
    );
  }
}
