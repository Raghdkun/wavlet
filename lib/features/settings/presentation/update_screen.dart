import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:restart_app/restart_app.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/wavlet_button.dart';
import '../../../core/services/update_service.dart';

class UpdateScreen extends ConsumerStatefulWidget {
  const UpdateScreen({super.key});

  @override
  ConsumerState<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends ConsumerState<UpdateScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(updateProvider.notifier).checkForUpdate());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(updateProvider);
    final padding = MediaQuery.of(context).padding;

    return Container(
      color: AppColors.deepNavy,
      padding: EdgeInsets.fromLTRB(
        AppDimens.p24,
        padding.top + AppDimens.p16,
        AppDimens.p24,
        padding.bottom + AppDimens.p16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.cardDark,
                    borderRadius: BorderRadius.circular(AppDimens.r12),
                  ),
                  child: const Center(
                    child: Text(
                      '←',
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                'App Updates',
                style: AppTypography.h3.copyWith(color: AppColors.pureWhite),
              ),
            ],
          ),
          const Spacer(),

          // Status card
          Center(
            child: GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(AppDimens.p24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StatusIcon(status: state.status),
                    const SizedBox(height: 24),
                    Text(
                      _statusTitle(state.status),
                      style: AppTypography.h3.copyWith(
                        color: AppColors.pureWhite,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.message ?? _statusSubtitle(state.status),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (state.currentPatch != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Current patch: ${state.currentPatch}',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    _buildAction(state),
                  ],
                ),
              ),
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }

  Widget _buildAction(UpdateState state) {
    switch (state.status) {
      case AppUpdateStatus.idle:
      case AppUpdateStatus.upToDate:
      case AppUpdateStatus.error:
      case AppUpdateStatus.unavailable:
        return WavletButton(
          label: 'Check for Updates',
          onTap: () => ref.read(updateProvider.notifier).checkForUpdate(),
        );
      case AppUpdateStatus.checking:
        return WavletButton(
          label: 'Checking...',
          isLoading: true,
          onTap: () {},
        );
      case AppUpdateStatus.available:
        return WavletButton(
          label: 'Download Update',
          onTap: () => ref.read(updateProvider.notifier).downloadUpdate(),
        );
      case AppUpdateStatus.downloading:
        return WavletButton(
          label: 'Downloading...',
          isLoading: true,
          onTap: () {},
        );
      case AppUpdateStatus.restartRequired:
        return WavletButton(
          label: 'Restart App',
          onTap: () => Restart.restartApp(),
        );
    }
  }

  String _statusTitle(AppUpdateStatus status) {
    switch (status) {
      case AppUpdateStatus.idle:
        return 'Check for Updates';
      case AppUpdateStatus.checking:
        return 'Checking...';
      case AppUpdateStatus.available:
        return 'Update Available!';
      case AppUpdateStatus.downloading:
        return 'Downloading...';
      case AppUpdateStatus.upToDate:
        return 'You\'re Up to Date';
      case AppUpdateStatus.restartRequired:
        return 'Restart Required';
      case AppUpdateStatus.unavailable:
        return 'Updater Unavailable';
      case AppUpdateStatus.error:
        return 'Something Went Wrong';
    }
  }

  String _statusSubtitle(AppUpdateStatus status) {
    switch (status) {
      case AppUpdateStatus.idle:
        return 'Tap below to check for the latest version.';
      case AppUpdateStatus.checking:
        return 'Looking for new patches...';
      case AppUpdateStatus.available:
        return 'A new update is ready. Download it now.';
      case AppUpdateStatus.downloading:
        return 'Please wait while the update downloads...';
      case AppUpdateStatus.upToDate:
        return 'Wavlet is running the latest version.';
      case AppUpdateStatus.restartRequired:
        return 'An update has been downloaded. Restart to apply.';
      case AppUpdateStatus.unavailable:
        return 'Build with Shorebird to enable OTA updates.';
      case AppUpdateStatus.error:
        return 'Please try again later.';
    }
  }
}

class _StatusIcon extends StatelessWidget {
  final AppUpdateStatus status;
  const _StatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String icon;

    switch (status) {
      case AppUpdateStatus.idle:
        color = AppColors.textSecondary;
        icon = '⟳';
      case AppUpdateStatus.checking:
      case AppUpdateStatus.downloading:
        color = AppColors.aquaCyan;
        icon = '◌';
      case AppUpdateStatus.available:
        color = AppColors.electricIndigo;
        icon = '↓';
      case AppUpdateStatus.upToDate:
        color = AppColors.success;
        icon = '✓';
      case AppUpdateStatus.restartRequired:
        color = AppColors.warning;
        icon = '⟳';
      case AppUpdateStatus.unavailable:
        color = AppColors.textTertiary;
        icon = '—';
      case AppUpdateStatus.error:
        color = AppColors.error;
        icon = '✕';
    }

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
      ),
      child: Center(
        child: Text(icon, style: TextStyle(fontSize: 28, color: color)),
      ),
    );
  }
}
