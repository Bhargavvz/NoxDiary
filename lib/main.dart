import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/app.dart';
import 'core/services/encryption_service.dart';
import 'core/services/secure_storage_service.dart';
import 'core/services/notification_service.dart';
import 'data/datasources/local/hive_adapters.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive adapters
  registerHiveAdapters();
  
  // Initialize services
  await SecureStorageService.instance.initialize();
  await EncryptionService.instance.initialize();
  await NotificationService.instance.initialize();
  
  // Open Hive boxes
  await Hive.openBox('settings');
  await Hive.openBox('diary_entries');
  await Hive.openBox('tags');
  await Hive.openBox('streaks');
  await Hive.openBox('achievements');
  
  runApp(
    const ProviderScope(
      child: NoxDiaryApp(),
    ),
  );
}
