import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/ads/admob_service.dart';
import 'core/audio/tts_service.dart';
import 'core/database/database_helper.dart';
import 'core/notifications/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Core Services
  await DatabaseHelper.instance.database;
  await TtsService.instance.init();
  await AdMobService.instance.initialize();
  await NotificationService.instance.init();
  await NotificationService.instance.refreshIfEnabled();

  runApp(
    const ProviderScope(
      child: WordlyApp(),
    ),
  );
}
