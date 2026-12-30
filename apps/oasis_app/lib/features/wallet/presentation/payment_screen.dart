import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/page.dart';
import 'top_up_screen.dart';

/// Card or wallet payment (simulated until Stripe is connected in Part B).
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.args});
  final PaymentArgs args;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  final _key = newIdempotencyKey();
  bool _busy = false;
  bool _done = false;
  String? _error;

  Future<void> _pay() async {
    final firstTopUp = ref.read(walletSummaryProvider).balanceFils == 0;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(walletRepositoryProvider)
          .topUp(amountFils: widget.args.amountFils, method: widget.args.method, idempotencyKey: _key);
      if (!mounted) return;
      setState(() => _done = true);
      await Future<void>.delayed(OasisMotion.doneBeat);
      if (!mounted) return;
      showOasisToast(
        context,
        title: '${Money.format(widget.args.amountFils)} added',
        message: 'Your wallet is ready to use',
        icon: Icons.account_balance_wallet_outlined,
      );
      // After the first top-up the guest goes straight to Explore, as in the prototype.
      context.go(firstTopUp ? '/explore' : '/profile');
    } catch (e) {
      setState(() => _error = friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.args.method;
    final amount = Money.format(widget.args.amountFils);
    return OasisPage(
      title: m == PaymentMethod.card ? 'Card payment' : m.label,
      showBack: true,
      bottomPadding: 40,
      children: [
        Container(
          height: 196,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3A3A3A), Color(0xFF111111), Color(0xFF5A3A1F)],
              stops: [0, 0.55, 1],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: OasisColors.onInk.withValues(alpha: 0.35)),
            boxShadow: OasisShadows.hero,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  OasisArabicName(text: 'المرموم', size: 18),
                  Spacer(),
                  BrandIcon(Icons.credit_card_rounded, color: OasisColors.onInk),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                width: 42,
                height: 30,
                decoration: BoxDecoration(gradient: OasisGradients.brandGold, borderRadius: BorderRadius.circular(6)),
              ),
              const Spacer(),
              Text(
                '4242 4242 4242 4242',
                style: OasisText.number.copyWith(color: OasisColors.onInk, fontSize: 19, letterSpacing: 2),
              ),
              const SizedBox(height: 6),
              Text(
                'Test card · 12/28',
                style: OasisText.caption.copyWith(color: OasisColors.onInk.withValues(alpha: 0.7), fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (m == PaymentMethod.card) ...[
          const OasisTextField(
            label: 'Card number',
            hint: '4242 4242 4242 4242',
            icon: Icons.credit_card_rounded,
            keyboardType: TextInputType.number,
            autofillHints: [AutofillHints.creditCardNumber],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: OasisTextField(
                  label: 'Expiry',
                  hint: '12/28',
                  autofillHints: [AutofillHints.creditCardExpirationDate],
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: OasisTextField(
                  label: 'CVC',
                  hint: '123',
                  keyboardType: TextInputType.number,
                  autofillHints: [AutofillHints.creditCardSecurityCode],
                ),
              ),
            ],
          ),
        ] else
          GlassCard(
            child: Column(
              children: [
                Text(
                  'Confirm with ${m == PaymentMethod.applePay ? 'Face ID or double-click' : 'your screen lock'}',
                  style: OasisText.title,
                ),
                const SizedBox(height: 4),
                Text(
                  'The wallet sheet opens on your device. Nothing is charged until you confirm.',
                  textAlign: TextAlign.center,
                  style: OasisText.caption,
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            children: [
              _line('Wallet top-up', amount),
              _line('Card fee', 'None'),
              const Divider(height: 20),
              _line('You pay', amount, big: true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BrandIcon(Icons.lock_outline_rounded, size: 14, color: OasisColors.muted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Secured payment processed by Stripe. Card details never touch our servers.',
                style: OasisText.caption.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: OasisText.caption.copyWith(color: OasisColors.danger)),
          ),
        ],
        const SizedBox(height: 14),
        OasisButton(label: 'Pay $amount', loading: _busy, done: _done, onPressed: _pay),
      ],
    );
  }

  Widget _line(String a, String b, {bool big = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(a, style: big ? OasisText.title : OasisText.caption.copyWith(fontSize: 14))),
        Text(b, style: OasisText.number.copyWith(fontSize: big ? 18 : 15)),
      ],
    ),
  );
}
