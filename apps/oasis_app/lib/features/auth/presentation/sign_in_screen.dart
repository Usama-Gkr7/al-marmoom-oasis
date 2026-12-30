import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/catalog_image.dart';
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
      bottomPadding: 28,
      children: [
        const SizedBox(height: 8),
        Semantics(
          label: 'Al Marmoom Oasis',
          child: ExcludeSemantics(
            child: Row(
              children: [
                OasisLogoMark(size: 34, onDark: OasisColors.isDark),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OasisArabicName(size: 17),
                    Text(
                      'AL MARMOOM OASIS',
                      style: OasisText.micro.copyWith(fontWeight: FontWeight.w700, letterSpacing: 2.6),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const _PhotoCluster(),
        const SizedBox(height: 22),
        Text('Sign in or sign up', style: OasisText.label.copyWith(color: OasisColors.muted)),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            'Coffee, camels and henna, paid from one wallet',
            style: OasisText.headingLarge.copyWith(fontSize: 32, height: 1.1),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Enter your email and we’ll send you a 6-digit code. No password needed, and new accounts are created automatically.',
          style: OasisText.caption.copyWith(fontSize: 14, color: OasisColors.inkSoft),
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
        const SizedBox(height: 16),
        OasisButton(label: 'Send code', loading: _busy, onPressed: _send),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BrandIcon(Icons.wifi_off_rounded, size: 18, color: OasisColors.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No mobile data at the oasis? Join the counter queue and our staff will place your order for you.',
                style: OasisText.caption,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BrandIcon(Icons.lock_outline_rounded, size: 14, color: OasisColors.muted),
            const SizedBox(width: 6),
            Text('Secure sign-in · Al Marmoom Oasis', style: OasisText.caption.copyWith(fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'One sign-in for guests, staff, kitchen and admin. Your account type decides which app opens.\nBy continuing you agree to the Terms and Privacy Policy.',
          textAlign: TextAlign.center,
          style: OasisText.caption.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

/// Three round photos of what the wallet pays for: coffee, a camel ride and henna.
class _PhotoCluster extends StatelessWidget {
  const _PhotoCluster();

  @override
  Widget build(BuildContext context) {
    Widget plate(String name, double size) => Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(shape: BoxShape.circle, color: OasisColors.surface),
      child: ClipOval(
        child: CatalogImage(art: name, photo: name),
      ),
    );
    // Drawn for a 356 px wide column and scaled to the screen, so the circles keep their overlap.
    return ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: 356,
          height: 190,
          child: Stack(
            children: [
              Positioned(left: 0, top: 30, child: plate('coffee', 150)),
              Positioned(left: 110, top: 0, child: plate('camel', 170)),
              Positioned(left: 236, top: 56, child: plate('henna', 120)),
            ],
          ),
        ),
      ),
    );
  }
}
