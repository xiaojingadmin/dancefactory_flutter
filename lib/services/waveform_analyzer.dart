import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// 音频波形数据分析器
class WaveformAnalyzer {
  /// 从音频文件提取波形数据
  ///
  /// [audioPath] 音频文件路径
  /// [samplesPerSecond] 每秒采样点数（用于可视化密度）
  /// 返回归一化的波形数据（-1.0到1.0之间）
  static Future<Float32List> extractWaveform(
    String audioPath, {
    int samplesPerSecond = 100,
  }) async {
    try {
      // 1. 使用FFmpeg提取PCM数据
      final tempDir = await getTemporaryDirectory();
      final pcmPath = path.join(
        tempDir.path,
        'waveform_${DateTime.now().millisecondsSinceEpoch}.pcm',
      );

      // FFmpeg命令：提取为单声道16位PCM，采样率44100Hz
      final command = '-i "$audioPath" -f s16le -ac 1 -ar 44100 "$pcmPath"';

      if (kDebugMode) {
        print('FFmpeg命令: ffmpeg $command');
      }

      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      if (!ReturnCode.isSuccess(returnCode)) {
        final output = await session.getOutput();
        throw Exception('FFmpeg提取PCM失败: $output');
      }

      // 2. 读取PCM数据
      final pcmFile = File(pcmPath);
      if (!await pcmFile.exists()) {
        throw Exception('PCM文件不存在: $pcmPath');
      }

      final pcmBytes = await pcmFile.readAsBytes();

      // 清理临时文件
      await pcmFile.delete();

      // 3. 将PCM字节转换为Float32样本（16位小端）
      final sampleCount = pcmBytes.length ~/ 2;
      final samples = Float32List(sampleCount);

      for (int i = 0; i < sampleCount; i++) {
        // 读取16位有符号整数（小端）
        final low = pcmBytes[i * 2];
        final high = pcmBytes[i * 2 + 1];
        final value = (high << 8) | low;

        // 转换为有符号整数
        final signed = value > 32767 ? value - 65536 : value;

        // 归一化到-1.0到1.0
        samples[i] = signed / 32768.0;
      }

      // 4. 降采样到目标密度
      final sampleRate = 44100;
      final targetSamplesPerSecond = samplesPerSecond;
      final downsampleRatio = sampleRate / targetSamplesPerSecond;
      final targetLength = (sampleCount / downsampleRatio).ceil();

      return _downsampleWithPeakDetection(samples, targetLength);
    } catch (e) {
      if (kDebugMode) {
        print('波形提取失败: $e');
      }
      rethrow;
    }
  }

  /// 带峰值检测的降采样
  static Float32List _downsampleWithPeakDetection(
    Float32List samples,
    int targetLength,
  ) {
    if (samples.length <= targetLength) {
      return samples;
    }

    final result = Float32List(targetLength);
    final ratio = samples.length / targetLength;

    for (int i = 0; i < targetLength; i++) {
      final start = (i * ratio).floor();
      final end = ((i + 1) * ratio).ceil().clamp(0, samples.length);

      // 取窗口内的最大绝对值（保持峰值可见性）
      double maxAbs = 0;
      for (int j = start; j < end; j++) {
        final abs = samples[j].abs();
        if (abs > maxAbs) {
          maxAbs = abs;
        }
      }

      // 保留符号（取第一个样本的符号）
      final sign = samples[start] >= 0 ? 1.0 : -1.0;
      result[i] = maxAbs * sign;
    }

    return result;
  }

  /// 计算RMS能量值（用于可视化音量强度）
  static List<double> calculateRMS(
    Float32List samples, {
    int windowSize = 1024,
  }) {
    final rmsValues = <double>[];

    for (int i = 0; i < samples.length; i += windowSize) {
      final end = (i + windowSize < samples.length)
          ? i + windowSize
          : samples.length;

      double sumSquares = 0;
      for (int j = i; j < end; j++) {
        sumSquares += samples[j] * samples[j];
      }

      final rms = sqrt(sumSquares / (end - i));
      rmsValues.add(rms);
    }

    return rmsValues;
  }

  /// 简化波形数据（用于减少渲染开销）
  static Float32List downsample(
    Float32List samples,
    int targetLength,
  ) {
    if (samples.length <= targetLength) {
      return samples;
    }

    final result = Float32List(targetLength);
    final ratio = samples.length / targetLength;

    for (int i = 0; i < targetLength; i++) {
      final start = (i * ratio).floor();
      final end = ((i + 1) * ratio).floor();

      // 取窗口内的最大绝对值（保持峰值）
      double maxAbs = 0;
      for (int j = start; j < end && j < samples.length; j++) {
        final abs = samples[j].abs();
        if (abs > maxAbs) {
          maxAbs = abs;
        }
      }

      result[i] = maxAbs;
    }

    return result;
  }

  /// 对数学函数sqrt的简单实现（避免导入dart:math）
  static double sqrt(double x) {
    if (x < 0) return double.nan;
    if (x == 0) return 0;

    double guess = x / 2;
    double prev = 0;

    while ((guess - prev).abs() > 0.0001) {
      prev = guess;
      guess = (guess + x / guess) / 2;
    }

    return guess;
  }
}

/// 波形数据缓存
class WaveformCache {
  static final Map<String, Float32List> _cache = {};

  static Future<Float32List?> get(String audioPath) async {
    return _cache[audioPath];
  }

  static void put(String audioPath, Float32List waveform) {
    _cache[audioPath] = waveform;
  }

  static void clear() {
    _cache.clear();
  }

  static void remove(String audioPath) {
    _cache.remove(audioPath);
  }
}
