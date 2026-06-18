import 'dart:async';
import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart'; // Dibutuhkan untuk WriteBuffer
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart'; // Import ini wajib ada

class CameraPostureService extends ChangeNotifier {
  final PoseDetector _poseDetector = PoseDetector(options: PoseDetectorOptions());
  bool _isProcessing = false;

  Future<Map<String, dynamic>?> processCameraImage(
    CameraImage image,
    int sensorOrientation,
    CameraLensDirection lensDirection,
  ) async {
    if (_isProcessing) return null;
    _isProcessing = true;

    try {
      // 1. Menyesuaikan format dan rotasi dengan API Google ML Kit terbaru
      final format = InputImageFormat.values.firstWhere(
        (f) => f.rawValue == image.format.raw,
        orElse: () => InputImageFormat.nv21,
      );

      final rotation = InputImageRotation.values.firstWhere(
        (r) => r.rawValue == sensorOrientation,
        orElse: () => InputImageRotation.rotation0deg,
      );

      // 2. Membangun metadata gambar
      final metadata = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.isNotEmpty ? image.planes.first.bytesPerRow : 0,
      );

      // 3. Menggabungkan array byte gambar (Wajib untuk mencegah crash di beberapa tipe Android)
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: metadata,
      );

      // 4. Proses Deteksi Postur Tubuh
      final List<Pose> poses = await _poseDetector.processImage(inputImage);
      
      bool hasPerson = poses.isNotEmpty;
      double pitch = 0.0;

      if (hasPerson) {
        final Pose pose = poses.first;
        final PoseLandmark? ear = pose.landmarks[PoseLandmarkType.leftEar];
        final PoseLandmark? shoulder = pose.landmarks[PoseLandmarkType.leftShoulder];

        if (ear != null && shoulder != null) {
          // Menghitung kemiringan kepala ke bahu
          double dx = ear.x - shoulder.x;
          double dy = ear.y - shoulder.y;
          double angleInRadians = atan2(dx, dy);
          pitch = (angleInRadians * (180 / pi)).abs();
        }
      }

      return {
        'pitch': pitch,
        'hasPerson': hasPerson,
      };
    } catch (e) {
      debugPrint("Error processing pose: $e");
      return null;
    } finally {
      _isProcessing = false;
    }
  }

  @override
  void dispose() {
    _poseDetector.close();
    super.dispose();
  }
}