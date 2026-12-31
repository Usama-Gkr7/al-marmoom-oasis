import 'dart:math' show pow;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_core/oasis_core.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/page.dart';

/// Choose a package or amount and a payment method.
class TopUpScreen extends ConsumerStatefulWidget {
  const TopUpScreen({super.key});

  @override
  ConsumerState<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends ConsumerState<TopUpScreen> {
  int _amountFils = Money.aed(100);
  PaymentMethod _method = PaymentMethod.card;
  final _custom = TextEditingController();

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _continue() {
    // The server checks again; this saves a round trip (decision 21 Dec: AED 50 to 5,000).
    if (_amountFils < Money.aed(50) || _amountFils > Money.aed(5000)) {
      showOasisToast(
        context,
        title: 'Choose another amount',
        message: 'Top up from AED 50 to AED 5,000.',
        icon: Icons.info_outline_rounded,
      );
      return;
    }
    if (_method == PaymentMethod.cash) {
      context.push('/my-qr');
    } else {
      context.push(
        '/pay',
        extra: PaymentArgs(amountFils: _amountFils, method: _method),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = ref.watch(walletSummaryProvider);
    final packages = ref.watch(walletRepositoryProvider).packages();
    return OasisPage(
      title: 'Top up wallet',
      showBack: true,
      bottomPadding: 40,
      children: [
        GlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Text('You’re adding', style: OasisText.caption),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('AED ', style: OasisText.title.copyWith(color: OasisColors.goldTextOnTint)),
                  CountUpText(
                    value: _amountFils ~/ 100,
                    format: (v) => '$v',
                    style: OasisText.display.copyWith(fontSize: 46),
                  ),
                ],
              ),
              Text(
                'Balance after top-up: ${Money.format(wallet.balanceFils + _amountFils)}',
                style: OasisText.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        const SectionHeader(title: 'Packages'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          // Taller tiles with larger text sizes, so the three lines always fit.
          childAspectRatio: 1.55 / pow(MediaQuery.textScalerOf(context).scale(1), 1.3),
          children: [
            for (final p in packages)
              GlassCard(
                onTap: () => setState(() {
                  _amountFils = p.amountFils;
                  _custom.clear();
                }),
                semanticLabel: '${Money.format(p.amountFils)}, ${p.title}',
                radius: OasisRadius.row,
                borderColor: _amountFils == p.amountFils ? OasisColors.accent : null,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Money.format(p.amountFils), style: OasisText.number.copyWith(fontSize: 20)),
                    Text(p.title, style: OasisText.label),
                    Text(
                      p.subtitle,
                      style: OasisText.caption.copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        OasisTextField(
          label: 'Or enter an amount',
          controller: _custom,
          hint: 'e.g. 150',
          prefixText: 'AED',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
          onChanged: (v) => setState(() => _amountFils = Money.aed(int.tryParse(v) ?? 0)),
        ),
        const SectionHeader(title: 'Pay with'),
        for (final m in PaymentMethod.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(
              selected: _method == m,
              child: GlassCard(
                onTap: () => setState(() => _method = m),
                radius: OasisRadius.row,
                borderColor: _method == m ? OasisColors.accent : null,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: OasisColors.goldTint, borderRadius: BorderRadius.circular(14)),
                      child: BrandIcon(switch (m) {
                        PaymentMethod.card => Icons.credit_card_rounded,
                        PaymentMethod.applePay => Icons.phone_iphone_rounded,
                        PaymentMethod.googlePay => Icons.account_balance_wallet_outlined,
                        PaymentMethod.cash => Icons.payments_outlined,
                      }, color: OasisColors.goldTextOnTint),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.label, style: OasisText.title.copyWith(fontSize: 15)),
                          Text(m.detail, style: OasisText.caption.copyWith(fontSize: 12)),
                        ],
                      ),
                    ),
                    AnimatedContainer(
                      duration: OasisMotion.chip,
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _method == m ? OasisColors.accent : OasisColors.line, width: 2),
                      ),
                      child: _method == m
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(color: OasisColors.accent, shape: BoxShape.circle),
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BrandIcon(Icons.lock_outline_rounded, size: 15, color: OasisColors.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Your wallet is credited only after the payment is confirmed by our server. Package and refund rules to be confirmed.',
                style: OasisText.caption.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        OasisButton(
          label: _method == PaymentMethod.cash ? 'Show my QR to staff' : 'Continue · ${Money.format(_amountFils)}',
          onPressed: _continue,
        ),
      ],
    );
  }
}

/// Passed to the payment screen.
class PaymentArgs {
  const PaymentArgs({required this.amountFils, required this.method});
  final int amountFils;
  final PaymentMethod method;
}
