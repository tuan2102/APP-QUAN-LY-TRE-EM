import 'package:flutter/foundation.dart' show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart' show SharedPreferencesWithCache;

import 'app.dart';
import 'core/firebase/firebase_providers.dart';
import 'core/storage/preferences_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Font Be Vietnam Pro dùng giấy phép SIL OFL -> hiện trong màn hình "Giấy phép" của app
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['google_fonts'], license);
  });

  final results = await Future.wait([
    openPreferences(),
    initFirebaseSafely(),
  ]);
  final preferences = results[0] as SharedPreferencesWithCache;
  final firebaseReady = results[1] as bool;

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        firebaseReadyProvider.overrideWithValue(firebaseReady),
      ],
      child: const QuanLyTreEmApp(),
    ),
  );
}
