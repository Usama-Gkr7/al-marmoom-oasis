import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import '../../../core/providers/providers.dart';
import '../../../core/widgets/ledger_row.dart';
import '../../../core/widgets/page.dart';

/// Every top-up, payment and refund, newest first. Opened from Profile.
class WalletHistoryScreen extends ConsumerWidget {
  const WalletHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    return OasisPage(
      title: 'Wallet history',
      showBack: true,
      children: [
        SkeletonHandoff(
          child: wallet.when(
            loading: () => const SkeletonRows(count: 5),
            error: (e, _) => ErrorView(message: friendlyMessage(e), onRetry: () => ref.invalidate(walletProvider)),
            data: (w) => w.ledger.isEmpty
                ? EmptyState(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'No transactions yet',
                    message: 'Top up to start paying with your wallet.',
                    actionLabel: 'Top up',
                    onAction: () => context.push('/top-up'),
                  )
                : Column(children: [for (final e in w.ledger) LedgerRow(entry: e)]),
          ),
        ),
      ],
    );
  }
}
