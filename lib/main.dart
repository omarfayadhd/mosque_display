import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:android_intent_plus/android_intent_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:ui';

import 'core/constants/colors.dart';
import 'core/database/database.dart';
import 'core/services/boot_receiver.dart';
import 'features/setup/screens/welcome_screen.dart';
import 'features/setup/screens/mosque_info_screen.dart';
import 'features/setup/screens/location_screen.dart';
import 'features/setup/screens/calculation_method_screen.dart';
import 'features/setup/screens/iqama_setup_screen.dart';
import 'features/setup/screens/preferences_screen.dart';
import 'features/display/screens/main_display_screen.dart';
import 'core/services/time_verification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('DEBUG: MAIN - Entry point');
  
  // High-level error handling
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('CRITICAL: Uncaught Flutter error: ${details.exception}');
    debugPrint('STACK TRACE: ${details.stack}');
  };
  
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('CRITICAL: Uncaught platform error: $error');
    debugPrint('STACK TRACE: $stack');
    return true;
  };

  debugPrint('DEBUG: MAIN - Setting orientation');
  // Force portrait for vertically placed TV and hide system UI for kiosk feel
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  debugPrint('DEBUG: MAIN - Initializing BootReceiver');
  // Initialize services
  await BootReceiver.initialize();
  
  debugPrint('DEBUG: MAIN - Enabling kiosk mode');
  // Enable kiosk mode
  await _enableKioskMode();
  
  debugPrint('DEBUG: MAIN - Running app');
  runApp(const ProviderScope(child: MosqueDisplayApp()));
}

Future<void> _enableKioskMode() async {
  try {
    const platform = MethodChannel('com.mosque.display/kiosk');
    await platform.invokeMethod('enableKioskMode');
  } catch (e) {
    debugPrint('Failed to enable kiosk mode: $e');
  }
}

class MosqueDisplayApp extends ConsumerStatefulWidget {
  const MosqueDisplayApp({super.key});

  @override
  ConsumerState<MosqueDisplayApp> createState() => _MosqueDisplayAppState();
}

class _MosqueDisplayAppState extends ConsumerState<MosqueDisplayApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Enable wakelock to keep screen on
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    TimeVerificationService.onLifecycleStateChanged(state, ref.read(databaseProvider));

    switch (state) {
      case AppLifecycleState.resumed:
        BootReceiver.onAppResume();
        break;
      case AppLifecycleState.paused:
        BootReceiver.onAppPause();
        break;
      case AppLifecycleState.detached:
        BootReceiver.onAppDispose();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
// lib/main.dart

    return MaterialApp(
      title: 'Mosque Display',
      debugShowCheckedModeBanner: false,
      
      // Localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('ar', ''),
      ],
      
      // Theme
      theme: ThemeData(
        primarySwatch: Colors.teal,
        primaryColor: AppColors.primaryTeal,
        scaffoldBackgroundColor: AppColors.backgroundDark,
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.textPrimary),
          bodyMedium: TextStyle(color: AppColors.textPrimary),
          bodySmall: TextStyle(color: AppColors.textSecondary),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.backgroundDark,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
            foregroundColor: AppColors.backgroundDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      
      // Routes
      // Go straight to display screen (no welcome/login/setup)
      initialRoute: '/display',
      routes: {
        '/': (context) => const AppRouter(),
        '/welcome': (context) => const WelcomeScreen(),
        '/mosque-info': (context) => const MosqueInfoScreen(),
        '/location': (context) => const LocationScreen(),
        '/calculation-method': (context) => const CalculationMethodScreen(),
        '/iqama-setup': (context) => const IqamaSetupScreen(),
        '/preferences': (context) => const PreferencesScreen(),
        '/display': (context) => const MainDisplayScreen(),
      },
    );
  }
}

class AppRouter extends ConsumerStatefulWidget {
  const AppRouter({super.key});

  @override
  ConsumerState<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends ConsumerState<AppRouter> {
  bool _isLoading = true;
  bool _isSetupComplete = false;

  @override
  void initState() {
    super.initState();
    _checkSetupStatus();
  }

  Future<void> _checkSetupStatus() async {
    try {
      final db = MosqueDatabase();
      final config = await db.select(db.mosqueConfig).getSingle();
      
      setState(() {
        _isSetupComplete = config.setupCompleted;
        _isLoading = false;
      });
      
      await db.close();
    } catch (e) {
      setState(() {
        _isSetupComplete = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppColors.primaryAccent,
                ),
                SizedBox(height: 16),
                Text(
                  'Loading...',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_isSetupComplete) {
      return const MainDisplayScreen();
    } else {
      return const WelcomeScreen();
    }
  }
}
