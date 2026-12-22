import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../app/router.dart';
import '../providers/providers.dart';
import '../providers/theme_mode.dart';

/// Push notifications through Firebase Cloud Messaging: links this device to the signed-in guest,
/// asks for permission once (after the first order, never at launch) and shows a banner for
/// messages that arrive while the app is open. Does nothing in the static demo, on iPhone until the
/// Apple push key is added, or where the Firebase settings are missing.
final pushServiceProvider = Provider<PushService>((ref) => PushService(ref));

class PushService {
  PushService(this._ref);
  final Ref _ref;

  static const _askedKey = 'push.asked';
  bool _ready = false;
  String? _token;
  final _subs = <StreamSubscription<Object?>>[];

  FirebaseConfig get _config => _ref.read(appConfigProvider).firebase;

  /// The platform name the server stores, or null where push is not set up.
  String? get _platform {
    if (_ref.read(appConfigProvider).useStaticData) return null;
    if (kIsWeb) return _config.web ? 'web' : null;
    if (defaultTargetPlatform == TargetPlatform.android) return _config.android ? 'android' : null;
    return null; // shortcut: iPhone push needs the APNs key from the Apple Developer account; add with the iOS build.
  }

  Future<bool> _init() async {
    if (_ready) return true;
    final platform = _platform;
    if (platform == null) return false;
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: platform == 'web' ? _config.webApiKey : _config.androidApiKey,
        appId: platform == 'web' ? _config.webAppId : _config.androidAppId,
        messagingSenderId: _config.senderId,
        projectId: _config.projectId,
      ),
    );
    _subs
      ..add(FirebaseMessaging.onMessage.listen(_showBanner))
      // shortcut: the classic FCM token, which send-push targets; move to register()/onRegistered
      // (installation IDs) once FCM HTTP v1 direct-send by installation ID is confirmed for web.
      // ignore: deprecated_member_use
      ..add(FirebaseMessaging.instance.onTokenRefresh.listen(_register));
    return _ready = true;
  }

  /// After sign-in or app start: if the guest already allowed notifications, link this device.
  Future<void> resume() async {
    try {
      if (!await _init()) return;
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.authorized) await _linkDevice();
    } on Object catch (e, s) {
      debugPrint('Push resume failed: $e\n$s');
    }
  }

  /// Whether the "tell me when it's ready" offer should show: push works here and was never asked.
  bool get canAsk {
    final prefs = _ref.read(sharedPreferencesProvider);
    return _platform != null && prefs != null && !(prefs.getBool(_askedKey) ?? false);
  }

  /// Asks for permission once, from the guest's tap after their order; later calls do nothing.
  /// Returns whether notifications are now on.
  Future<bool> askOnce() async {
    final prefs = _ref.read(sharedPreferencesProvider);
    if (prefs == null || (prefs.getBool(_askedKey) ?? false)) return false;
    try {
      if (!await _init()) return false;
      await prefs.setBool(_askedKey, true);
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (settings.authorizationStatus != AuthorizationStatus.authorized) return false;
      await _linkDevice();
      return true;
    } on Object catch (e, s) {
      debugPrint('Push permission failed: $e\n$s');
      return false;
    }
  }

  /// On sign-out: this device stops receiving the guest's notifications. The device token is also
  /// replaced, so even if the server could not be told, the old token stops working.
  Future<void> forget() async {
    var token = _token;
    _token = null;
    try {
      if (!_ready) return;
      // ignore: deprecated_member_use
      token ??= await FirebaseMessaging.instance.getToken(vapidKey: kIsWeb ? _config.webPushKey : null);
      if (token != null) await _ref.read(notificationRepositoryProvider).forgetDevice(token);
    } on AppFailure catch (e) {
      debugPrint('Push forget failed: ${e.message}');
    } on Object catch (e) {
      debugPrint('Push token lookup failed: $e');
    } finally {
      if (_ready) {
        try {
          // ignore: deprecated_member_use
          await FirebaseMessaging.instance.deleteToken();
        } on Object catch (e) {
          debugPrint('Push token delete failed: $e');
        }
      }
    }
  }

  Future<void> _linkDevice() async {
    // ignore: deprecated_member_use
    final token = await FirebaseMessaging.instance.getToken(vapidKey: kIsWeb ? _config.webPushKey : null);
    if (token != null) await _register(token);
  }

  Future<void> _register(String token) async {
    final platform = _platform;
    if (platform == null) return;
    _token = token;
    await _ref.read(notificationRepositoryProvider).registerDevice(token: token, platform: platform);
  }

  void _showBanner(RemoteMessage message) {
    final context = rootNavigatorKey.currentContext;
    final note = message.notification;
    if (context == null || note == null) return;
    showOasisToast(
      context,
      title: note.title ?? 'Al Marmoom Oasis',
      message: note.body,
      icon: Icons.notifications_active_outlined,
    );
  }
}
