import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:path/path.dart' as path;
import '../models/dance_group.dart';
import '../models/formation.dart';
import '../services/interpolation_service.dart';

/// 文件管理服务
class FileService {
  /// 打开项目文件
  static Future<DanceGroup?> openProject() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['ftproj', 'json'],
        dialogTitle: '打开项目文件',
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = File(result.files.first.path!);
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      return DanceGroup.fromJson(jsonData);
    } catch (e) {
      throw Exception('打开项目失败: $e');
    }
  }

  /// 保存项目文件
  static Future<String?> saveProject(DanceGroup group) async {
    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: '保存项目文件',
        fileName: '${group.name}.ftproj',
        type: FileType.custom,
        allowedExtensions: ['ftproj'],
      );

      if (result == null) {
        return null;
      }

      final file = File(result);
      final jsonData = group.toJson();
      final jsonString = JsonEncoder.withIndent('  ').convert(jsonData);

      await file.writeAsString(jsonString);
      return result;
    } catch (e) {
      throw Exception('保存项目失败: $e');
    }
  }

  /// 选择视频文件
  static Future<String?> pickVideoFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        dialogTitle: '选择参考视频',
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      return result.files.first.path;
    } catch (e) {
      throw Exception('选择视频失败: $e');
    }
  }

  /// 选择音频文件
  static Future<String?> pickAudioFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        dialogTitle: '选择音频文件',
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      return result.files.first.path;
    } catch (e) {
      throw Exception('选择音频失败: $e');
    }
  }

  /// 获取应用文档目录
  static Future<Directory> getDocumentsDirectory() async {
    return await getApplicationDocumentsDirectory();
  }

  /// 获取最近打开的文件列表
  static Future<List<String>> getRecentFiles() async {
    try {
      final dir = await getDocumentsDirectory();
      final recentFile = File('${dir.path}/.recent_files.json');

      if (!await recentFile.exists()) {
        return [];
      }

      final jsonString = await recentFile.readAsString();
      final List<dynamic> jsonList = jsonDecode(jsonString);

      return jsonList.cast<String>();
    } catch (e) {
      return [];
    }
  }

  /// 添加到最近打开的文件
  static Future<void> addRecentFile(String path) async {
    try {
      final dir = await getDocumentsDirectory();
      final recentFile = File('${dir.path}/.recent_files.json');

      List<String> recentFiles = await getRecentFiles();

      // 移除已存在的，添加到开头
      recentFiles.remove(path);
      recentFiles.insert(0, path);

      // 只保留最近10个
      if (recentFiles.length > 10) {
        recentFiles = recentFiles.sublist(0, 10);
      }

      final jsonString = jsonEncode(recentFiles);
      await recentFile.writeAsString(jsonString);
    } catch (e) {
      // 忽略错误
    }
  }

  /// 导出为视频
  static Future<String?> exportVideo({
    required DanceGroup group,
    required String audioVideoPath,
    required int width,
    required int height,
    required int fps,
    required bool enableInterpolation,
    Function(double progress, String status)? onProgress,
  }) async {
    try {
      onProgress?.call(0.0, '准备导出...');

      // 1. 选择输出路径
      final outputPath = await FilePicker.platform.saveFile(
        dialogTitle: '导出视频',
        fileName: '${group.name}_export.mp4',
        type: FileType.custom,
        allowedExtensions: ['mp4'],
      );

      if (outputPath == null) {
        return null;
      }

      // 2. 创建临时帧目录
      final tempDir = await getTemporaryDirectory();
      final framesDir = Directory(
        path.join(tempDir.path, 'frames_${DateTime.now().millisecondsSinceEpoch}'),
      );
      await framesDir.create();

      onProgress?.call(0.1, '渲染帧 (0%)...');

      // 3. 获取视频时长（从关键帧或默认值）
      final duration = _calculateDuration(group);
      final totalFrames = (duration * fps / 1000).ceil();

      // 4. 渲染每一帧为PNG
      for (int frameIndex = 0; frameIndex < totalFrames; frameIndex++) {
        final timestamp = (frameIndex * 1000 / fps).round();

        // 获取当前时间的队形（考虑插值）
        final formation = _getFormationAtTime(
          group,
          timestamp,
          enableInterpolation,
        );

        // 渲染为图像
        final image = await _renderFormationToImage(
          formation,
          group.stageWidth,
          group.stageDepth,
          width,
          height,
        );

        // 保存为PNG
        final framePath = path.join(
          framesDir.path,
          'frame_${frameIndex.toString().padLeft(6, '0')}.png',
        );
        final pngBytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File(framePath).writeAsBytes(
          pngBytes!.buffer.asUint8List(),
        );

        // 更新进度
        final progress = 0.1 + (frameIndex / totalFrames) * 0.7;
        final percentage = ((frameIndex / totalFrames) * 100).toInt();
        onProgress?.call(progress, '渲染帧 ($percentage%)...');
      }

      onProgress?.call(0.8, '合成视频...');

      // 5. 使用FFmpeg合成视频
      final framePattern = path.join(framesDir.path, 'frame_%06d.png');

      // 构建FFmpeg命令
      String command;
      if (audioVideoPath.isNotEmpty && File(audioVideoPath).existsSync()) {
        // 有音频/视频源，合并
        command = '-r $fps -i "$framePattern" -i "$audioVideoPath" '
            '-c:v libx264 -preset medium -crf 23 '
            '-c:a aac -b:a 128k '
            '-shortest -pix_fmt yuv420p '
            '-y "$outputPath"';
      } else {
        // 无音频，仅视频
        command = '-r $fps -i "$framePattern" '
            '-c:v libx264 -preset medium -crf 23 '
            '-pix_fmt yuv420p '
            '-y "$outputPath"';
      }

      if (kDebugMode) {
        print('FFmpeg命令: ffmpeg $command');
      }

      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        throw Exception('FFmpeg合成视频失败: $output');
      }

      onProgress?.call(0.95, '清理临时文件...');

      // 6. 清理临时文件
      await framesDir.delete(recursive: true);

      onProgress?.call(1.0, '导出完成！');

      return outputPath;
    } catch (e) {
      if (kDebugMode) {
        print('视频导出失败: $e');
      }
      rethrow;
    }
  }

  /// 计算项目时长（毫秒）
  static int _calculateDuration(DanceGroup group) {
    if (group.formations.isEmpty) return 10000;

    int maxTimestamp = 0;
    for (final formation in group.formations) {
      if (formation.timestamp > maxTimestamp) {
        maxTimestamp = formation.timestamp;
      }
    }

    // 最后一个关键帧后再加3秒
    return maxTimestamp + 3000;
  }

  /// 获取指定时间点的队形（支持插值）
  static Formation _getFormationAtTime(
    DanceGroup group,
    int timestamp,
    bool enableInterpolation,
  ) {
    final formations = group.formations;
    formations.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // 找到前后关键帧
    Formation? before;
    Formation? after;

    for (final formation in formations) {
      if (formation.timestamp <= timestamp) {
        before = formation;
      }
      if (formation.timestamp >= timestamp && after == null) {
        after = formation;
      }
    }

    // 精确匹配
    if (before != null && before.timestamp == timestamp) {
      return before;
    }

    // 插值
    if (enableInterpolation && before != null && after != null) {
      final interpolatedDancers = InterpolationService.interpolateFormation(
        before,
        after,
        timestamp,
        easing: 'easeInOut',
      );
      return Formation(
        id: before.id,
        name: before.name,
        timestamp: timestamp,
        holdDuration: before.holdDuration,
        duration: before.duration,
        dancers: interpolatedDancers,
        notes: before.notes,
      );
    }

    // 返回最近的关键帧
    return before ?? after ?? formations.first;
  }

  /// 渲染队形为图像
  static Future<ui.Image> _renderFormationToImage(
    Formation formation,
    double stageWidth,
    double stageDepth,
    int width,
    int height,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // 背景
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = const Color(0xFF1E1E1E),
    );

    // 计算缩放比例
    final scale = _calculateScale(stageWidth, stageDepth, width, height);
    final offsetX = width / 2.0;
    final offsetY = height / 2.0;

    // 绘制网格
    _drawGrid(canvas, stageWidth, stageDepth, scale, offsetX, offsetY);

    // 绘制舞者
    for (final dancer in formation.dancers) {
      final screenX = offsetX + dancer.x * scale;
      final screenY = offsetY - dancer.y * scale; // Y轴翻转

      // 舞者圆点
      canvas.drawCircle(
        Offset(screenX, screenY),
        12.0,
        Paint()..color = Color(dancer.color),
      );

      // 边框
      canvas.drawCircle(
        Offset(screenX, screenY),
        12.0,
        Paint()
          ..color = const Color(0xFFFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );

      // 舞者名称
      final textPainter = TextPainter(
        text: TextSpan(
          text: dancer.name,
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(screenX - textPainter.width / 2, screenY + 16),
      );
    }

    final picture = recorder.endRecording();
    return await picture.toImage(width, height);
  }

  /// 计算缩放比例
  static double _calculateScale(
    double stageWidth,
    double stageDepth,
    int canvasWidth,
    int canvasHeight,
  ) {
    const margin = 40.0;
    final availableWidth = canvasWidth - 2 * margin;
    final availableHeight = canvasHeight - 2 * margin;

    final scaleX = availableWidth / stageWidth;
    final scaleY = availableHeight / stageDepth;

    return scaleX < scaleY ? scaleX : scaleY;
  }

  /// 绘制网格
  static void _drawGrid(
    Canvas canvas,
    double stageWidth,
    double stageDepth,
    double scale,
    double offsetX,
    double offsetY,
  ) {
    final gridPaint = Paint()
      ..color = const Color(0xFF333333)
      ..strokeWidth = 1.0;

    // 垂直线
    for (double x = -stageWidth / 2; x <= stageWidth / 2; x += 0.5) {
      final screenX = offsetX + x * scale;
      canvas.drawLine(
        Offset(screenX, offsetY - stageDepth / 2 * scale),
        Offset(screenX, offsetY + stageDepth / 2 * scale),
        gridPaint,
      );
    }

    // 水平线
    for (double y = -stageDepth / 2; y <= stageDepth / 2; y += 0.5) {
      final screenY = offsetY - y * scale;
      canvas.drawLine(
        Offset(offsetX - stageWidth / 2 * scale, screenY),
        Offset(offsetX + stageWidth / 2 * scale, screenY),
        gridPaint,
      );
    }

    // 边界
    final boundaryPaint = Paint()
      ..color = const Color(0xFF555555)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(offsetX, offsetY),
        width: stageWidth * scale,
        height: stageDepth * scale,
      ),
      boundaryPaint,
    );
  }
}
