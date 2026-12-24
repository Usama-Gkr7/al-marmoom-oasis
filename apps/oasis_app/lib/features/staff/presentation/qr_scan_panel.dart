import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// The camera in a gold frame, reading one QR code at a time, with a typed fallback for a camera
/// that is missing or not allowed. While [active] the camera runs; after a code is read it waits
/// until the screen turns it off and on again, and each time it comes back it opens the camera
/// afresh (on the web a camera left behind another screen can freeze).
class QrScanPanel extends StatefulWidget {
  const QrScanPanel({super.key, required this.onCode, required this.hint, this.active = true, this.idle});
  final ValueChanged<String> onCode;
  final String hint;
  final bool active;

  /// What the frame shows while the camera is off, for example the guest just found.
  final Widget? idle;

  @override
  State<QrScanPanel> createState() => _QrScanPanelState();
}

class _QrScanPanelState extends State<QrScanPanel> {
  final _typed = TextEditingController();
  int _session = 0;
  bool _sent = false;

  @override
  void didUpdateWidget(QrScanPanel old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _session++;
      _sent = false;
    }
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _send(String code) {
    if (_sent || !widget.active || code.isEmpty) return;
    _sent = true;
    widget.onCode(code);
  }

  void _detected(BarcodeCapture capture) {
    final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (value != null) _send(value.trim());
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        height: 280,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: OasisColors.black,
          borderRadius: BorderRadius.circular(OasisRadius.hero),
          border: Border.all(color: OasisColors.accent, width: 2),
        ),
        child: widget.active
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Semantics(
                    label: 'Camera for scanning a QR code',
                    child: MobileScanner(
                      key: ValueKey(_session),
                      onDetect: _detected,
                      errorBuilder: (context, error) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(OasisSpace.xl),
                          child: Text(
                            'The camera is not available. Type the code under the QR instead.',
                            textAlign: TextAlign.center,
                            style: OasisText.body.copyWith(color: OasisColors.onInk),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: OasisSpace.md,
                    child: Text(
                      widget.hint,
                      textAlign: TextAlign.center,
                      style: OasisText.caption.copyWith(color: OasisColors.onInkMuted),
                    ),
                  ),
                ],
              )
            : widget.idle ?? const LoadingView(),
      ),
      if (widget.active) ...[
        const SizedBox(height: OasisSpace.md),
        OasisTextField(
          label: 'Or type the code',
          showLabel: false,
          controller: _typed,
          hint: 'Or type the code',
          icon: Icons.keyboard_alt_outlined,
          onSubmitted: (v) {
            _send(v.trim());
            _typed.clear();
          },
        ),
      ],
    ],
  );
}
