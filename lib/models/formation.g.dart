// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'formation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Formation _$FormationFromJson(Map<String, dynamic> json) => Formation(
      id: json['id'] as String,
      name: json['name'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      holdDuration: (json['holdDuration'] as num?)?.toInt() ?? 4000,
      duration: (json['duration'] as num?)?.toInt() ?? 0,
      dancers: (json['dancers'] as List<dynamic>?)
          ?.map((e) => Dancer.fromJson(e as Map<String, dynamic>))
          .toList(),
      notes: json['notes'] as String? ?? '',
    );

Map<String, dynamic> _$FormationToJson(Formation instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'dancers': instance.dancers,
      'timestamp': instance.timestamp,
      'holdDuration': instance.holdDuration,
      'duration': instance.duration,
      'notes': instance.notes,
    };
