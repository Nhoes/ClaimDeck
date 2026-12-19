import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'app/app.dart';
import 'injection_container.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(() async {
    final binding = WidgetsFlutterBinding.ensureInitialized();
    FlutterNativeSplash.preserve(widgetsBinding: binding);
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      // Hook a crash reporter (Crashlytics/Sentry) here for release builds.
    };

    await configureDependencies();
    runApp(const ClaimDeckApp());
    FlutterNativeSplash.remove();
  }, (error, stack) {
    if (kDebugMode) {
      FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack));
    }
  });
}
