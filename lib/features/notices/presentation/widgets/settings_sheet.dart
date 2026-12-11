import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/demo_failures.dart';
import '../../../../core/settings/theme_mode_controller.dart';
import '../../../../core/theme/app_tokens.dart';
import '../controllers/notices_controller.dart';

Future<void> showSettingsSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const SettingsSheet(),
    );

/// Language, theme, and (debug builds only, see [demoToolsEnabled]) the
/// brief's debug switch for failing the next load or save once.
class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  static const languages = [Locale('en'), Locale('bn')];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeControllerProvider);
    final failures = ref.watch(demoFailuresProvider);
    final failuresNotifier = ref.read(demoFailuresProvider.notifier);

    Widget heading(String text) => Padding(
      padding: EdgeInsets.only(top: spacing.lg, bottom: spacing.sm),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleSmall),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'settings.title'.tr(),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            heading('settings.language'.tr()),
            SegmentedButton<String>(
              segments: [
                for (final locale in languages)
                  ButtonSegment(
                    value: locale.languageCode,
                    label: Text('language.${locale.languageCode}'.tr()),
                  ),
              ],
              selected: {context.locale.languageCode},
              onSelectionChanged: (selection) =>
                  context.setLocale(Locale(selection.single)),
            ),
            heading('settings.theme'.tr()),
            SegmentedButton<ThemeMode>(
              segments: [
                for (final mode in ThemeMode.values)
                  ButtonSegment(
                    value: mode,
                    label: Text('theme.${mode.name}'.tr()),
                  ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) => ref
                  .read(themeModeControllerProvider.notifier)
                  .set(selection.single),
            ),
            if (demoToolsEnabled) ...[
              heading('settings.demoTools'.tr()),
              Text(
                'settings.demoToolsHint'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('demo.failNextLoad'.tr()),
                subtitle: Text('demo.failNextLoadHint'.tr()),
                value: failures.failNextLoad,
                onChanged: failuresNotifier.setFailNextLoad,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('demo.failNextSave'.tr()),
                subtitle: Text('demo.failNextSaveHint'.tr()),
                value: failures.failNextSave,
                onChanged: failuresNotifier.setFailNextSave,
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: Text('demo.reloadNow'.tr()),
                  onPressed: () {
                    final notices = ref.read(
                      noticesControllerProvider.notifier,
                    );
                    Navigator.of(context).pop();
                    notices.reload();
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
