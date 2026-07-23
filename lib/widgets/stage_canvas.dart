import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/dancer.dart';
import '../models/formation.dart';

/// 舞台画布 - 显示舞者位置和舞台网格
class StageCanvas extends StatefulWidget {
  final Formation? formation;
  final List<Dancer>? interpolatedDancers; // 新增：支持插值后的舞者列表
  final double stageWidth;
  final double stageDepth;
  final Function(String dancerId, double x, double y)? onDancerMoved;
  final Function(String dancerId, bool isMultiSelect)? onDancerSelected;
  final Set<String>? selectedDancerIds; // 改为Set支持多选

  const StageCanvas({
    super.key,
    this.formation,
    this.interpolatedDancers,
    this.stageWidth = 10.0,
    this.stageDepth = 10.0,
    this.onDancerMoved,
    this.onDancerSelected,
    this.selectedDancerIds,
  });

  @override
  State<StageCanvas> createState() => _StageCanvasState();
}

class _StageCanvasState extends State<StageCanvas> {
  String? _draggingDancerId;
  Offset? _dragOffset;
  bool _isCtrlPressed = false;

  @override
  Widget build(BuildContext context) {
    return RawKeyboardListener(
      focusNode: FocusNode(),
      onKey: (event) {
        setState(() {
          _isCtrlPressed = event.isControlPressed || event.isMetaPressed;
        });
      },
      child: GestureDetector(
        onPanStart: (details) {
          final localPosition = details.localPosition;
          final dancer = _findDancerAtPosition(localPosition);
          if (dancer != null) {
            setState(() {
              _draggingDancerId = dancer.id;
              widget.onDancerSelected?.call(dancer.id, _isCtrlPressed);
            });
          }
        },
        onPanUpdate: (details) {
        if (_draggingDancerId != null) {
          setState(() {
            _dragOffset = details.localPosition;
          });
        }
      },
      onPanEnd: (details) {
        if (_draggingDancerId != null && _dragOffset != null) {
          final renderBox = context.findRenderObject() as RenderBox;
          final size = renderBox.size;

          // 将屏幕坐标转换为舞台坐标
          final stageCoords = _screenToStageCoords(_dragOffset!, size);

          // 网格吸附（0.5m精度）
          final snappedX = (stageCoords.dx * 2).round() / 2.0;
          final snappedY = (stageCoords.dy * 2).round() / 2.0;

          widget.onDancerMoved?.call(_draggingDancerId!, snappedX, snappedY);
        }
        setState(() {
          _draggingDancerId = null;
          _dragOffset = null;
        });
      },
        child: CustomPaint(
          painter: StagePainter(
            formation: widget.formation,
            interpolatedDancers: widget.interpolatedDancers,
            stageWidth: widget.stageWidth,
            stageDepth: widget.stageDepth,
            selectedDancerIds: widget.selectedDancerIds,
            draggingDancerId: _draggingDancerId,
            dragOffset: _dragOffset,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }

  Dancer? _findDancerAtPosition(Offset position) {
    if (widget.formation == null) return null;

    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    for (final dancer in widget.formation!.dancers) {
      final screenPos = _stageToScreenCoords(Offset(dancer.x, dancer.y), size);
      final distance = (position - screenPos).distance;

      // 点击范围：20像素
      if (distance < 20) {
        return dancer;
      }
    }
    return null;
  }

  Offset _stageToScreenCoords(Offset stageCoords, Size canvasSize) {
    // 舞台中心对应屏幕中心，Y轴翻转（舞台向前是负Y）
    final centerX = canvasSize.width / 2;
    final centerY = canvasSize.height / 2;

    // 计算缩放比例（留出边距）
    final margin = 40.0;
    final scaleX = (canvasSize.width - margin * 2) / widget.stageWidth;
    final scaleY = (canvasSize.height - margin * 2) / widget.stageDepth;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    return Offset(
      centerX + stageCoords.dx * scale,
      centerY - stageCoords.dy * scale, // Y轴翻转
    );
  }

  Offset _screenToStageCoords(Offset screenCoords, Size canvasSize) {
    final centerX = canvasSize.width / 2;
    final centerY = canvasSize.height / 2;

    final margin = 40.0;
    final scaleX = (canvasSize.width - margin * 2) / widget.stageWidth;
    final scaleY = (canvasSize.height - margin * 2) / widget.stageDepth;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    return Offset(
      (screenCoords.dx - centerX) / scale,
      -(screenCoords.dy - centerY) / scale, // Y轴翻转
    );
  }
}

/// 舞台绘制器
class StagePainter extends CustomPainter {
  final Formation? formation;
  final List<Dancer>? interpolatedDancers;
  final double stageWidth;
  final double stageDepth;
  final Set<String>? selectedDancerIds; // 改为Set支持多选
  final String? draggingDancerId;
  final Offset? dragOffset;

  StagePainter({
    this.formation,
    this.interpolatedDancers,
    required this.stageWidth,
    required this.stageDepth,
    this.selectedDancerIds,
    this.draggingDancerId,
    this.dragOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    // 计算缩放比例
    final margin = 40.0;
    final scaleX = (size.width - margin * 2) / stageWidth;
    final scaleY = (size.height - margin * 2) / stageDepth;
    final scale = scaleX < scaleY ? scaleX : scaleY;

    // 绘制背景
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF1A1A1F),
    );

    // 绘制网格
    _drawGrid(canvas, size, centerX, centerY, scale);

    // 绘制舞台边界
    _drawStageBounds(canvas, centerX, centerY, scale);

    // 绘制坐标轴
    _drawAxes(canvas, size, centerX, centerY, scale);

    // 绘制舞者
    final dancersToRender = interpolatedDancers ?? formation?.dancers ?? [];
    for (final dancer in dancersToRender) {
      final isDragging = dancer.id == draggingDancerId;
      final isSelected = selectedDancerIds?.contains(dancer.id) ?? false;

      Offset position;
      if (isDragging && dragOffset != null) {
        position = dragOffset!;
      } else {
        position = Offset(
          centerX + dancer.x * scale,
          centerY - dancer.y * scale,
        );
      }

      _drawDancer(canvas, dancer, position, isSelected, isDragging);
    }
  }

  void _drawGrid(Canvas canvas, Size size, double centerX, double centerY, double scale) {
    final gridPaint = Paint()
      ..color = const Color(0xFF2A2A3F)
      ..strokeWidth = 1.0;

    // 绘制网格线（每0.5m一条）
    final gridStep = 0.5;
    final numLinesX = (stageWidth / gridStep).ceil();
    final numLinesY = (stageDepth / gridStep).ceil();

    // 垂直线
    for (int i = -numLinesX; i <= numLinesX; i++) {
      final x = centerX + i * gridStep * scale;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }

    // 水平线
    for (int i = -numLinesY; i <= numLinesY; i++) {
      final y = centerY + i * gridStep * scale;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }
  }

  void _drawStageBounds(Canvas canvas, double centerX, double centerY, double scale) {
    final boundsPaint = Paint()
      ..color = Colors.blue.withOpacity(0.3)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final rect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: stageWidth * scale,
      height: stageDepth * scale,
    );

    canvas.drawRect(rect, boundsPaint);
  }

  void _drawAxes(Canvas canvas, Size size, double centerX, double centerY, double scale) {
    // X轴（红色）
    final xAxisPaint = Paint()
      ..color = Colors.red.withOpacity(0.5)
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      xAxisPaint,
    );

    // Y轴（绿色）
    final yAxisPaint = Paint()
      ..color = Colors.green.withOpacity(0.5)
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height),
      yAxisPaint,
    );
  }

  void _drawDancer(Canvas canvas, Dancer dancer, Offset position, bool isSelected, bool isDragging) {
    // 舞者圆圈
    final dancerPaint = Paint()
      ..color = Color(dancer.color)
      ..style = PaintingStyle.fill;

    final radius = isDragging ? 18.0 : 16.0;
    canvas.drawCircle(position, radius, dancerPaint);

    // 选中高亮
    if (isSelected) {
      final highlightPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;

      canvas.drawCircle(position, radius + 4, highlightPaint);
    }

    // 拖拽时的阴影
    if (isDragging) {
      final shadowPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);

      canvas.drawCircle(position, radius, shadowPaint);
    }

    // 舞者名称
    final textPainter = TextPainter(
      text: TextSpan(
        text: dancer.name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        position.dx - textPainter.width / 2,
        position.dy + radius + 4,
      ),
    );
  }

  @override
  bool shouldRepaint(StagePainter oldDelegate) {
    return oldDelegate.formation != formation ||
        oldDelegate.selectedDancerIds != selectedDancerIds ||
        oldDelegate.draggingDancerId != draggingDancerId ||
        oldDelegate.dragOffset != dragOffset ||
        oldDelegate.interpolatedDancers != interpolatedDancers;
  }
}

