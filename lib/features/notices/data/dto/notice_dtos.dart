import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_dtos.freezed.dart';
part 'notice_dtos.g.dart';

/// Wire shapes of the mock API, exactly as the brief's table describes them.
/// Field names are snake_case on the wire (see build.yaml).

@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,

    /// Either a full ISO-8601 date-time or, as in the brief's sample data,
    /// only a time of day ("09:45:00"). See `parsePublishedAt`.
    required String publishedAt,
    required bool isRead,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);
}

/// `GET /notices` and `GET /notices?filter=unread`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    required String serverTime,

    /// A missing list is treated as "no notices" (that is how the empty
    /// state is triggered by commenting the mock response out).
    @Default(<NoticeDto>[]) List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}

/// `POST /notices/{id}/read`.
@freezed
abstract class MarkReadResponseDto with _$MarkReadResponseDto {
  const factory MarkReadResponseDto({
    required String id,
    required bool isRead,
  }) = _MarkReadResponseDto;

  factory MarkReadResponseDto.fromJson(Map<String, dynamic> json) =>
      _$MarkReadResponseDtoFromJson(json);
}

/// `POST /notices/read-all`.
@freezed
abstract class ReadAllResponseDto with _$ReadAllResponseDto {
  const factory ReadAllResponseDto({required int updated}) =
      _ReadAllResponseDto;

  factory ReadAllResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadAllResponseDtoFromJson(json);
}
