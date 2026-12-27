import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../viewmodels/qr_scan_viewmodel.dart';

const _maroon = Color(0xFF990000);

/// Live scanner that reads QR codes and Code128 barcodes without the user
/// choosing a mode. Camera images are never saved (NFR6).
class QrScanView extends StatefulWidget {
  const QrScanView({super.key});

  @override
  State<QrScanView> createState() => _QrScanViewState();
}

class _QrScanViewState extends State<QrScanView> with WidgetsBindingObserver {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode, BarcodeFormat.code128],
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // Release the camera when the app goes to the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_camera.value.hasCameraPermission) return;
    if (state == AppLifecycleState.resumed) {
      unawaited(_camera.start());
    } else if (state == AppLifecycleState.inactive) {
      unawaited(_camera.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera.dispose());
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final viewModel = context.read<QrScanViewModel>();
    for (final code in capture.barcodes) {
      viewModel.onCode(
        code.rawValue,
        code.format == BarcodeFormat.qrCode ? ScanKind.qr : ScanKind.barcode,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<QrScanViewModel>();
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    // The frame is square for QR and turns wide once a barcode is read.
    final wide = viewModel.kind == ScanKind.barcode;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: _maroon,
        foregroundColor: Colors.white,
        title: const Text('Scan QR / Barcode'),
        actions: [
          IconButton(
            tooltip: 'Torch',
            icon: const Icon(Icons.flashlight_on),
            onPressed: () => _camera.toggleTorch(),
          ),
        ],
      ),
      body: Flex(
        direction: landscape ? Axis.horizontal : Axis.vertical,
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _camera,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => _CameraError(error),
                ),
                // A visual guide only: codes are read anywhere in the picture.
                IgnorePointer(
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: wide ? 280 : 220,
                      height: wide ? 120 : 220,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: viewModel.matric == null
                              ? Colors.white
                              : Colors.green,
                          width: 4,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.white,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: _ResultPanel(key: ValueKey(viewModel.matric)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The part under the camera: hint, student form or outcome.
class _ResultPanel extends StatefulWidget {
  const _ResultPanel({super.key});

  @override
  State<_ResultPanel> createState() => _ResultPanelState();
}

class _ResultPanelState extends State<_ResultPanel> {
  final _seat = TextEditingController();
  bool _metalDetector = false;

  @override
  void dispose() {
    _seat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QrScanViewModel>();
    final detected = vm.kind == ScanKind.barcode ? 'Barcode' : 'QR code';

    switch (vm.stage) {
      case ScanStage.scanning:
        return Column(
          children: [
            const Text(
              'Point the camera at the QR code or barcode',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            if (vm.message != null) ...[
              const SizedBox(height: 10),
              Text(vm.message!, style: const TextStyle(color: _maroon)),
            ],
          ],
        );
      case ScanStage.looking:
      case ScanStage.saving:
        return const Center(
          child: CircularProgressIndicator(color: _maroon),
        );
      case ScanStage.found:
        final out = vm.activeBreak != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$detected detected', style: const TextStyle(color: _maroon)),
            Text(
              vm.studentName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            Text(vm.matric ?? ''),
            const SizedBox(height: 12),
            if (!out) ...[
              TextField(
                controller: _seat,
                decoration: const InputDecoration(
                  labelText: 'Seat number',
                  border: OutlineInputBorder(),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Done Metal Detector Check'),
                value: _metalDetector,
                onChanged: (v) => setState(() => _metalDetector = v),
              ),
              if (vm.message != null)
                Text(vm.message!, style: const TextStyle(color: _maroon)),
            ] else
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('This student is currently out of the hall.'),
              ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _maroon),
              onPressed: out
                  ? vm.checkIn
                  : () => vm.checkOut(
                      seat: _seat.text,
                      metalDetector: _metalDetector,
                    ),
              child: Text(out ? 'Check In (returned)' : 'Check Out'),
            ),
            TextButton(onPressed: vm.reset, child: const Text('Cancel')),
          ],
        );
      case ScanStage.done:
        return Column(
          children: [
            Icon(
              vm.success ? Icons.check_circle : Icons.error_outline,
              color: vm.success ? Colors.green : _maroon,
              size: 48,
            ),
            const SizedBox(height: 8),
            Text(vm.message ?? '', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _maroon),
              onPressed: vm.reset,
              child: const Text('Scan next student'),
            ),
          ],
        );
    }
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError(this.error);
  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final denied =
        error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            denied
                ? 'Camera permission is off.\nAllow it in the phone settings, '
                      'then open this page again.'
                : 'The camera could not start (${error.errorCode.name}).',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
