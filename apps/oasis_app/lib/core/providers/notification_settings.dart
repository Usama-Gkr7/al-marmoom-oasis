import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

import 'providers.dart';
import 'session.dart';

/// The guest's notification switches, loaded from and saved to the server.
final notificationSettingsProvider = AsyncNotifierProvider<NotificationSettingsController, NotificationSettings>(
  NotificationSettingsController.new,
);

class NotificationSettingsController extends AsyncNotifier<NotificationSettings> {
  @override
  Future<NotificationSettings> build() {
    ref.watch(sessionProvider.select((s) => s.profile?.id));
    return ref.watch(notificationRepositoryProvider).settings();
  }

  /// Shows the change at once and saves it; on failure puts the old value back and throws.
  Future<void> change(NotificationSettings next) async {
    final before = state.value ?? const NotificationSettings();
    state = AsyncData(next);
    try {
      state = AsyncData(await ref.read(notificationRepositoryProvider).saveSettings(next));
    } on AppFailure {
      state = AsyncData(before);
      rethrow;
    }
  }
}
