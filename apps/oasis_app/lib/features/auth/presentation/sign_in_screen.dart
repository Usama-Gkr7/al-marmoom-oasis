import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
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
        const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 28),
          child: Align(alignment: Alignment.centerLeft, child: OasisHeaderLogo()),
        ),
        Semantics(header: true, child: Text('Sign in or sign up', style: OasisText.h1)),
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
          borderColor: OasisColors.coral.withValues(alpha: 0.4),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const BrandIcon(Icons.wifi_off_rounded, size: 22, color: OasisColors.ink),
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
