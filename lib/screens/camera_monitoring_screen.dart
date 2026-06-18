import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/face_detector_service.dart';
import '../theme/app_colors.dart';
import 'eye_monitor_summary_screen.dart';

class CameraMonitoringScreen extends StatefulWidget {
  const CameraMonitoringScreen({super.key});

  @override
  State<CameraMonitoringScreen> createState() => _CameraMonitoringScreenState();
}

class _CameraMonitoringScreenState extends State<CameraMonitoringScreen> {
  CameraController? _cameraController;
  final FaceDetectorService _faceDetectorService = FaceDetectorService();
  
  bool _isInitialized = false;
  bool _isProcessing = false; // Mencegah bottleneck CPU
  FaceDetectionResult? _lastResult;
  Timer? _timer;
  int _secondsElapsed = 0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _secondsElapsed++);
    });
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final frontCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _cameraController!.initialize();
    if (!mounted) return;

    _cameraController!.startImageStream((CameraImage image) async {
      if (_isProcessing || !mounted) return;
      _isProcessing = true;

      try {
        final result = await _faceDetectorService.processImage(
          image,
          frontCamera.sensorOrientation,
          frontCamera.lensDirection,
        );

        if (mounted && result != null) {
          setState(() => _lastResult = result);
        }
      } catch (e) {
        debugPrint("Deteksi error: $e");
      } finally {
        _isProcessing = false;
      }
    });

    setState(() => _isInitialized = true);
  }

  Future<void> _stopMonitoring() async {
    final finalRate = _lastResult?.blinkRate ?? 0;
    final finalDistance = _lastResult?.estimatedDistanceCm ?? 0;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_blink_rate', finalRate);
    await prefs.setInt('last_distance', finalDistance);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => EyeMonitorSummaryScreen(
          blinkRate: finalRate,
          distance: finalDistance,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _faceDetectorService.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final m = (_secondsElapsed / 60).floor().toString().padLeft(2, '0');
    final s = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final int blinkRate = _lastResult?.blinkRate ?? 0;
    final int distance = _lastResult?.estimatedDistanceCm ?? 0;
    final bool hasFace = _lastResult != null && _lastResult!.faces.isNotEmpty;
    final bool isStatusGood = hasFace && (blinkRate >= 12 && blinkRate <= 20) && (distance >= 30);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(_cameraController!),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                const Spacer(),
                _buildBottomInfo(blinkRate, distance, hasFace, isStatusGood),
              ],
            ),
          ),
          if (hasFace) Center(child: Container(width: 250, height: 300, decoration: BoxDecoration(border: Border.all(color: AppColors.primary, width: 3), borderRadius: BorderRadius.circular(24)))),
        ],
      ),
    );
  }

  Widget _buildTopBar() => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: const Text('Monitoring...', style: TextStyle(color: Colors.white))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)), child: Text(_formattedTime, style: const TextStyle(fontWeight: FontWeight.bold))),
      ],
    ),
  );

  Widget _buildBottomInfo(int blink, int dist, bool hasFace, bool isGood) => Container(
    decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatColumn('Blink', '$blink', 'k/m'),
            _buildStatColumn('Jarak', '$dist', 'cm'),
            _buildStatusColumn(hasFace ? (isGood ? 'Aman' : 'Lelah') : 'Tidak ada wajah', isGood),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _stopMonitoring, child: const Text('Stop Monitoring')))
      ],
    ),
  );

  Widget _buildStatColumn(String label, String value, String unit) => Column(children: [Text(label), Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), Text(unit)]);
  Widget _buildStatusColumn(String status, bool isGood) => Column(children: [const Text('Status'), Icon(isGood ? Icons.sentiment_satisfied : Icons.sentiment_dissatisfied, color: isGood ? Colors.green : Colors.red), Text(status)]);
}