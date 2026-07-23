import 'package:json_annotation/json_annotation.dart';
import 'formation.dart';

part 'dance_group.g.dart';

/// 舞团数据模型
@JsonSerializable()
class DanceGroup {
  final String id;
  String name;
  int dancerCount;
  List<Formation> formations;

  /// 舞台宽度(米)
  double stageWidth;

  /// 舞台深度(米)
  double stageDepth;

  String? musicPath;
  String? referenceVideoUri;
  String? audioUri;
  String? referenceVideoPath;
  String? audioPath;
  String? thumbnailPath;
  int createdTime;
  int modifiedTime;
  int updateVersion;

  DanceGroup({
    required this.id,
    required this.name,
    required this.stageWidth,
    required this.stageDepth,
    this.dancerCount = 0,
    List<Formation>? formations,
    this.musicPath,
    this.referenceVideoUri,
    this.audioUri,
    this.referenceVideoPath,
    this.audioPath,
    this.thumbnailPath,
    int? createdTime,
    int? modifiedTime,
    this.updateVersion = 0,
  })  : formations = formations ?? [],
        createdTime = createdTime ?? DateTime.now().millisecondsSinceEpoch,
        modifiedTime = modifiedTime ?? DateTime.now().millisecondsSinceEpoch;

  factory DanceGroup.fromJson(Map<String, dynamic> json) => _$DanceGroupFromJson(json);
  Map<String, dynamic> toJson() => _$DanceGroupToJson(this);
}
