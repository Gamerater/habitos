import 'package:material_ui/material_ui.dart';
import 'package:habitos/core/theme/app_theme.dart';
import 'package:habitos/dev/design_preview_screen.dart';

void main() {
  runApp(const HabitOsApp());
}

/// Temporary root: shows the design preview while the theme is checked.
/// Riverpod, database start-up and the onboarding gate replace this next.
class HabitOsApp extends StatefulWidget {
  const HabitOsApp({super.key});

  @override
  State<HabitOsApp> createState() => _HabitOsAppState();
}

class _HabitOsAppState extends State<HabitOsApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _cycleThemeMode() {
    setState(() {
      _themeMode = switch (_themeMode) {
        ThemeMode.system => ThemeMode.light,
        ThemeMode.light => ThemeMode.dark,
        ThemeMode.dark => ThemeMode.system,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitOS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: DesignPreviewScreen(
        themeMode: _themeMode,
        onCycleThemeMode: _cycleThemeMode,
      ),
    );
  }
}
