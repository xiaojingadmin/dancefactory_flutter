// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dancer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Dancer _$DancerFromJson(Map<String, dynamic> json) => Dancer(
      id: json['id'] as String,
      name: json['name'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      color: (json['color'] as num).toInt(),
      z: (json['z'] as num?)?.toDouble() ?? 0.5,
      customStylePath: json['customStylePath'] as String?,
      rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
      scale: (json['scale'] as num?)?.toDouble() ?? 1.0,
      groupId: json['groupId'] as String?,
    );

Map<String, dynamic> _$DancerToJson(Dancer instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'x': instance.x,
      'y': instance.y,
      'z': instance.z,
      'color': instance.color,
      'customStylePath': instance.customStylePath,
      'rotation': instance.rotation,
      'scale': instance.scale,
      'groupId': instance.groupId,
    };
