import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../viewmodels/qr_scan_viewmodel.dart';

const _maroon = Color(0xFF990000);

// Motion detection settings - nas
const double _accelerationThreshold = 1.2;
const double _rotationThreshold = 0.8;

const Duration _requiredStableDuration =
    Duration(milliseconds: 500);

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

  // nas
  // Sensor subscriptions
  StreamSubscription<UserAccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;

  Timer? _stabilityTimer;

  // Sensor readings
  double? _accelerationMagnitude;
  double? _rotationMagnitude;

  // Motion status
  bool _isStable = false;
  bool _motionDetected = false;
  bool _sensorsStarted = false;

  String? _sensorError;
  //

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Start motion detection.
    _startMotionSensors();
  }

  // Release the camera when the app goes to the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_camera.value.hasCameraPermission) {
        unawaited(_camera.start());
      }

      _startMotionSensors();
    } else {
      unawaited(_camera.stop());
      _stopMotionSensors();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopMotionSensors(updateUi: false);
    unawaited(_camera.dispose());
    super.dispose();
  }

  // Check whether both sensors have provided readings.
  bool get _hasBothReadings =>
      _accelerationMagnitude != null &&
      _rotationMagnitude != null;

  // Check whether both sensors are below their thresholds.
  bool get _isBelowMotionThreshold =>
      _hasBothReadings &&
      _accelerationMagnitude! <= _accelerationThreshold &&
      _rotationMagnitude! <= _rotationThreshold;

  // Start accelerometer and gyroscope monitoring.
  void _startMotionSensors() {
    if (_sensorsStarted || !mounted) return;

    _sensorsStarted = true;

    _sensorError = null;
    _accelerationMagnitude = null;
    _rotationMagnitude = null;
    _isStable = false;
    _motionDetected = false;

    _stabilityTimer?.cancel();
    _stabilityTimer = null;

    _accelerometerSubscription = userAccelerometerEvents.listen(
      (event) {
        _accelerationMagnitude = math.sqrt(
          event.x * event.x +
          event.y * event.y +
          event.z * event.z,
        );

        _evaluateMotion();
      },
      onError: (Object error) {
        _handleSensorError(error);
      },
      cancelOnError: true,
    );

    _gyroscopeSubscription = gyroscopeEvents.listen(
      (event) {
        _rotationMagnitude = math.sqrt(
          event.x * event.x +
          event.y * event.y +
          event.z * event.z,
        );

        _evaluateMotion();
      },
      onError: (Object error) {
        _handleSensorError(error);
      },
      cancelOnError: true,
    );
  }

  // Evaluate movement using both sensors.
  void _evaluateMotion() {
    if (!mounted || _sensorError != null || !_hasBothReadings) {
      return;
    }

    final moving = !_isBelowMotionThreshold;

    if (moving) {
      _stabilityTimer?.cancel();
      _stabilityTimer = null;

      if (_isStable || !_motionDetected) {
        setState(() {
          _isStable = false;
          _motionDetected = true;
        });
      }

      return;
    }

    if (_motionDetected) {
      setState(() {
        _motionDetected = false;
      });
    }

    if (_isStable || _stabilityTimer != null) return;

    // Phone must remain stable for 500 milliseconds.
    _stabilityTimer = Timer(_requiredStableDuration, () {
      _stabilityTimer = null;

      if (!mounted || _sensorError != null) return;

      if (_isBelowMotionThreshold) {
        setState(() {
          _isStable = true;
          _motionDetected = false;
        });
      } else {
        _evaluateMotion();
      }
    });
  }

  // Handle sensor errors.
  void _handleSensorError(Object error) {
    if (!mounted) return;

    debugPrint('Motion sensor error: $error');

    _sensorsStarted = false;

    _stabilityTimer?.cancel();
    _stabilityTimer = null;

    final accelerometer = _accelerometerSubscription;
    final gyroscope = _gyroscopeSubscription;

    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;

    if (accelerometer != null) {
      unawaited(accelerometer.cancel());
    }

    if (gyroscope != null) {
      unawaited(gyroscope.cancel());
    }

    setState(() {
      _isStable = false;
      _motionDetected = false;
      _sensorError =
          'Motion sensors unavailable. QR scanning is blocked.';
    });
  }

  // Stop sensor monitoring.
  void _stopMotionSensors({bool updateUi = true}) {
    _sensorsStarted = false;

    _stabilityTimer?.cancel();
    _stabilityTimer = null;

    final accelerometer = _accelerometerSubscription;
    final gyroscope = _gyroscopeSubscription;

    _accelerometerSubscription = null;
    _gyroscopeSubscription = null;

    if (accelerometer != null) {
      unawaited(accelerometer.cancel());
    }

    if (gyroscope != null) {
      unawaited(gyroscope.cancel());
    }

    _accelerationMagnitude = null;
    _rotationMagnitude = null;

    if (updateUi && mounted) {
      setState(() {
        _isStable = false;
        _motionDetected = false;
        _sensorError = null;
      });
    } else {
      _isStable = false;
      _motionDetected = false;
    }
  }

  void _onDetect(BarcodeCapture capture) {
    // Block scanning if the phone is moving or sensors are unavailable.
    if (!_isStable || _sensorError != null) return;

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
    // Motion status appearance.
    final Color motionColor;
    final IconData motionIcon;
    final String motionMessage;

    if (_sensorError != null) {
      motionColor = Colors.red;
      motionIcon = Icons.error_outline;
      motionMessage = _sensorError!;
    } else if (!_hasBothReadings) {
      motionColor = Colors.orange;
      motionIcon = Icons.sensors;
      motionMessage = 'Initializing motion sensors...';
    } else if (_motionDetected) {
      motionColor = Colors.red;
      motionIcon = Icons.warning_amber_rounded;
      motionMessage = 'Movement detected! Hold your phone steady.';
    } else if (_isStable) {
      motionColor = Colors.green;
      motionIcon = Icons.check_circle_outline;
      motionMessage = 'Phone stable. Ready to scan.';
    } else {
      motionColor = Colors.orange;
      motionIcon = Icons.screen_rotation;
      motionMessage = 'Checking phone stability...';
    }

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
                          color: _sensorError != null || _motionDetected
                            ? Colors.red
                            : viewModel.matric == null
                                ? Colors.white
                                : Colors.green,
                          width: 4,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                // Motion detection status banner.
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: SafeArea(
                    bottom: false,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: motionColor,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            motionIcon,
                            color: motionColor,
                            size: 25,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              motionMessage,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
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
