import 'package:json_annotation/json_annotation.dart';

part 'dancer.g.dart';

/// 舞者数据模型
@JsonSerializable()
class Dancer {
  final String id;
  String name;
  double x;
  double y;
  double z;
  int color;
  String? customStylePath;
  double rotation;
  double scale;
  String? groupId;

  @JsonKey(includeFromJson: false, includeToJson: false)
  bool selected;

  Dancer({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    required this.color,
    this.z = 0.5,
    this.customStylePath,
    this.rotation = 0.0,
    this.scale = 1.0,
    this.groupId,
    this.selected = false,
  });

  factory Dancer.fromJson(Map<String, dynamic> json) => _$DancerFromJson(json);
  Map<String, dynamic> toJson() => _$DancerToJson(this);

  Dancer copyWith({
    String? id,
    String? name,
    double? x,
    double? y,
    double? z,
    int? color,
    String? customStylePath,
    double? rotation,
    double? scale,
    String? groupId,
    bool? selected,
  }) {
    return Dancer(
      id: id ?? this.id,
      name: name ?? this.name,
      x: x ?? this.x,
      y: y ?? this.y,
      z: z ?? this.z,
      color: color ?? this.color,
      customStylePath: customStylePath ?? this.customStylePath,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      groupId: groupId ?? this.groupId,
      selected: selected ?? this.selected,
    );
  }

  Dancer copy() {
    return Dancer(
      id: id,
      name: name,
      x: x,
      y: y,
      z: z,
      color: color,
      customStylePath: customStylePath,
      rotation: rotation,
      scale: scale,
      groupId: groupId,
      selected: selected,
    );
  }
}
