import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:signals/signals_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // showPerformanceOverlay: true,
      home: ShaderPage(),
    );
  }
}

class ShaderPage extends StatefulWidget {
  const ShaderPage({super.key});

  @override
  State<ShaderPage> createState() => _ShaderPageState();
}

class _ShaderPageState extends State<ShaderPage>
    with SingleTickerProviderStateMixin {
  final _time = signal(0.0);
  FragmentShader? _cachedShader;
  late Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _loadShader();

    _ticker = createTicker((elapsed) {
      // Update the signal directly without calling setState()
      _time.value = elapsed.inMilliseconds / 1000;
    });
    _ticker.start();
  }

  Future<void> _loadShader() async {
    try {
      final program = await FragmentProgram.fromAsset('shaders/shader.frag');
      // We only call setState once when the shader is ready
      setState(() {
        _cachedShader = program.fragmentShader();
      });
    } catch (e) {
      debugPrint('Shader load failed: $e');
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _cachedShader?.dispose(); // Don't forget to dispose the shader!
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. OUTSIDE: Handle the one-time loading state
    if (_cachedShader == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // 2. INSIDE: The shader is ready, now start the high-frequency updates
    return Scaffold(
      backgroundColor: Colors.black,
      body: RepaintBoundary(
        child: Watch((context) {
          return CustomPaint(
            painter: ShaderPainter(
              shader: _cachedShader!,
              time: _time.value, // This is the only thing changing!
            ),
            size: Size.infinite,
          );
        }),
      ),
    );
  }
}

class ShaderPainter extends CustomPainter {
  final FragmentShader shader;
  final double time;

  ShaderPainter({super.repaint, required this.shader, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    shader.setFloat(0, size.width);
    shader.setFloat(1, size.height);
    shader.setFloat(2, time);

    final paint = Paint()..shader = shader;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
