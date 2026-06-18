import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectorService {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true, // For eye open probabilities
      enableTracking: true,
      minFaceSize: 0.1,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  bool _isProcessing = false;

  // State for blink detection
  bool _isLeftEyeClosed = false;
  bool _isRightEyeClosed = false;
  int _blinkCount = 0;
  DateTime? _startTime;

  // We consider an eye closed if probability is less than 0.2
  static const double _eyeClosedThreshold = 0.2;
  static const double _eyeOpenThreshold = 0.6;

  void startTracking() {
    _blinkCount = 0;
    _startTime = DateTime.now();
    _isLeftEyeClosed = false;
    _isRightEyeClosed = false;
  }

  void stopTracking() {
    _startTime = null;
  }

  int get currentBlinkRate {
    if (_startTime == null) return 0;
    final elapsedMinutes =
        DateTime.now().difference(_startTime!).inSeconds / 60.0;
    if (elapsedMinutes <= 0) return 0;
    return (_blinkCount / elapsedMinutes).round();
  }

  Future<FaceDetectionResult?> processImage(
    CameraImage image,
    int sensorOrientation,
    CameraLensDirection cameraLensDirection,
  ) async {
    if (_isProcessing) return null;
    _isProcessing = true;

    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final Size imageSize = Size(
        image.width.toDouble(),
        image.height.toDouble(),
      );

      InputImageRotation imageRotation =
          InputImageRotationValue.fromRawValue(sensorOrientation) ??
          InputImageRotation.rotation0deg;

      final inputImageFormat =
          InputImageFormatValue.fromRawValue(image.format.raw) ??
          InputImageFormat.nv21;

      final inputImageMetadata = InputImageMetadata(
        size: imageSize,
        rotation: imageRotation,
        format: inputImageFormat,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        metadata: inputImageMetadata,
      );

      final faces = await _faceDetector.processImage(inputImage);

      FaceDetectionResult result = FaceDetectionResult(
        faces: faces,
        blinkRate: currentBlinkRate,
        estimatedDistanceCm: 0,
      );

      if (faces.isNotEmpty) {
        final face = faces.first;

        // Detect Blinks
        if (face.leftEyeOpenProbability != null &&
            face.rightEyeOpenProbability != null) {
          final leftOpen = face.leftEyeOpenProbability!;
          final rightOpen = face.rightEyeOpenProbability!;

          // Transition to closed
          if (leftOpen < _eyeClosedThreshold &&
              rightOpen < _eyeClosedThreshold) {
            if (!_isLeftEyeClosed && !_isRightEyeClosed) {
              _isLeftEyeClosed = true;
              _isRightEyeClosed = true;
            }
          }
          // Transition to open (Blink completed)
          else if (leftOpen > _eyeOpenThreshold &&
              rightOpen > _eyeOpenThreshold) {
            if (_isLeftEyeClosed && _isRightEyeClosed) {
              _blinkCount++;
              _isLeftEyeClosed = false;
              _isRightEyeClosed = false;
            }
          }
        }

        // Estimate distance based on face bounding box width relative to image width
        // This is a rough heuristic. A typical face is ~15cm wide.
        // F = focal length (pixels). We assume a generic mobile camera FoV.
        double faceWidthInImage = face.boundingBox.width;
        if (faceWidthInImage > 0) {
          // Heuristic formula: Distance = (Real Face Width * Focal Length) / Image Face Width
          // Let's use a simpler heuristic for demo:
          double ratio = faceWidthInImage / imageSize.width;
          // If face takes 50% of screen, distance might be ~20cm.
          // If face takes 20% of screen, distance might be ~50cm.
          // distance = K / ratio
          double estimatedDistance = 10.0 / ratio;
          result.estimatedDistanceCm = estimatedDistance
              .clamp(10.0, 100.0)
              .round();
        }
      }

      _isProcessing = false;
      return result;
    } catch (e) {
      _isProcessing = false;
      return null;
    }
  }

  void dispose() {
    _faceDetector.close();
  }
}

class FaceDetectionResult {
  final List<Face> faces;
  final int blinkRate;
  int estimatedDistanceCm;

  FaceDetectionResult({
    required this.faces,
    required this.blinkRate,
    required this.estimatedDistanceCm,
  });
}
