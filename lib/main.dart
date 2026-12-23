import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/progress_repository.dart';
import 'data/repositories/level_repository.dart';
import 'ads/ad_manager.dart';
import 'core/audio_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize AudioManager safely
  try {
    await AudioManager.instance.initialize();
  } catch (e) {
    debugPrint('AudioManager init error: $e');
  }

  // 2. Lock to portrait safely
  try {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
  } catch (e) {
    debugPrint('Orientations init error: $e');
  }

  // 3. Edge-to-edge system UI safely
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.black,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ));
  } catch (e) {
    debugPrint('System UI init error: $e');
  }

  // 4. Init SharedPreferences & Repositories safely
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e) {
    debugPrint('SharedPreferences init error: $e');
  }

  final progressRepo = ProgressRepository(prefs);
  final levelRepo = LevelRepository(prefs);

  try {
    await levelRepo.loadPregeneratedLevels();
  } catch (e) {
    debugPrint('LevelRepository init error: $e');
  }

  final ads = AdManager();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => progressRepo),
        Provider<LevelRepository>(create: (_) => levelRepo),
        ChangeNotifierProvider.value(value: ads),
      ],
      child: const ArrowPuzzleApp(),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) => ads.initialize());
}
