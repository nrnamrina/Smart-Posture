import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:sensors_plus/sensors_plus.dart';

class PostureService extends ChangeNotifier {
  // Singleton pattern
  static final PostureService _instance = PostureService._internal();
  factory PostureService() => _instance;
  PostureService._internal();
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  
  double _currentPitch = 0.0;
  bool _isMonitoring = false;
  
  // Posture state
  bool _isSlouching = false;
  DateTime? _slouchStartTime;
  
  static const double _slouchThreshold = 35.0; // degrees
  static const int _maxSlouchSeconds = 5; // 5 seconds for demo

  double get currentPitch => _currentPitch;
  bool get isMonitoring => _isMonitoring;
  bool get isSlouching => _isSlouching;

  // Callback for alert
  Function()? onSlouchAlert;

  void startMonitoring() {
    if (_isMonitoring) return;
    
    _isMonitoring = true;
    _accelerometerSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      // Calculate pitch
      double x = event.x;
      double y = event.y;
      double z = event.z;
      
      double pitch = atan2(z, sqrt(x * x + y * y)) * (180 / pi);
      
      // Update pitch (smooth it out simply)
      _currentPitch = pitch;
      
      _checkPosture(pitch);
      notifyListeners();
    });
  }

  void _checkPosture(double pitch) {
    if (pitch > _slouchThreshold) {
      if (!_isSlouching) {
        _isSlouching = true;
        _slouchStartTime = DateTime.now();
      } else {
        if (_slouchStartTime != null) {
          final elapsedSeconds = DateTime.now().difference(_slouchStartTime!).inSeconds;
          // Trigger alert if slouched for too long
          // For demo purposes, we can set this to 5 seconds.
          if (elapsedSeconds > _maxSlouchSeconds) {
            if (onSlouchAlert != null) {
              onSlouchAlert!();
              // Reset timer to not spam
              _slouchStartTime = DateTime.now();
            }
          }
        }
      }
    } else {
      if (_isSlouching) {
        _isSlouching = false;
        _slouchStartTime = null;
      }
    }
  }

  void stopMonitoring() {
    _accelerometerSubscription?.cancel();
    _isMonitoring = false;
    _isSlouching = false;
    _slouchStartTime = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stopMonitoring();
    super.dispose();
  }
}
