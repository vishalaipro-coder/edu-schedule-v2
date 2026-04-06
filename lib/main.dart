import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:app_links/app_links.dart';

import 'firebase_options.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/theme_extensions.dart';
import 'core/services/push_notification_service.dart';
import 'app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Enable Firestore offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  final prefs = await SharedPreferences.getInstance();

  // Lock to portrait for mobile
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const EduScheduleApp(),
    ),
  );
}

class EduScheduleApp extends ConsumerStatefulWidget {
  const EduScheduleApp({super.key});

  @override
  ConsumerState<EduScheduleApp> createState() => _EduScheduleAppState();
}

class _EduScheduleAppState extends ConsumerState<EduScheduleApp> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    // Initialize push notifications
    ref.read(pushNotificationServiceProvider).initialize();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    _appLinks = AppLinks();

    // Check initial link if app was in cold state
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) _handleLink(uri);
    });

    // Sub to links while app is open
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleLink(uri);
    });
  }

  void _handleLink(Uri uri) {
    if (uri.scheme == 'eduschedule' && uri.host == 'join') {
      final code = uri.queryParameters['code'];
      if (code != null) {
        // Delay to allow router initialization
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            final router = ref.read(appRouterProvider);
            // Just push to joinInstitution view
            router.push(AppRoutes.joinInstitution, extra: code);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eduTheme = ref.watch(themeProvider);
    final router = ref.watch(appRouterProvider);

    // Set system UI overlay style based on theme brightness
    SystemChrome.setSystemUIOverlayStyle(
      eduTheme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light.copyWith(
              systemNavigationBarColor: eduTheme.surfaceContainerLow,
              statusBarColor: Colors.transparent,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              systemNavigationBarColor: eduTheme.surfaceContainerLow,
              statusBarColor: Colors.transparent,
            ),
    );

    return EduThemeScope(
      theme: eduTheme,
      child: MaterialApp.router(
        title: 'EduSchedule',
        debugShowCheckedModeBanner: false,
        theme: eduTheme.toFlutterTheme(),
        routerConfig: router,
      ),
    );
  }
}
