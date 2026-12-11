// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeDto _$NoticeDtoFromJson(Map<String, dynamic> json) => _NoticeDto(
  id: json['id'] as String,
  category: json['category'] as String,
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: json['published_at'] as String,
  isRead: json['is_read'] as bool,
);

Map<String, dynamic> _$NoticeDtoToJson(_NoticeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': instance.publishedAt,
      'is_read': instance.isRead,
    };

_NoticesResponseDto _$NoticesResponseDtoFromJson(Map<String, dynamic> json) =>
    _NoticesResponseDto(
      serverTime: json['server_time'] as String,
      notices:
          (json['notices'] as List<dynamic>?)
              ?.map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <NoticeDto>[],
    );

Map<String, dynamic> _$NoticesResponseDtoToJson(_NoticesResponseDto instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime,
      'notices': instance.notices.map((e) => e.toJson()).toList(),
    };

_MarkReadResponseDto _$MarkReadResponseDtoFromJson(Map<String, dynamic> json) =>
    _MarkReadResponseDto(
      id: json['id'] as String,
      isRead: json['is_read'] as bool,
    );

Map<String, dynamic> _$MarkReadResponseDtoToJson(
  _MarkReadResponseDto instance,
) => <String, dynamic>{'id': instance.id, 'is_read': instance.isRead};

_ReadAllResponseDto _$ReadAllResponseDtoFromJson(Map<String, dynamic> json) =>
    _ReadAllResponseDto(updated: (json['updated'] as num).toInt());

Map<String, dynamic> _$ReadAllResponseDtoToJson(_ReadAllResponseDto instance) =>
    <String, dynamic>{'updated': instance.updated};
