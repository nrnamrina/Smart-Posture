import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';

class StepTrackerService extends ChangeNotifier {
  StreamSubscription<StepCount>? _stepCountStream;
  int _stepsToday = 0;
  int _initialSteps = -1; // To calculate steps taken since app started today

  // Micro-break specific state
  int _stepsSinceLastBreak = 0;
  DateTime _lastBreakTime = DateTime.now();

  int get stepsToday => _stepsToday;
  int get stepsSinceLastBreak => _stepsSinceLastBreak;
  DateTime get lastBreakTime => _lastBreakTime;

  void startTracking() {
    _stepCountStream = Pedometer.stepCountStream.listen((StepCount event) {
      if (_initialSteps == -1) {
        _initialSteps = event.steps;
      }
      int newSteps = event.steps - _initialSteps;
      
      // Update steps taken for the break tracker
      _stepsSinceLastBreak += (newSteps - _stepsToday); 
      _stepsToday = newSteps;
      
      notifyListeners();
    }, onError: (error) {
      if (kDebugMode) {
        print("Pedometer Error: $error");
      }
    });
  }

  void resetBreakTracker() {
    _stepsSinceLastBreak = 0;
    _lastBreakTime = DateTime.now();
    notifyListeners();
  }

  void stopTracking() {
    _stepCountStream?.cancel();
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }
}
