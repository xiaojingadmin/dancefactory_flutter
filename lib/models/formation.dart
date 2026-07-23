import 'package:json_annotation/json_annotation.dart';
import 'dancer.dart';

part 'formation.g.dart';

/// 队形数据模型
///
/// 时间轴结构（前红后绿）：
/// [前一帧绿色区结束] --[红色区 duration]--> [K @ timestamp] --[绿色区 holdDuration]--> [绿色区结束]
@JsonSerializable()
class Formation {
  final String id;
  String name;
  List<Dancer> dancers;

  /// 音乐时间戳(毫秒) - 关键帧时间点（红绿分界点）
  int timestamp;

  /// 后面的绿色区长度(毫秒) - 从timestamp开始的保持时间
  int holdDuration;

  /// 前面的红色区长度(毫秒) - 从前一帧绿色区结束到timestamp的过渡时间
  int duration;

  String notes;

  Formation({
    required this.id,
    required this.name,
    required this.timestamp,
    this.holdDuration = 4000,
    this.duration = 0,
    List<Dancer>? dancers,
    this.notes = '',
  }) : dancers = dancers ?? [];

  factory Formation.fromJson(Map<String, dynamic> json) => _$FormationFromJson(json);
  Map<String, dynamic> toJson() => _$FormationToJson(this);

  Formation copy() {
    return Formation(
      id: id,
      name: name,
      timestamp: timestamp,
      holdDuration: holdDuration,
      duration: duration,
      dancers: dancers.map((d) => d.copy()).toList(),
      notes: notes,
    );
  }
}
