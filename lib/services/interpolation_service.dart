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
  /// [easing] 缓动类型：'linear', 'easeIn', 'easeOut', 'easeInOut'
  /// 返回插值后的舞者列表
  static List<Dancer> interpolateFormation(
    Formation fromFormation,
    Formation toFormation,
    int currentTime, {
    String easing = 'easeInOut',
  }) {
    // 计算时间进度（0.0 到 1.0）
    final duration = toFormation.timestamp - fromFormation.timestamp;
    if (duration <= 0) return fromFormation.dancers;

    final elapsed = currentTime - fromFormation.timestamp;
    double t = (elapsed / duration).clamp(0.0, 1.0);

    // 应用缓动函数
    switch (easing) {
      case 'easeIn':
        t = easeIn(t);
        break;
      case 'easeOut':
        t = easeOut(t);
        break;
      case 'easeInOut':
        t = easeInOut(t);
        break;
      case 'linear':
      default:
        // 保持线性
        break;
    }

    // 对每个舞者进行插值
    final interpolatedDancers = <Dancer>[];

    for (int i = 0; i < fromFormation.dancers.length; i++) {
      final fromDancer = fromFormation.dancers[i];

      // 在目标关键帧中找到对应的舞者
      final toDancer = toFormation.dancers.firstWhere(
        (d) => d.id == fromDancer.id,
        orElse: () => fromDancer, // 如果找不到，使用起始位置
      );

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
    int currentTime, {
    String easing = 'easeInOut',
  }) {
    if (formations.isEmpty) return [];

    // 找到当前时间所在的关键帧区间
    Formation? fromFormation;
    Formation? toFormation;

    for (int i = 0; i < formations.length; i++) {
      if (formations[i].timestamp <= currentTime) {
        fromFormation = formations[i];
        // 如果有下一个关键帧，设置为目标
        if (i + 1 < formations.length) {
          toFormation = formations[i + 1];
        }
      } else {
        break;
      }
    }

    // 如果在第一个关键帧之前
    if (fromFormation == null) {
      return formations.first.dancers;
    }

    // 如果在最后一个关键帧之后，或者没有下一个关键帧
    if (toFormation == null || currentTime >= toFormation.timestamp) {
      return fromFormation.dancers;
    }

    // 在两个关键帧之间，进行插值
    return interpolateFormation(
      fromFormation,
      toFormation,
      currentTime,
      easing: easing,
    );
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
    final fromDancer = fromFormation.dancers.firstWhere((d) => d.id == dancerId);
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
    final fromDancer = fromFormation.dancers.firstWhere((d) => d.id == dancerId);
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
