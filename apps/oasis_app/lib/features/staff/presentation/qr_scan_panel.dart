import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:oasis_ui/oasis_ui.dart';

/// The camera in a gold frame, reading QR codes, with a typed fallback for a camera that is
/// missing or not allowed. Calls [onCode] once per new code.
class QrScanPanel extends StatefulWidget {
  const QrScanPanel({super.key, required this.onCode, required this.hint, this.busy = false});
  final ValueChanged<String> onCode;
  final String hint;
  final bool busy;

  @override
  State<QrScanPanel> createState() => _QrScanPanelState();
}

class _QrScanPanelState extends State<QrScanPanel> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final _typed = TextEditingController();

  @override
  void dispose() {
    _camera.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _detected(BarcodeCapture capture) {
    final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (value != null && !widget.busy) widget.onCode(value.trim());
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
          border: Border.all(color: OasisColors.gold, width: 2),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              label: 'Camera for scanning a QR code',
              child: MobileScanner(
                controller: _camera,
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
            if (widget.busy) const ColoredBox(color: Color(0x99111111), child: LoadingView()),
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
        ),
      ),
      const SizedBox(height: OasisSpace.md),
      OasisTextField(
        label: 'Or type the code',
        showLabel: false,
        controller: _typed,
        hint: 'Or type the code',
        icon: Icons.keyboard_alt_outlined,
        onSubmitted: (v) {
          if (v.trim().isNotEmpty && !widget.busy) widget.onCode(v.trim());
        },
      ),
    ],
  );
}
