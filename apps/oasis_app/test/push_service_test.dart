import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oasis_app/core/providers/providers.dart';
import 'package:oasis_app/core/providers/theme_mode.dart';
import 'package:oasis_app/core/push/push_service.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _live = AppConfig(
  environment: AppEnvironment.live,
  useStaticData: false,
  firebase: FirebaseConfig(projectId: 'p', senderId: '1', androidApiKey: 'k', androidAppId: 'a'),
);

Future<ProviderContainer> _container(Map<String, Object> saved, {AppConfig config = _live}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(
    overrides: [appConfigProvider.overrideWithValue(config), sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('the "tell me when it is ready" offer shows until the guest has been asked once', () async {
    expect((await _container({})).read(pushServiceProvider).canAsk, isTrue);
    expect((await _container({'push.asked': true})).read(pushServiceProvider).canAsk, isFalse);
  });

  test('no offer in the static demo or without Firebase settings', () async {
    final demo = await _container({}, config: const AppConfig(environment: AppEnvironment.local, useStaticData: true));
    expect(demo.read(pushServiceProvider).canAsk, isFalse);
    final bare = await _container({}, config: const AppConfig(environment: AppEnvironment.live, useStaticData: false));
    expect(bare.read(pushServiceProvider).canAsk, isFalse);
  });
}
