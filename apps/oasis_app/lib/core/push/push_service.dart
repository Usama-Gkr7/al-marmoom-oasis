import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

import '../providers/providers.dart';
import '../providers/theme_mode.dart';

import 'order_links.dart';

/// Push notifications through Firebase Cloud Messaging: links this device to the signed-in guest,
/// asks for permission once (after the first order, never at launch). Banners while the app is open
/// come from the notifications list itself (NotificationBanners), so they show even without push. Does nothing in the static demo, on iPhone until the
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
    // shortcut: the classic FCM token, which send-push targets; move to register()/onRegistered
    // (installation IDs) once FCM HTTP v1 direct-send by installation ID is confirmed for web.
    // ignore: deprecated_member_use
    _subs.add(FirebaseMessaging.instance.onTokenRefresh.listen(_register));
    // A tapped "order ready" or "your turn" notification opens that order.
    final links = _ref.read(orderLinksProvider);
    _subs.add(FirebaseMessaging.onMessageOpenedApp.listen((m) => links.open(m.data['order_id'])));
    unawaited(FirebaseMessaging.instance.getInitialMessage().then((m) => links.open(m?.data['order_id'])));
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

  /// Whether this build can do push at all (web with Firebase settings, or Android).
  bool get available => _platform != null;

  /// Whether the "tell me when it's ready" offer should show: push works here and was never asked.
  bool get canAsk {
    final prefs = _ref.read(sharedPreferencesProvider);
    return _platform != null && prefs != null && !(prefs.getBool(_askedKey) ?? false);
  }

  /// Asks for permission, from the guest's own tap, and links this device. Returns null when alerts
  /// are on, or a short reason when they are not.
  Future<String?> enable() async {
    try {
      if (!await _init()) return 'Alerts are not available in this version of the app.';
      await _ref.read(sharedPreferencesProvider)?.setBool(_askedKey, true);
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        return 'Notifications are blocked for this app in your browser or phone settings.';
      }
      await _linkDevice();
      return null;
    } on AppFailure catch (e) {
      return e.message;
    } on Object catch (e, s) {
      debugPrint('Push enable failed: $e\n$s');
      return 'Could not turn on alerts: $e';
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

  /// Gets this device's push address and saves it. Retried, because on the first visit the browser
  /// can refuse while its push helper is still starting.
  Future<void> _linkDevice() async {
    Object? lastError;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        // ignore: deprecated_member_use
        final token = await FirebaseMessaging.instance.getToken(vapidKey: kIsWeb ? _config.webPushKey : null);
        if (token == null) throw StateError('no push address was given');
        await _register(token);
        return;
      } on AppFailure {
        rethrow;
      } on Object catch (e) {
        lastError = e;
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      }
    }
    throw lastError!;
  }

  Future<void> _register(String token) async {
    final platform = _platform;
    if (platform == null) return;
    _token = token;
    // The Android app draws the live order tracking card itself (LiveOrderMessagingService).
    await _ref
        .read(notificationRepositoryProvider)
        .registerDevice(token: token, platform: platform, liveUpdates: platform == 'android');
  }
}
