import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:oasis_ui/oasis_ui.dart';

import 'app_version.dart';

/// The id of this build, set at build time (`--dart-define=BUILD_ID=<commit>`); empty in tests.
const buildId = String.fromEnvironment('BUILD_ID');

/// On the web, a tab left open keeps running the old app after a new version is published. This
/// checks every minute and shows a bar at the top with a Reload button when a newer build is live.
class UpdateBanner extends StatefulWidget {
  const UpdateBanner({super.key, required this.child});
  final Widget child;

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner> {
  Timer? _timer;
  bool _newer = false;

  @override
  void initState() {
    super.initState();
    if (buildId.isEmpty) return;
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _check());
  }

  Future<void> _check() async {
    final live = await publishedBuild();
    if (mounted && live != null && live.isNotEmpty && live != buildId && !_newer) setState(() => _newer = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (_newer)
        Positioned(
          left: 12,
          right: 12,
          top: MediaQuery.paddingOf(context).top + 10,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(OasisSpace.lg, OasisSpace.sm, OasisSpace.sm, OasisSpace.sm),
                  decoration: BoxDecoration(
                    gradient: OasisGradients.black,
                    borderRadius: BorderRadius.circular(OasisRadius.card),
                    border: Border.all(color: OasisColors.accent),
                    boxShadow: OasisShadows.hero,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'A new version is ready',
                          style: OasisText.title.copyWith(fontSize: 14, color: OasisColors.onInk),
                        ),
                      ),
                      OasisButton(label: 'Reload', expand: false, style: OasisButtonStyle.gold, onPressed: reloadApp),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
