import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PostureMonitoringScreen extends StatefulWidget {
  const PostureMonitoringScreen({super.key});

  @override
  State<PostureMonitoringScreen> createState() => _PostureMonitoringScreenState();
}

class _PostureMonitoringScreenState extends State<PostureMonitoringScreen> {
  CameraController? _controller;
  final PoseDetector _poseDetector = PoseDetector(options: PoseDetectorOptions(mode: PoseDetectionMode.stream));
  
  bool _isProcessing = false;
  String _postureStatus = "Mendeteksi...";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    _controller = CameraController(cameras.first, ResolutionPreset.medium);
    await _controller!.initialize();
    
    if (!mounted) return;
    
    _controller!.startImageStream((image) async {
      if (_isProcessing) return;
      _isProcessing = true;

      try {
        final inputImage = InputImage.fromBytes(
          bytes: image.planes[0].bytes,
          metadata: InputImageMetadata(
            size: Size(image.width.toDouble(), image.height.toDouble()),
            rotation: InputImageRotation.rotation90deg,
            format: InputImageFormat.nv21,
            bytesPerRow: image.planes[0].bytesPerRow,
          ),
        );

        final poses = await _poseDetector.processImage(inputImage);
        if (poses.isNotEmpty) {
          _analyzePosture(poses.first);
        }
      } catch (e) {
        debugPrint("Error: $e");
      } finally {
        _isProcessing = false;
      }
    });
    setState(() {});
  }

  void _analyzePosture(Pose pose) {
    final shoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final hip = pose.landmarks[PoseLandmarkType.leftHip];
    
    if (shoulder == null || hip == null) return;

    // Menghitung kemiringan tubuh (Bahu vs Pinggul)
    double angle = (atan2(hip.y - shoulder.y, hip.x - shoulder.x) * 180 / pi).abs();
    
    // Status logika: 90 derajat adalah ideal tegak
    String newStatus = (angle > 75 && angle < 105) ? "Baik" : "Membungkuk";

    if (_postureStatus != newStatus && mounted) {
      setState(() => _postureStatus = newStatus);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _poseDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _controller == null || !_controller!.value.isInitialized
        ? const Center(child: CircularProgressIndicator())
        : Stack(
            children: [
              CameraPreview(_controller!),
              Positioned(
                bottom: 50,
                left: 0, right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: _postureStatus == "Baik" ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(20)
                    ),
                    child: Text(_postureStatus, style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
    );
  }
}