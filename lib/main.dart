import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_screen.dart';
import 'services/progress_service.dart';
import 'theme/app_theme.dart';
import 'widgets/islamic_pattern.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HaiyahAcademyApp());
}

class HaiyahAcademyApp extends StatefulWidget {
  const HaiyahAcademyApp({super.key});

  @override
  State<HaiyahAcademyApp> createState() => _HaiyahAcademyAppState();
}

class _HaiyahAcademyAppState extends State<HaiyahAcademyApp> {
  final ProgressService _progress = ProgressService();

  @override
  void initState() {
    super.initState();
    _progress.load();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'أكاديمية الحائية',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) {
          if (!_progress.initialized) {
            return const Scaffold(
              backgroundColor: AppColors.primary,
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AcademyEmblem(size: 84),
                    SizedBox(height: 18),
                    Text(
                      'أكاديمية الحائية',
                      style: TextStyle(
                        color: AppColors.goldLight,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 14),
                    CircularProgressIndicator(color: AppColors.gold),
                  ],
                ),
              ),
            );
          }
          return HomeScreen(progress: _progress);
        },
      ),
    );
  }
}
