import 'dart:math';
import 'dart:ui' show Offset;
import '../models/dancer.dart';
import '../models/formation.dart';

/// 关键帧插值服务
class InterpolationService {
  /// 线性插值
  static double lerp(double a, double b, double t) {
    return a + (b - a) * t;
  }

  /// 缓动函数 - Ease In Out
  static double easeInOut(double t) {
    return t < 0.5 ? 2 * t * t : -1 + (4 - 2 * t) * t;
  }

  /// 缓动函数 - Ease In
  static double easeIn(double t) {
    return t * t;
  }

  /// 缓动函数 - Ease Out
  static double easeOut(double t) {
    return t * (2 - t);
  }

  /// 计算两个关键帧之间特定时间点的舞者位置
  ///
  /// [fromFormation] 起始关键帧
  /// [toFormation] 结束关键帧
  /// [currentTime] 当前时间（毫秒）
  /// 返回插值后的舞者列表
  static List<Dancer> interpolateFormation(
    Formation fromFormation,
    Formation toFormation,
    int currentTime, {
    double? progress,
  }) {
    // 计算时间进度（0.0 到 1.0）
    final duration = toFormation.timestamp - fromFormation.timestamp;
    if (duration <= 0) return fromFormation.dancers;

    final elapsed = currentTime - fromFormation.timestamp;
    double t = progress ?? (elapsed / duration).clamp(0.0, 1.0);

    // 对每个舞者进行插值
    final interpolatedDancers = <Dancer>[];

    final dancerCount = min(
      fromFormation.dancers.length,
      toFormation.dancers.length,
    );
    for (int i = 0; i < dancerCount; i++) {
      final fromDancer = fromFormation.dancers[i];
      final toDancer = toFormation.dancers[i];

      // 插值位置
      final interpolatedX = lerp(fromDancer.x, toDancer.x, t);
      final interpolatedY = lerp(fromDancer.y, toDancer.y, t);

      interpolatedDancers.add(Dancer(
        id: fromDancer.id,
        name: fromDancer.name,
        x: interpolatedX,
        y: interpolatedY,
        color: fromDancer.color,
      ));
    }

    return interpolatedDancers;
  }

  /// 获取指定时间点的舞者位置（带插值）
  ///
  /// [formations] 所有关键帧列表（需按时间排序）
  /// [currentTime] 当前时间（毫秒）
  /// 返回插值后的舞者列表，如果没有关键帧返回空列表
  static List<Dancer> getDancersAtTime(
    List<Formation> formations,
    int currentTime,
  ) {
    if (formations.isEmpty) return [];

    for (var index = 0; index < formations.length; index++) {
      final formation = formations[index];
      final redStart = formation.timestamp - formation.duration;
      final greenEnd = formation.timestamp + formation.holdDuration;

      // 红色区属于目标帧的前面，只在这里做线性插值。
      if (index > 0 &&
          formation.duration > 0 &&
          currentTime >= redStart &&
          currentTime < formation.timestamp) {
        final sourceFormation = formations[index - 1];
        final elapsed = currentTime - redStart;
        final progress = (elapsed / formation.duration).clamp(0.0, 1.0);
        return interpolateFormation(
          sourceFormation,
          formation,
          currentTime,
          progress: progress,
        );
      }

      // 绿色区完全静止，直接返回当前帧。
      if (currentTime >= formation.timestamp && currentTime < greenEnd) {
        return formation.dancers;
      }
    }

    // 空白区或最后一帧之后保持最后一帧。
    return formations.last.dancers;
  }

  /// 计算舞者在两个关键帧之间的运动路径
  ///
  /// [fromFormation] 起始关键帧
  /// [toFormation] 结束关键帧
  /// [dancerId] 舞者ID
  /// [steps] 路径采样点数量
  /// 返回路径点列表
  static List<Offset> getMotionPath(
    Formation fromFormation,
    Formation toFormation,
    String dancerId, {
    int steps = 20,
  }) {
    final fromDancer =
        fromFormation.dancers.firstWhere((d) => d.id == dancerId);
    final toDancer = toFormation.dancers.firstWhere(
      (d) => d.id == dancerId,
      orElse: () => fromDancer,
    );

    final path = <Offset>[];
    for (int i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = lerp(fromDancer.x, toDancer.x, t);
      final y = lerp(fromDancer.y, toDancer.y, t);
      path.add(Offset(x, y));
    }

    return path;
  }

  /// 计算舞者移动距离
  static double getMovementDistance(
    Formation fromFormation,
    Formation toFormation,
    String dancerId,
  ) {
    final fromDancer =
        fromFormation.dancers.firstWhere((d) => d.id == dancerId);
    final toDancer = toFormation.dancers.firstWhere(
      (d) => d.id == dancerId,
      orElse: () => fromDancer,
    );

    final dx = toDancer.x - fromDancer.x;
    final dy = toDancer.y - fromDancer.y;

    return sqrt(dx * dx + dy * dy);
  }

  /// 检测舞者碰撞（用于路径规划）
  ///
  /// [dancers] 舞者列表
  /// [minDistance] 最小安全距离（米）
  /// 返回碰撞的舞者对列表
  static List<List<String>> detectCollisions(
    List<Dancer> dancers, {
    double minDistance = 0.5,
  }) {
    final collisions = <List<String>>[];

    for (int i = 0; i < dancers.length; i++) {
      for (int j = i + 1; j < dancers.length; j++) {
        final d1 = dancers[i];
        final d2 = dancers[j];

        final dx = d1.x - d2.x;
        final dy = d1.y - d2.y;
        final distance = sqrt(dx * dx + dy * dy);

        if (distance < minDistance) {
          collisions.add([d1.id, d2.id]);
        }
      }
    }

    return collisions;
  }
}

/// 缓动类型枚举
enum EasingType {
  linear,
  easeIn,
  easeOut,
  easeInOut,
}

extension EasingTypeExtension on EasingType {
  String get name {
    switch (this) {
      case EasingType.linear:
        return 'linear';
      case EasingType.easeIn:
        return 'easeIn';
      case EasingType.easeOut:
        return 'easeOut';
      case EasingType.easeInOut:
        return 'easeInOut';
    }
  }

  String get displayName {
    switch (this) {
      case EasingType.linear:
        return '线性';
      case EasingType.easeIn:
        return '缓入';
      case EasingType.easeOut:
        return '缓出';
      case EasingType.easeInOut:
        return '缓入缓出';
    }
  }
}
