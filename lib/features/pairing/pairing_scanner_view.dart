import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Camera scanner for a partner's pairing QR code.
class PairingScannerView extends StatefulWidget {
  const PairingScannerView({super.key, required this.onCode});

  final Future<void> Function(String code) onCode;

  @override
  State<PairingScannerView> createState() => _PairingScannerViewState();
}

class _PairingScannerViewState extends State<PairingScannerView> {
  late final MobileScannerController _controller;
  bool _handled = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      formats: const [BarcodeFormat.qrCode],
      detectionSpeed: DetectionSpeed.normal,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleCapture(BarcodeCapture capture) async {
    if (_handled) return;
    String? rawValue;
    for (final barcode in capture.barcodes) {
      if (barcode.rawValue != null && barcode.rawValue!.isNotEmpty) {
        rawValue = barcode.rawValue;
        break;
      }
    }
    if (rawValue == null) return;

    _handled = true;
    try {
      await _controller.stop();
      await widget.onCode(rawValue);
    } finally {
      if (mounted) _handled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 1,
        child: MobileScanner(
          controller: _controller,
          onDetect: _handleCapture,
          errorBuilder: (context, error) {
            return ColoredBox(
              color: colors.surfaceContainerHighest,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Нет доступа к камере. Вставьте код сопряжения вручную.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
