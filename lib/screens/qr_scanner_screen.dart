import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../models/crew_role.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'ar_experience_screen.dart';

/// Adım 1: QR kod tara → istasyonu aktifleştir → ARCore/ARKit ekranına geç.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  MobileScannerController? _scanner;
  bool _permissionDenied = false;
  bool _processingQr = false;

  @override
  void initState() {
    super.initState();
    _initScanner();
  }

  Future<void> _initScanner() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) setState(() => _permissionDenied = true);
      return;
    }
    final controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.normal,
      facing: CameraFacing.back,
      formats: const [BarcodeFormat.qrCode],
    );
    if (mounted) {
      setState(() => _scanner = controller);
    } else {
      await controller.dispose();
    }
  }

  @override
  void dispose() {
    _scanner?.dispose();
    super.dispose();
  }

  Future<void> _onQrDetected(String raw) async {
    if (_processingQr) return;
    _processingQr = true;
    final game = context.read<GameProvider>();
    final ok = await game.activateStation(raw);
    if (!mounted) return;
    _processingQr = false;

    if (ok) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const ArExperienceScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanınmayan QR. DDM-REEF-01 gibi kodları deneyin.'),
          backgroundColor: AppColors.coral,
        ),
      );
    }
  }

  void _onBarcodeDetect(BarcodeCapture capture) {
    for (final b in capture.barcodes) {
      final raw = b.rawValue;
      if (raw != null && raw.toUpperCase().startsWith('DDM-')) {
        _onQrDetected(raw);
        break;
      }
    }
  }

  Future<void> _openDemoReef() async {
    final game = context.read<GameProvider>();
    await game.activateStationById('STATION_REEF');
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ArExperienceScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<GameProvider>().playerRole;

    if (_permissionDenied) {
      return Scaffold(
        appBar: AppBar(title: const Text('QR Tara')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.no_photography, size: 64, color: AppColors.coral),
                const SizedBox(height: 16),
                const Text('Kamera izni gerekli', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: openAppSettings,
                  child: const Text('Ayarlara Git'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_scanner == null)
            const Center(
              child: CircularProgressIndicator(color: AppColors.reefTeal),
            )
          else
            MobileScanner(
              controller: _scanner,
              fit: BoxFit.cover,
              onDetect: _onBarcodeDetect,
            ),
          IgnorePointer(
            child: CustomPaint(
              painter: _QrFramePainter(),
              child: const SizedBox.expand(),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        style: IconButton.styleFrom(backgroundColor: AppColors.panel),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.panel,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            role == CrewRole.gozcu
                                ? 'Akvaryum işaretçisini tara'
                                : 'Gözcü QR tarayınca AR başlar',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'Tank başındaki QR kodu çerçeveye getirin\n'
                        'DDM-REEF-01 · DDM-GRASS-02 · DDM-SAND-03 · DDM-ROCK-04 · DDM-OPEN-05',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _openDemoReef,
                        icon: const Icon(Icons.view_in_ar),
                        label: const Text('Demo: QR olmadan Resif AR'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QrFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.reefTeal
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    const len = 40.0;
    final margin = size.shortestSide * 0.12;
    final rect = Rect.fromLTWH(
      margin,
      size.height * 0.28,
      size.width - margin * 2,
      size.height * 0.38,
    );

    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(len, 0), paint);
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(0, len), paint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(-len, 0), paint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(0, len), paint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(len, 0), paint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(0, -len), paint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(-len, 0), paint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(0, -len), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
