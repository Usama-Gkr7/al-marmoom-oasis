import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/oasis_photo.dart';
import '../../../core/widgets/page.dart';

/// One screen for sign in and sign up: email, then a one-time code.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  String? _error;
  bool _busy = false;

  Future<void> _send() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).sendCode(_email.text);
      if (mounted) context.push('/verify');
    } catch (e) {
      setState(() => _error = friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OasisPage(
      bottomPadding: 32,
      children: [
        const _WelcomeHero(),
        const SizedBox(height: 28),
        Semantics(header: true, child: Text('Sign in or sign up', style: OasisText.headingLarge)),
        const SizedBox(height: 8),
        Text(
          'Enter your email and we’ll send you a one-time code. No password needed, and new accounts are created automatically.',
          style: OasisText.caption.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 20),
        OasisTextField(
          label: 'Email address',
          controller: _email,
          hint: 'you@example.com',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.send,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _send(),
          errorText: _error,
        ),
        const SizedBox(height: 20),
        OasisButton(label: 'Send code', loading: _busy, onPressed: _send),
        const SizedBox(height: 22),
        GlassCard(
          borderColor: OasisColors.accent.withValues(alpha: 0.4),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              BrandIcon(Icons.wifi_off_rounded, size: 22, color: OasisColors.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No mobile data at the oasis? Join the counter queue and our staff will place your order for you.',
                  style: OasisText.caption.copyWith(color: OasisColors.ink),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'One sign-in for guests, staff, kitchen and admin. Your account type decides which app opens.\nBy continuing you agree to the Terms and Privacy Policy.',
          textAlign: TextAlign.center,
          style: OasisText.caption.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

/// The oasis at dusk with the logo and a royal welcome, above the sign-in form.
class _WelcomeHero extends StatelessWidget {
  const _WelcomeHero();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(OasisRadius.hero),
      child: SizedBox(
        height: 260,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const OasisPhoto(OasisPhoto.dusk, alignment: Alignment(0, 0.15)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x990B0A09), Color(0x000B0A09), Color(0xCC0B0A09)],
                  stops: [0, 0.4, 1],
                ),
              ),
            ),
            const Positioned(
              left: 20,
              top: 18,
              child: Row(
                children: [OasisLogoMark(size: 32, onDark: true), SizedBox(width: 10), OasisArabicName(size: 18)],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to the oasis',
                    style: OasisText.headingLarge.copyWith(color: OasisColors.onInk, fontSize: 30),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Dining, rides and rewards at Al Marmoom, Al Qudra',
                    style: OasisText.caption.copyWith(color: OasisColors.onInkMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
