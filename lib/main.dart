import 'package:flutter/material.dart';

import 'screens/main_shell.dart';
import 'services/preferences_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferencesService = PreferencesService();
  final initialThemeMode = await preferencesService.loadThemeMode();

  runApp(
    DailyMealPlannerApp(
      initialThemeMode: initialThemeMode,
      preferencesService: preferencesService,
    ),
  );
}

class DailyMealPlannerApp extends StatefulWidget {
  const DailyMealPlannerApp({
    super.key,
    this.initialThemeMode = ThemeMode.light,
    PreferencesService? preferencesService,
  }) : _preferencesService = preferencesService;

  final ThemeMode initialThemeMode;
  final PreferencesService? _preferencesService;

  @override
  State<DailyMealPlannerApp> createState() => _DailyMealPlannerAppState();
}

class _DailyMealPlannerAppState extends State<DailyMealPlannerApp> {
  late ThemeMode _themeMode;
  late final PreferencesService _preferencesService;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
    _preferencesService = widget._preferencesService ?? PreferencesService();
  }

  Future<void> _updateThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await _preferencesService.saveThemeMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Meal Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: MainShell(
        themeMode: _themeMode,
        onThemeModeChanged: _updateThemeMode,
      ),
    );
  }
}
