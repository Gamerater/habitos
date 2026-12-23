import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitos/core/theme/app_theme.dart';
import 'package:habitos/core/theme/habitos_theme_extensions.dart';
import 'package:habitos/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('colour schemes match the Stitch tokens', () {
    test('light', () {
      final scheme = AppTheme.light().colorScheme;
      expect(scheme.brightness, Brightness.light);
      expect(scheme.primary, const Color(0xFF226B46));
      expect(scheme.primaryContainer, const Color(0xFFD9EDE1));
      expect(scheme.surface, const Color(0xFFF7F4EE));
      expect(scheme.surfaceContainer, const Color(0xFFFFFDF9));
      expect(scheme.outlineVariant, const Color(0xFFDDD7CB));
      expect(scheme.error, const Color(0xFFB83B44));
    });

    test('dark', () {
      final scheme = AppTheme.dark().colorScheme;
      expect(scheme.brightness, Brightness.dark);
      expect(scheme.primary, const Color(0xFF6BC090));
      expect(scheme.primaryContainer, const Color(0xFF1D3A2A));
      expect(scheme.surface, const Color(0xFF161513));
      expect(scheme.surfaceContainer, const Color(0xFF24221E));
      expect(scheme.outlineVariant, const Color(0xFF3A3630));
      expect(scheme.error, const Color(0xFFE07A82));
    });

    test('extra colours exist in both themes', () {
      final light = AppTheme.light().extension<HabitOsColors>()!;
      final dark = AppTheme.dark().extension<HabitOsColors>()!;
      expect(light.accent, const Color(0xFF52A87A));
      expect(light.successContainer, const Color(0xFFE3F2E9));
      expect(dark.successContainer, const Color(0xFF1B3325));
      expect(dark.onWarningContainer, const Color(0xFFF0CD90));
    });
  });

  group('typography matches the Stitch scale', () {
    test('headings use the serif, body uses the sans', () {
      final text = AppTheme.light().textTheme;
      expect(text.displayMedium!.fontFamily, 'Newsreader');
      expect(text.displayMedium!.fontSize, 30);
      expect(text.displayMedium!.height, closeTo(36 / 30, 1e-9));
      expect(text.headlineLarge!.fontSize, 24);
      expect(text.bodyMedium!.fontFamily, 'PlusJakartaSans');
      expect(text.bodyMedium!.fontSize, 15);
      expect(text.bodyMedium!.height, closeTo(22 / 15, 1e-9));
      expect(text.titleSmall!.fontWeight, FontWeight.w600);
      expect(text.labelLarge!.fontWeight, FontWeight.w500);
    });

    test('text takes its colour from the active scheme', () {
      final dark = AppTheme.dark();
      expect(dark.textTheme.bodyMedium!.color, dark.colorScheme.onSurface);
    });

    test('mono styles use the mono font', () {
      final mono = AppTheme.dark().extension<HabitOsTextStyles>()!;
      expect(mono.monoMedium.fontFamily, 'RedHatMono');
      expect(mono.monoMedium.fontSize, 20);
      expect(mono.monoLarge.fontSize, 24);
    });

    test('no Material text role is left without the HabitOS fonts', () {
      final text = AppTheme.light().textTheme;
      final families = {
        text.displayLarge, text.displayMedium, text.displaySmall,
        text.headlineLarge, text.headlineMedium, text.headlineSmall,
        text.titleLarge, text.titleMedium, text.titleSmall,
        text.bodyLarge, text.bodyMedium, text.bodySmall,
        text.labelLarge, text.labelMedium, text.labelSmall,
      }.map((style) => style!.fontFamily).toSet();
      expect(families, {'Newsreader', 'PlusJakartaSans'});
    });
  });

  test('every font is registered in pubspec and its file exists', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final byFamily = <String, List<String>>{};
    for (final entry in manifest) {
      final map = entry as Map<String, dynamic>;
      byFamily[map['family'] as String] = [
        for (final font in map['fonts'] as List)
          (font as Map<String, dynamic>)['asset'] as String,
      ];
    }
    expect(
      byFamily.keys,
      containsAll(['Newsreader', 'PlusJakartaSans', 'RedHatMono']),
    );
    for (final family in ['Newsreader', 'PlusJakartaSans', 'RedHatMono']) {
      for (final asset in byFamily[family]!) {
        final data = await rootBundle.load(asset);
        expect(data.lengthInBytes, greaterThan(10000), reason: asset);
      }
    }
    expect(byFamily['PlusJakartaSans'], hasLength(3));
  });

  testWidgets('app starts on the design preview and the theme toggle works',
      (tester) async {
    await tester.pumpWidget(const HabitOsApp());
    expect(find.text('HabitOS'), findsOneWidget);
    expect(find.text('Theme: system'), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pump();
    expect(find.text('Theme: light'), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pump();
    expect(find.text('Theme: dark'), findsOneWidget);
  });
}
