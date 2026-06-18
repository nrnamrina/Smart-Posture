import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/dashboard_screen.dart';
import 'screens/camera_monitoring_screen.dart';
import 'screens/eye_monitor_tab.dart';
import 'screens/posture_monitor_tab.dart';
import 'screens/break_tracker_tab.dart';
import 'screens/statistik_tab.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartPostureApp());
}

class SmartPostureApp extends StatelessWidget {
  const SmartPostureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Posture App',
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  List<Widget> get _screens => [
    DashboardScreen(
      onNavigate: (index) {
        if (index == 1) {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const CameraMonitoringScreen()));
        } else {
          setState(() {
            _currentIndex = index;
          });
        }
      },
    ),
    const EyeMonitorTab(),
    const PostureMonitorTab(),
    const BreakTrackerTab(),
    const StatistikTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0 ? null : AppBar(
        title: Text(['Home', 'Eye-Strain Monitor', 'Posture Monitor', 'Micro-Break', 'Statistik'][_currentIndex]),
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          // Navigasi langsung ke kamera mata jika tab Mata ditekan
          if (index == 1) {
             Navigator.push(context, MaterialPageRoute(builder: (context) => const CameraMonitoringScreen()));
             return;
          }
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF34A853),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.remove_red_eye_outlined), label: 'Mata'),
          BottomNavigationBarItem(icon: Icon(Icons.airline_seat_recline_normal), label: 'Postur'),
          BottomNavigationBarItem(icon: Icon(Icons.timer_outlined), label: 'Break'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_outlined), label: 'Statistik'),
        ],
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(title));
  }
}