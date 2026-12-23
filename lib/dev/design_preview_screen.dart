import 'package:material_ui/material_ui.dart';
import 'package:habitos/core/constants/app_spacing.dart';
import 'package:habitos/core/theme/habitos_theme_extensions.dart';

/// TEMPORARY developer screen for checking the theme against the Stitch
/// designs (fonts, colours, buttons, cards) in light and dark mode.
/// It is not part of the product and is removed when onboarding is built.
class DesignPreviewScreen extends StatelessWidget {
  const DesignPreviewScreen({
    super.key,
    required this.themeMode,
    required this.onCycleThemeMode,
  });

  final ThemeMode themeMode;
  final VoidCallback onCycleThemeMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final colors = context.habitColors;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.xl,
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Design preview (temporary)', style: text.labelMedium),
                TextButton(
                  key: const Key('theme-toggle'),
                  onPressed: onCycleThemeMode,
                  child: Text('Theme: ${themeMode.name}'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('HabitOS', style: text.displayMedium),
            const SizedBox(height: AppSpacing.md),
            Text(
              'A quiet, offline space to build steady routines and gently '
              'step away from habits that drain you.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('What brings you here?', style: text.headlineLarge),
            const SizedBox(height: AppSpacing.sm),
            Text('Step 2 of 4',
                style: text.labelMedium?.copyWith(color: scheme.primary)),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Everything stays on your phone',
                        style: text.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'No accounts, no cloud sync, no subscriptions, and no '
                      'tracking.',
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Divider(),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Morning starts',
                            style: text.titleSmall?.copyWith(
                                color: scheme.onSurfaceVariant)),
                        Text('07:00 AM', style: context.monoStyles.monoMedium),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                _dot(scheme.primary, wide: true),
                const SizedBox(width: AppSpacing.xs),
                _dot(scheme.outlineVariant),
                const SizedBox(width: AppSpacing.xs),
                _dot(scheme.outlineVariant),
                const SizedBox(width: AppSpacing.xs),
                _dot(scheme.outlineVariant),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                OutlinedButton(onPressed: () {}, child: const Text('Back')),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () {},
                    child: const Text('Continue'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                TextButton(onPressed: () {}, child: const Text('Skip setup')),
                const Spacer(),
                Checkbox(value: true, onChanged: (_) {}),
                Checkbox(value: false, onChanged: (_) {}),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _swatch('primary', scheme.primary, scheme.onPrimary),
                _swatch('container', scheme.primaryContainer,
                    scheme.onPrimaryContainer),
                _swatch('surface', scheme.surfaceContainer, scheme.onSurface),
                _swatch('accent', colors.accent, scheme.onPrimary),
                _swatch('success', colors.success, scheme.onPrimary),
                _swatch('warning', colors.warning, scheme.onPrimary),
                _swatch('negative', colors.negative, scheme.onPrimary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color, {bool wide = false}) {
    return Container(
      width: wide ? 24 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
    );
  }

  Widget _swatch(String label, Color background, Color foreground) {
    return Container(
      width: 84,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(label, style: TextStyle(color: foreground, fontSize: 12)),
    );
  }
}
