import 'package:flutter/material.dart';
import '../models/formation.dart';

/// 时间轴组件 - 显示时间进度、关键帧标记
class TimelineWidget extends StatefulWidget {
  final int currentTime;
  final int duration;
  final List<Formation> formations;
  final bool isPlaying;
  final String? beatTapStatus;
  final bool isBeatTapHolding;
  final bool isBeatTapTransition;
  final int? beatTapStartTime;
  final int? beatTapReleaseTime;
  final Function(int time)? onTimeChanged;
  final Function()? onPlayPause;
  final Function(int timestamp)? onFormationTap;

  const TimelineWidget({
    super.key,
    required this.currentTime,
    required this.duration,
    required this.formations,
    this.isPlaying = false,
    this.beatTapStatus,
    this.isBeatTapHolding = false,
    this.isBeatTapTransition = false,
    this.beatTapStartTime,
    this.beatTapReleaseTime,
    this.onTimeChanged,
    this.onPlayPause,
    this.onFormationTap,
  });

  @override
  State<TimelineWidget> createState() => _TimelineWidgetState();
}

class _TimelineWidgetState extends State<TimelineWidget> {
  bool _isDragging = false;
  double? _dragPosition;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        border: Border.all(color: const Color(0xFF2A2A3F)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // 时间轴主区域
          Expanded(
            child: GestureDetector(
              onTapDown: (details) {
                _handleTimelineClick(details.localPosition);
              },
              onPanStart: (details) {
                setState(() {
                  _isDragging = true;
                  _dragPosition = details.localPosition.dx;
                });
              },
              onPanUpdate: (details) {
                setState(() {
                  _dragPosition = details.localPosition.dx;
                });
                _updateTimeFromPosition(details.localPosition.dx);
              },
              onPanEnd: (details) {
                setState(() {
                  _isDragging = false;
                  _dragPosition = null;
                });
              },
              child: CustomPaint(
                painter: TimelinePainter(
                  currentTime: widget.currentTime,
                  duration: widget.duration,
                  formations: widget.formations,
                  isBeatTapHolding: widget.isBeatTapHolding,
                  isBeatTapTransition: widget.isBeatTapTransition,
                  beatTapStartTime: widget.beatTapStartTime,
                  beatTapReleaseTime: widget.beatTapReleaseTime,
                  isDragging: _isDragging,
                  dragPosition: _dragPosition,
                ),
                size: Size.infinite,
              ),
            ),
          ),
          // 播放控制栏
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFF2A2A3F)),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    widget.isPlaying ? Icons.pause : Icons.play_arrow,
                  ),
                  onPressed: widget.onPlayPause,
                  tooltip: widget.isPlaying ? '暂停' : '播放',
                ),
                const SizedBox(width: 8),
                Text(_formatTime(widget.currentTime)),
                if (widget.beatTapStatus != null) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.beatTapStatus!.contains('保持')
                          ? Colors.green.withValues(alpha: 0.18)
                          : Colors.red.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      widget.beatTapStatus!,
                      style: TextStyle(
                        color: widget.beatTapStatus!.contains('保持')
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 2,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                    ),
                    child: Slider(
                      value: widget.duration > 0
                          ? widget.currentTime / widget.duration
                          : 0.0,
                      onChanged: (value) {
                        widget.onTimeChanged?.call(
                          (value * widget.duration).round(),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(_formatTime(widget.duration)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleTimelineClick(Offset position) {
    _updateTimeFromPosition(position.dx);
  }

  void _updateTimeFromPosition(double x) {
    final renderBox = context.findRenderObject() as RenderBox;
    final width = renderBox.size.width;

    final ratio = (x / width).clamp(0.0, 1.0);
    final time = (ratio * widget.duration).round();

    widget.onTimeChanged?.call(time);
  }

  String _formatTime(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    final remainingMillis = (milliseconds % 1000) ~/ 10;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}.'
        '${remainingMillis.toString().padLeft(2, '0')}';
  }
}

/// 时间轴绘制器
class TimelinePainter extends CustomPainter {
  final int currentTime;
  final int duration;
  final List<Formation> formations;
  final int formationsRevision;
  final bool isBeatTapHolding;
  final bool isBeatTapTransition;
  final int? beatTapStartTime;
  final int? beatTapReleaseTime;
  final bool isDragging;
  final double? dragPosition;

  TimelinePainter({
    required this.currentTime,
    required this.duration,
    required this.formations,
    this.isBeatTapHolding = false,
    this.isBeatTapTransition = false,
    this.beatTapStartTime,
    this.beatTapReleaseTime,
    this.isDragging = false,
    this.dragPosition,
  }) : formationsRevision = Object.hashAll(
          formations.map(
            (formation) => Object.hash(
              formation.id,
              formation.name,
              formation.timestamp,
              formation.holdDuration,
              formation.duration,
            ),
          ),
        );

  @override
  void paint(Canvas canvas, Size size) {
    // 背景
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF1A1A1F),
    );

    // 绘制时间刻度
    _drawTimeMarkers(canvas, size);

    // F 拍打生成的绿色保持段与红色变化段。
    _drawFormationIntervals(canvas, size);
    _drawBeatTapPreview(canvas, size);

    // 绘制关键帧标记
    _drawFormationMarkers(canvas, size);

    // 绘制播放头
    final playheadX = dragPosition ?? _timeToPosition(currentTime, size.width);
    _drawPlayhead(canvas, size, playheadX);
  }

  void _drawTimeMarkers(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF3A3A4F)
      ..strokeWidth = 1.0;

    final textPaint = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // 每秒绘制一个刻度
    final step = 1000; // 1秒
    final numMarkers = (duration / step).ceil();

    for (int i = 0; i <= numMarkers; i++) {
      final time = i * step;
      final x = _timeToPosition(time, size.width);

      // 刻度线
      canvas.drawLine(
        Offset(x, size.height - 20),
        Offset(x, size.height),
        paint,
      );

      // 时间标签（每5秒显示一次）
      if (i % 5 == 0) {
        final seconds = time ~/ 1000;
        textPaint.text = TextSpan(
          text: '${seconds}s',
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
          ),
        );
        textPaint.layout();
        textPaint.paint(
          canvas,
          Offset(x - textPaint.width / 2, size.height - 35),
        );
      }
    }
  }

  void _drawFormationMarkers(Canvas canvas, Size size) {
    for (final formation in formations) {
      final x = _timeToPosition(formation.timestamp, size.width);

      // 关键帧标记线
      final linePaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.0;

      canvas.drawLine(
        Offset(x, 20),
        Offset(x, size.height - 40),
        linePaint,
      );

      // 关键帧圆点
      final circlePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, 15), 5, circlePaint);

      // 关键帧名称
      final textPainter = TextPainter(
        text: TextSpan(
          text: formation.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      // 背景矩形
      final textRect = Rect.fromLTWH(
        x - textPainter.width / 2 - 4,
        2,
        textPainter.width + 8,
        textPainter.height + 4,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(textRect, const Radius.circular(3)),
        Paint()..color = const Color(0xFF1E1E2E),
      );

      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, 4),
      );
    }
  }

  void _drawFormationIntervals(Canvas canvas, Size size) {
    const top = 38.0;
    final height = (size.height - 78).clamp(0.0, size.height);

    for (var index = 0; index < formations.length; index++) {
      final formation = formations[index];
      if (index > 0 && formation.duration > 0) {
        final start = _timeToPosition(
          (formation.timestamp - formation.duration).clamp(0, duration),
          size.width,
        );
        final end = _timeToPosition(formation.timestamp, size.width);
        canvas.drawRect(
          Rect.fromLTWH(start, top, end - start, height),
          Paint()..color = Colors.red.withValues(alpha: 0.18),
        );
      }

      if (formation.holdDuration > 0) {
        final start = _timeToPosition(formation.timestamp, size.width);
        final end = _timeToPosition(
          (formation.timestamp + formation.holdDuration).clamp(0, duration),
          size.width,
        );
        canvas.drawRect(
          Rect.fromLTWH(start, top, end - start, height),
          Paint()..color = Colors.green.withValues(alpha: 0.18),
        );
      }
    }
  }

  void _drawBeatTapPreview(Canvas canvas, Size size) {
    final startTime = beatTapStartTime;
    if (startTime == null) return;

    if (isBeatTapHolding) {
      _drawPreviewRegion(canvas, size, startTime, currentTime, Colors.green);
      return;
    }

    final releaseTime = beatTapReleaseTime;
    if (isBeatTapTransition && releaseTime != null) {
      _drawPreviewRegion(canvas, size, startTime, releaseTime, Colors.green);
      _drawPreviewRegion(canvas, size, releaseTime, currentTime, Colors.red);
    }
  }

  void _drawPreviewRegion(
    Canvas canvas,
    Size size,
    int startTime,
    int endTime,
    Color color,
  ) {
    if (endTime <= startTime) return;
    final start = _timeToPosition(startTime.clamp(0, duration), size.width);
    final end = _timeToPosition(endTime.clamp(0, duration), size.width);
    canvas.drawRect(
      Rect.fromLTWH(
        start,
        38,
        end - start,
        (size.height - 78).clamp(0, size.height),
      ),
      Paint()..color = color.withValues(alpha: 0.5),
    );
  }

  void _drawPlayhead(Canvas canvas, Size size, double x) {
    // 播放头线
    final linePaint = Paint()
      ..color = isDragging ? Colors.yellow : Colors.red
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(x, 0),
      Offset(x, size.height),
      linePaint,
    );

    // 播放头三角形
    final trianglePath = Path()
      ..moveTo(x - 6, 0)
      ..lineTo(x + 6, 0)
      ..lineTo(x, 10)
      ..close();

    canvas.drawPath(
      trianglePath,
      Paint()..color = isDragging ? Colors.yellow : Colors.red,
    );
  }

  double _timeToPosition(int time, double width) {
    if (duration == 0) return 0;
    return (time / duration) * width;
  }

  @override
  bool shouldRepaint(TimelinePainter oldDelegate) {
    return oldDelegate.currentTime != currentTime ||
        oldDelegate.duration != duration ||
        oldDelegate.formationsRevision != formationsRevision ||
        oldDelegate.isBeatTapHolding != isBeatTapHolding ||
        oldDelegate.isBeatTapTransition != isBeatTapTransition ||
        oldDelegate.beatTapStartTime != beatTapStartTime ||
        oldDelegate.beatTapReleaseTime != beatTapReleaseTime ||
        oldDelegate.isDragging != isDragging ||
        oldDelegate.dragPosition != dragPosition;
  }
}
