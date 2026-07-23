import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// 性能监控组件 - 显示FPS
class PerformanceOverlay extends StatefulWidget {
  const PerformanceOverlay({super.key});

  @override
  State<PerformanceOverlay> createState() => _PerformanceOverlayState();
}

class _PerformanceOverlayState extends State<PerformanceOverlay> {
  double _fps = 0;
  int _frameCount = 0;
  Duration _lastTimestamp = Duration.zero;

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(_onFrame);
  }

  void _onFrame(Duration timestamp) {
    if (!mounted) return;

    _frameCount++;

    final elapsed = timestamp - _lastTimestamp;
    if (elapsed.inMilliseconds >= 1000) {
      setState(() {
        _fps = _frameCount / (elapsed.inMilliseconds / 1000);
        _frameCount = 0;
        _lastTimestamp = timestamp;
      });
    }

    SchedulerBinding.instance.addPostFrameCallback(_onFrame);
  }

  @override
  Widget build(BuildContext context) {
    final fpsColor = _fps >= 55
        ? Colors.green
        : _fps >= 30
            ? Colors.orange
            : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: fpsColor.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.speed,
            size: 16,
            color: fpsColor,
          ),
          const SizedBox(width: 6),
          Text(
            '${_fps.toStringAsFixed(1)} FPS',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'monospace',
              color: fpsColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// FPS显示开关Widget
class FpsToggle extends StatefulWidget {
  const FpsToggle({super.key});

  @override
  State<FpsToggle> createState() => _FpsToggleState();
}

class _FpsToggleState extends State<FpsToggle> {
  bool _showFps = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (_showFps)
          const Positioned(
            top: 16,
            right: 16,
            child: PerformanceOverlay(),
          ),
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton.small(
            onPressed: () {
              setState(() {
                _showFps = !_showFps;
              });
            },
            tooltip: _showFps ? '隐藏FPS' : '显示FPS',
            backgroundColor: Colors.black.withOpacity(0.5),
            child: Icon(
              _showFps ? Icons.visibility_off : Icons.visibility,
              size: 20,
              color: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }
}
