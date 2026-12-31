import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/widgets/legal_links.dart';
import '../../../core/providers/providers.dart';
import '../../../core/providers/session.dart';
import '../../../core/widgets/page.dart';

/// Short sign-up: name, optional mobile, optional referral code, terms.
class SignUpDetailsScreen extends ConsumerStatefulWidget {
  const SignUpDetailsScreen({super.key});

  @override
  ConsumerState<SignUpDetailsScreen> createState() => _SignUpDetailsScreenState();
}

class _SignUpDetailsScreenState extends ConsumerState<SignUpDetailsScreen> {
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _ref = TextEditingController();
  bool _terms = true;
  bool _offers = true;
  String? _error;
  bool _busy = false;

  Future<void> _save() async {
    if (!_terms) {
      setState(() => _error = 'Please accept the terms to continue.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .createProfile(
            fullName: _name.text,
            mobile: _mobile.text.trim().isEmpty ? null : _mobile.text.trim(),
            referralCode: _ref.text.trim().isEmpty ? null : _ref.text.trim().toUpperCase(),
          );
      if (mounted) context.go('/ready');
    } catch (e) {
      setState(() => _error = friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _mobile.dispose();
    _ref.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OasisPage(
      showBack: true,
      bottomPadding: 32,
      children: [
        const StepProgress(value: 2 / 3),
        Semantics(header: true, child: Text('Tell us about you', style: OasisText.h1)),
        const SizedBox(height: 8),
        Text('So staff can find your account at the counter.', style: OasisText.caption.copyWith(fontSize: 14)),
        const SizedBox(height: 20),
        OasisTextField(
          label: 'Full name',
          controller: _name,
          hint: 'Your name',
          icon: Icons.person_outline_rounded,
          autofillHints: const [AutofillHints.name],
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 14),
        OasisTextField(
          label: 'Mobile (optional)',
          controller: _mobile,
          hint: '50 123 4567',
          prefixText: '+971',
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
        ),
        const SizedBox(height: 14),
        OasisTextField(
          label: 'Referral code (optional)',
          controller: _ref,
          hint: 'e.g. AHMED14',
          icon: Icons.card_giftcard_rounded,
          textCapitalization: TextCapitalization.characters,
        ),
        const SizedBox(height: 4),
        Text(
          'Got a code from a friend? Add it to get AED 20 bonus credit on your first top-up of AED 100 or more.',
          style: OasisText.caption.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 14),
        _Check(
          value: _terms,
          onChanged: (v) => setState(() => _terms = v),
          label: 'I agree to the Terms, Privacy Policy and wallet rules (prepaid credit for use on site).',
        ),
        Wrap(
          spacing: 4,
          children: [
            OasisTextAction(label: 'Read the terms', onPressed: () => openLegalPage(context, ref, LegalPage.terms)),
            OasisTextAction(label: 'Privacy policy', onPressed: () => openLegalPage(context, ref, LegalPage.privacy)),
          ],
        ),
        _Check(
          value: _offers,
          onChanged: (v) => setState(() => _offers = v),
          label: 'Send me offers and points updates.',
        ),
        if (_error != null)
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: OasisText.caption.copyWith(color: OasisColors.danger)),
          ),
        const SizedBox(height: 16),
        OasisButton(label: 'Create my wallet', loading: _busy, onPressed: _save),
      ],
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.value, required this.onChanged, required this.label});
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: value,
                onChanged: (v) => onChanged(v ?? false),
                activeColor: OasisColors.accent,
                side: BorderSide(color: OasisColors.accent, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(label, style: OasisText.caption.copyWith(color: OasisColors.ink)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
