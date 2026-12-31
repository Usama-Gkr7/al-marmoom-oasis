import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/providers.dart';

/// The two public pages on the website (`apps/oasis_app/web/`).
enum LegalPage {
  terms('terms.html'),
  privacy('privacy.html');

  const LegalPage(this.file);
  final String file;
}

/// Opens a legal page in the browser; tells the guest if it could not open.
Future<void> openLegalPage(BuildContext context, WidgetRef ref, LegalPage page) async {
  final url = Uri.parse('${ref.read(appConfigProvider).webUrl}/${page.file}');
  final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
  if (!opened && context.mounted) {
    showOasisToast(
      context,
      title: 'Could not open the page',
      message: url.toString(),
      icon: Icons.error_outline_rounded,
    );
  }
}
