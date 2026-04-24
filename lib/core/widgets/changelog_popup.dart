import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimens.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_card.dart';
import '../widgets/wavlet_button.dart';
import '../services/changelog.dart';

const _kSeenVersionKey = 'seen_changelog_version';

/// Shows the "What's New" popup if the user hasn't seen the latest changelog.
///
/// Call this once from a screen that appears after a successful update
/// (e.g. the dashboard). It reads/writes [SharedPreferences] to ensure
/// the dialog only appears once per changelog version.
Future<void> showChangelogIfNeeded(BuildContext context) async {
  final latest = latestChangelogVersion;
  if (latest.isEmpty) return;

  final prefs = await SharedPreferences.getInstance();
  final seen = prefs.getString(_kSeenVersionKey) ?? '';

  if (seen == latest) return; // already shown

  if (!context.mounted) return;

  await showWidgetPopup(
    context: context,
    builder: (_) => _ChangelogPopup(entry: kChangelog.first),
  );

  await prefs.setString(_kSeenVersionKey, latest);
}

/// A simple overlay popup (no Material dependency).
Future<T?> showWidgetPopup<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: const Color(0xAA000000),
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (ctx, anim, secondaryAnim) => builder(ctx),
      transitionsBuilder: (ctx, anim, secondaryAnim, child) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    ),
  );
}

class _ChangelogPopup extends StatelessWidget {
  final ChangelogEntry entry;
  const _ChangelogPopup({required this.entry});

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.of(context).padding;
    return Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimens.p24,
          padding.top + AppDimens.p48,
          AppDimens.p24,
          padding.bottom + AppDimens.p48,
        ),
        child: GlassCard(
          borderColor: AppColors.electricIndigo.withValues(alpha: 0.4),
          padding: const EdgeInsets.all(AppDimens.p24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Center(child: Text('🎉', style: const TextStyle(fontSize: 40))),
                const SizedBox(height: AppDimens.p12),
                Center(
                  child: Text(
                    entry.title,
                    style: AppTypography.h3.copyWith(
                      color: AppColors.pureWhite,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    'v${entry.version}',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.aquaCyan,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimens.p20),

                // Scrollable changes list
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final change in entry.changes) ...[
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppDimens.p12,
                            ),
                            child: Text(
                              change,
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppDimens.p20),
                WavletButton(
                  label: 'Got it!',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
