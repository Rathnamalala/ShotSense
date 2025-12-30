import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/analysis_provider.dart';
import 'presentation/providers/history_provider.dart';
import 'presentation/providers/analysis_history_provider.dart';
import 'presentation/providers/profile_provider.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/main/main_screen.dart';
import 'presentation/screens/analysis/analysis_upload_screen.dart';
import 'presentation/screens/analysis/analysis_results_screen.dart';
import 'presentation/screens/history/history_screen.dart';
import 'presentation/screens/progress/progress_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';
import 'presentation/screens/guide/technique_guide_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local storage
  await Hive.initFlutter();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AnalysisProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProvider(create: (_) => AnalysisHistoryProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Cricket Analysis',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const SplashScreen(),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/main': (context) => const MainScreen(),
              '/analysis': (context) => const AnalysisUploadScreen(),
              '/history': (context) => const HistoryScreen(),
              '/progress': (context) => const ProgressScreen(),
              '/technique-guide': (context) => const TechniqueGuideScreen(),
              '/profile': (context) => const ProfileScreen(),
            },
            onGenerateRoute: (settings) {
              // Handle analysis results with parameters
              if (settings.name == '/analysis-results') {
                final args = settings.arguments as Map<String, dynamic>?;
                final analysis = args?['analysis'];

                if (analysis != null) {
                  return MaterialPageRoute(
                    builder: (context) => AnalysisResultsScreen(
                      analysis: analysis,
                    ),
                  );
                }
              }
              return null;
            },
          );
        },
      ),
    );
  }
}
