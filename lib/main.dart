import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Lock orientation to landscape
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Touch Detection',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TouchDetectionScreen(),
    );
  }
}

// Data class to store touch point information
class TouchPoint {
  final Offset position;
  final double pressure;
  final double size;
  final int pointerId;
  final DateTime timestamp;
  final double orientation;
  final double tilt;

  TouchPoint({
    required this.position,
    required this.pressure,
    required this.size,
    required this.pointerId,
    required this.timestamp,
    this.orientation = 0.0,
    this.tilt = 0.0,
  });
}

class TouchDetectionScreen extends StatefulWidget {
  const TouchDetectionScreen({super.key});

  @override
  State<TouchDetectionScreen> createState() => _TouchDetectionScreenState();
}

class _TouchDetectionScreenState extends State<TouchDetectionScreen> {
  final List<TouchPoint> _touchPoints = [];
  TouchPoint? _currentTouch;
  int _totalTouches = 0;

  void _handleTouchStart(PointerDownEvent event) {
    setState(() {
      _currentTouch = TouchPoint(
        position: event.localPosition,
        pressure: event.pressure,
        size: event.size,
        pointerId: event.pointer,
        timestamp: DateTime.now(),
        orientation: event.orientation,
        tilt: event.tilt,
      );
      _touchPoints.add(_currentTouch!);
      _totalTouches++;
    });
  }

  void _handleTouchUpdate(PointerMoveEvent event) {
    setState(() {
      _currentTouch = TouchPoint(
        position: event.localPosition,
        pressure: event.pressure,
        size: event.size,
        pointerId: event.pointer,
        timestamp: DateTime.now(),
        orientation: event.orientation,
        tilt: event.tilt,
      );
      _touchPoints.add(_currentTouch!);
    });
  }

  void _handleTouchEnd(PointerUpEvent event) {
    setState(() {
      _currentTouch = null;
    });
  }

  void _clearCanvas() {
    setState(() {
      _touchPoints.clear();
      _currentTouch = null;
      _totalTouches = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Row(
          children: [
            // Drawing canvas area
            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue, width: 2),
                ),
                child: Listener(
                  onPointerDown: _handleTouchStart,
                  onPointerMove: _handleTouchUpdate,
                  onPointerUp: _handleTouchEnd,
                  child: CustomPaint(
                    painter: TouchPainter(touchPoints: _touchPoints),
                    child: Container(),
                  ),
                ),
              ),
            ),
            // Information panel
            Container(
              width: 320,
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Touch Information',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoCard(
                            'Total Touch Events',
                            _totalTouches.toString(),
                            Colors.blue,
                          ),
                          _buildInfoCard(
                            'Points Recorded',
                            _touchPoints.length.toString(),
                            Colors.green,
                          ),
                          const SizedBox(height: 16),
                          const Divider(color: Colors.white24),
                          const SizedBox(height: 16),
                          if (_currentTouch != null) ...[
                            const Text(
                              'Current Touch:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildDetailRow(
                              'Position X',
                              _currentTouch!.position.dx.toStringAsFixed(2),
                            ),
                            _buildDetailRow(
                              'Position Y',
                              _currentTouch!.position.dy.toStringAsFixed(2),
                            ),
                            _buildDetailRow(
                              'Pressure',
                              _currentTouch!.pressure.toStringAsFixed(3),
                            ),
                            _buildDetailRow(
                              'Size',
                              _currentTouch!.size.toStringAsFixed(2),
                            ),
                            _buildDetailRow(
                              'Pointer ID',
                              _currentTouch!.pointerId.toString(),
                            ),
                            _buildDetailRow(
                              'Orientation',
                              '${(_currentTouch!.orientation * 180 / 3.14159).toStringAsFixed(1)}°',
                            ),
                            _buildDetailRow(
                              'Tilt',
                              '${(_currentTouch!.tilt * 180 / 3.14159).toStringAsFixed(1)}°',
                            ),
                            _buildDetailRow(
                              'Timestamp',
                              '${_currentTouch!.timestamp.hour}:${_currentTouch!.timestamp.minute}:${_currentTouch!.timestamp.second}.${_currentTouch!.timestamp.millisecond}',
                            ),
                          ] else ...[
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Text(
                                  'Touch the canvas\nto see data',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _clearCanvas,
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear Canvas'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painter to draw the touch points
class TouchPainter extends CustomPainter {
  final List<TouchPoint> touchPoints;

  TouchPainter({required this.touchPoints});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw all touch points as connected lines
    for (int i = 0; i < touchPoints.length; i++) {
      final point = touchPoints[i];

      // Draw line connecting to previous point
      if (i > 0) {
        final previousPoint = touchPoints[i - 1];
        // Only draw line if it's the same touch (same pointer ID)
        if (point.pointerId == previousPoint.pointerId) {
          final paint = Paint()
            ..color = Colors.blue.withOpacity(0.7)
            ..strokeWidth = (point.pressure * 5).clamp(1.0, 10.0)
            ..strokeCap = StrokeCap.round;

          canvas.drawLine(previousPoint.position, point.position, paint);
        }
      }

      // Draw point with size based on pressure
      final pointPaint = Paint()
        ..color = _getPressureColor(point.pressure)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        point.position,
        (point.pressure * 8).clamp(2.0, 12.0),
        pointPaint,
      );
    }
  }

  Color _getPressureColor(double pressure) {
    // Color gradient from green (light) to red (heavy)
    if (pressure < 0.3) {
      return Colors.green.withOpacity(0.6);
    } else if (pressure < 0.6) {
      return Colors.orange.withOpacity(0.7);
    } else {
      return Colors.red.withOpacity(0.8);
    }
  }

  @override
  bool shouldRepaint(TouchPainter oldDelegate) {
    return oldDelegate.touchPoints != touchPoints;
  }
}
