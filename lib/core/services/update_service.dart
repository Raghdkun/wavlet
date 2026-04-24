import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart'
    as shorebird
    show ShorebirdUpdater, UpdateStatus;

enum AppUpdateStatus {
  idle,
  checking,
  available,
  downloading,
  restartRequired,
  upToDate,
  unavailable,
  error,
}

class UpdateState {
  final AppUpdateStatus status;
  final String? message;
  final int? currentPatch;

  const UpdateState({
    this.status = AppUpdateStatus.idle,
    this.message,
    this.currentPatch,
  });

  UpdateState copyWith({
    AppUpdateStatus? status,
    String? message,
    int? currentPatch,
  }) => UpdateState(
    status: status ?? this.status,
    message: message ?? this.message,
    currentPatch: currentPatch ?? this.currentPatch,
  );
}

class UpdateNotifier extends StateNotifier<UpdateState> {
  final shorebird.ShorebirdUpdater _updater;

  UpdateNotifier(this._updater) : super(const UpdateState());

  Future<void> checkForUpdate() async {
    state = state.copyWith(status: AppUpdateStatus.checking);
    try {
      if (!_updater.isAvailable) {
        state = state.copyWith(
          status: AppUpdateStatus.unavailable,
          message: 'Updater not available in this build.',
        );
        return;
      }

      final currentPatch = await _updater.readCurrentPatch();
      state = state.copyWith(currentPatch: currentPatch?.number);

      final updateStatus = await _updater.checkForUpdate();
      switch (updateStatus) {
        case shorebird.UpdateStatus.outdated:
          state = state.copyWith(status: AppUpdateStatus.available);
        case shorebird.UpdateStatus.upToDate:
          state = state.copyWith(status: AppUpdateStatus.upToDate);
        case shorebird.UpdateStatus.restartRequired:
          state = state.copyWith(
            status: AppUpdateStatus.restartRequired,
            message: 'Update ready. Restart the app to apply.',
          );
        case shorebird.UpdateStatus.unavailable:
          state = state.copyWith(
            status: AppUpdateStatus.unavailable,
            message: 'Updater not available.',
          );
      }
    } catch (e) {
      state = state.copyWith(
        status: AppUpdateStatus.error,
        message: 'Could not check for updates.',
      );
    }
  }

  Future<void> downloadUpdate() async {
    state = state.copyWith(status: AppUpdateStatus.downloading);
    try {
      await _updater.update();
      state = state.copyWith(
        status: AppUpdateStatus.restartRequired,
        message: 'Update downloaded. Restart the app to apply.',
      );
    } catch (e) {
      state = state.copyWith(
        status: AppUpdateStatus.error,
        message: 'Failed to download update.',
      );
    }
  }
}

final shorebirdUpdaterProvider = Provider<shorebird.ShorebirdUpdater>((ref) {
  return shorebird.ShorebirdUpdater();
});

final updateProvider = StateNotifierProvider<UpdateNotifier, UpdateState>((
  ref,
) {
  final updater = ref.watch(shorebirdUpdaterProvider);
  return UpdateNotifier(updater);
});
