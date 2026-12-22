import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oasis_core/oasis_core.dart';

import '../push/push_service.dart';
import 'providers.dart';

class SessionState {
  const SessionState({this.onboarded = false, this.email, this.profile, this.referralCode});

  final bool onboarded;

  /// Email waiting for its one-time code.
  final String? email;
  final UserProfile? profile;

  /// Referral code typed at sign-up, if any.
  final String? referralCode;

  bool get signedIn => profile != null;

  SessionState copyWith({bool? onboarded, String? email, UserProfile? profile, String? referralCode}) => SessionState(
    onboarded: onboarded ?? this.onboarded,
    email: email ?? this.email,
    profile: profile ?? this.profile,
    referralCode: referralCode ?? this.referralCode,
  );
}

/// Sign-in state and the sign-in steps. Errors are thrown as [AppFailure].
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() => const SessionState();

  AuthRepository get _auth => ref.read(authRepositoryProvider);

  void finishOnboarding() => state = state.copyWith(onboarded: true);

  /// Picks up a saved sign-in when the app starts.
  Future<void> restore() async {
    final profile = await _auth.restore();
    if (profile != null) {
      state = state.copyWith(profile: profile, email: profile.email, onboarded: true);
      _linkPush();
    }
  }

  /// A signed-in guest who already allowed notifications gets them on this device.
  void _linkPush() => unawaited(ref.read(pushServiceProvider).resume());

  Future<void> sendCode(String email) async {
    await _auth.sendCode(email);
    state = state.copyWith(email: email.trim(), onboarded: true);
  }

  /// Returns true when the guest already has an account.
  Future<bool> verify(String code) async {
    final profile = await _auth.verifyCode(state.email ?? '', code);
    if (profile != null) {
      state = state.copyWith(profile: profile);
      _linkPush();
    }
    return profile != null;
  }

  Future<void> createProfile({required String fullName, String? mobile, String? referralCode}) async {
    final profile = await _auth.createProfile(
      email: state.email ?? '',
      fullName: fullName,
      mobile: mobile,
      referralCode: referralCode,
    );
    state = state.copyWith(profile: profile, referralCode: referralCode);
  }

  Future<void> signOut() async {
    await ref.read(pushServiceProvider).forget();
    await _auth.signOut();
    state = const SessionState(onboarded: true);
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);
