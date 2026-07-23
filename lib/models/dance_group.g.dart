// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dance_group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DanceGroup _$DanceGroupFromJson(Map<String, dynamic> json) => DanceGroup(
      id: json['id'] as String,
      name: json['name'] as String,
      stageWidth: (json['stageWidth'] as num).toDouble(),
      stageDepth: (json['stageDepth'] as num).toDouble(),
      dancerCount: (json['dancerCount'] as num?)?.toInt() ?? 0,
      formations: (json['formations'] as List<dynamic>?)
          ?.map((e) => Formation.fromJson(e as Map<String, dynamic>))
          .toList(),
      musicPath: json['musicPath'] as String?,
      referenceVideoUri: json['referenceVideoUri'] as String?,
      audioUri: json['audioUri'] as String?,
      referenceVideoPath: json['referenceVideoPath'] as String?,
      audioPath: json['audioPath'] as String?,
      thumbnailPath: json['thumbnailPath'] as String?,
      createdTime: (json['createdTime'] as num?)?.toInt(),
      modifiedTime: (json['modifiedTime'] as num?)?.toInt(),
      updateVersion: (json['updateVersion'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$DanceGroupToJson(DanceGroup instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'dancerCount': instance.dancerCount,
      'formations': instance.formations,
      'stageWidth': instance.stageWidth,
      'stageDepth': instance.stageDepth,
      'musicPath': instance.musicPath,
      'referenceVideoUri': instance.referenceVideoUri,
      'audioUri': instance.audioUri,
      'referenceVideoPath': instance.referenceVideoPath,
      'audioPath': instance.audioPath,
      'thumbnailPath': instance.thumbnailPath,
      'createdTime': instance.createdTime,
      'modifiedTime': instance.modifiedTime,
      'updateVersion': instance.updateVersion,
    };
