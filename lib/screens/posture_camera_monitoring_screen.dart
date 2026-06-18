import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pastikan Anda menyesuaikan path import ini sesuai struktur folder Anda
import '../services/camera_posture_service.dart'; 
import '../theme/app_colors.dart';
import 'posture_summary_screen.dart'; // Layar ringkasan postur setelah menekan tombol stop

class PostureCameraMonitoringScreen extends StatefulWidget {
  const PostureCameraMonitoringScreen({super.key});

  @override
  State<PostureCameraMonitoringScreen> createState() => _PostureCameraMonitoringScreenState();
}

class _PostureCameraMonitoringScreenState extends State<PostureCameraMonitoringScreen> {
  CameraController? _cameraController;
  final CameraPostureService _postureService = CameraPostureService();
  
  bool _isInitialized = false;
  bool _isProcessingFrame = false; // Mencegah penumpukan frame kamera
  
  double _currentPitch = 0.0;
  bool _hasPersonInFrame = false;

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
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    // Cari kamera depan, jika tidak ada gunakan kamera pertama yang tersedia
    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.nv21, // Format optimal untuk ML Kit di Android
    );

    await _cameraController!.initialize();
    if (!mounted) return;

    setState(() {
      _isInitialized = true;
    });

    // Membaca frame kamera secara real-time
    _cameraController!.startImageStream((CameraImage image) async {
      if (_isProcessingFrame) return; // Lewati frame jika masih memproses
      _isProcessingFrame = true;

      try {
        // Memproses gambar melalui service Pose Detection
        // Asumsi service mengembalikan map berisi pitch dan deteksi orang
        final result = await _postureService.processCameraImage(
          image,
          frontCamera.sensorOrientation,
          frontCamera.lensDirection,
        );

        if (result != null && mounted) {
          setState(() {
            _currentPitch = result['pitch'] ?? 0.0;
            _hasPersonInFrame = result['hasPerson'] ?? false;
          });
        }
      } finally {
        _isProcessingFrame = false;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _postureService.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final minutes = (_secondsElapsed / 60).floor().toString().padLeft(2, '0');
    final seconds = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _stopMonitoring() async {
    final finalPitch = _currentPitch.round();
    
    // Simpan data terakhir ke SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_posture_pitch', finalPitch);
    await prefs.setInt('last_posture_duration', _secondsElapsed);

    if (!mounted) return;
    
    // Navigasi ke halaman ringkasan postur
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PostureSummaryScreen(
          finalPitch: finalPitch,
          durationInSeconds: _secondsElapsed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _cameraController == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final size = MediaQuery.of(context).size;
    
    // Toleransi kemiringan leher (misal: <= 25 derajat dianggap baik)
    int displayPitch = _currentPitch.round();
    bool isStatusGood = displayPitch <= 25; 

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Camera feed (Latar belakang)
          SizedBox(
            width: size.width,
            height: size.height,
            child: CameraPreview(_cameraController!),
          ),
          
          // 2. Overlays & UI Elements
          SafeArea(
            child: Column(
              children: [
                // Top Bar (Indikator & Timer)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8, height: 8,
                              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            const Text('Posture Monitoring...', style: TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(_formattedTime, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // Bottom Info Sheet
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn('Kemiringan', '$displayPitch°', 'Derajat'),
                          _buildStatColumn('Batas Aman', '25°', 'Maksimal'),
                          _buildStatusColumn(
                            _hasPersonInFrame ? (isStatusGood ? 'Aman' : 'Menunduk') : 'Tubuh tidak\nterdeteksi', 
                            isStatusGood && _hasPersonInFrame
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _stopMonitoring,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('Stop Monitoring', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // 3. Posture Guide Overlay
          // Mengganti kotak wajah menjadi garis panduan vertikal di tengah layar
          if (_hasPersonInFrame)
            Center(
              child: Container(
                width: size.width * 0.6,
                height: size.height * 0.5,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isStatusGood ? AppColors.primary.withOpacity(0.5) : AppColors.error.withOpacity(0.8), 
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isStatusGood ? AppColors.primary : AppColors.error,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isStatusGood ? 'Posisi Ideal' : 'Tegakkan Tubuh!',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, String unit) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        Text(unit, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildStatusColumn(String status, bool isGood) {
    return Column(
      children: [
        const Text('Status', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Icon(
          isGood ? Icons.accessibility_new_rounded : Icons.airline_seat_recline_normal_rounded, 
          color: isGood ? AppColors.primary : AppColors.error, 
          size: 28,
        ),
        Text(
          status, 
          style: TextStyle(
            fontSize: 12, 
            fontWeight: FontWeight.bold, 
            color: isGood ? AppColors.primary : AppColors.error,
          ), 
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}