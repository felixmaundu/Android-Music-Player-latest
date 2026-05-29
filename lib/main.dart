import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'models/app_settings_model.dart';
import 'models/eq_preset_model.dart';
import 'models/playlist_model.dart';
import 'models/song_model.dart';
import 'providers/audio_provider.dart';
import 'services/muzica_audio_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Transparent status/nav bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive persistence
  await Hive.initFlutter();
  Hive.registerAdapter(SongModelAdapter());
  Hive.registerAdapter(PlaylistModelAdapter());
  Hive.registerAdapter(EqPresetModelAdapter());
  Hive.registerAdapter(AppSettingsModelAdapter());

  // Initialize background audio service
  final audioHandler = await initAudioService();

  runApp(
    ProviderScope(
      overrides: [
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const MuzicaApp(),
    ),
  );
}
