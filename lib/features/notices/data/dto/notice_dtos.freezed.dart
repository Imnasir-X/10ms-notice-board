// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NoticeDto {

 String get id; String get category; String get titleEn; String get titleBn; String get bodyEn; String get bodyBn;/// Either a full ISO-8601 date-time or, as in the brief's sample data,
/// only a time of day ("09:45:00"). See `parsePublishedAt`.
 String get publishedAt; bool get isRead;
/// Create a copy of NoticeDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeDtoCopyWith<NoticeDto> get copyWith => _$NoticeDtoCopyWithImpl<NoticeDto>(this as NoticeDto, _$identity);

  /// Serializes this NoticeDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticeDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.titleEn, _this.titleEn) || other.titleEn == _this.titleEn)&&(identical(other.titleBn, _this.titleBn) || other.titleBn == _this.titleBn)&&(identical(other.bodyEn, _this.bodyEn) || other.bodyEn == _this.bodyEn)&&(identical(other.bodyBn, _this.bodyBn) || other.bodyBn == _this.bodyBn)&&(identical(other.publishedAt, _this.publishedAt) || other.publishedAt == _this.publishedAt)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticeDto;
  return Object.hash(runtimeType,_this.id,_this.category,_this.titleEn,_this.titleBn,_this.bodyEn,_this.bodyBn,_this.publishedAt,_this.isRead);
}

@override
String toString() {
  final _this = this as NoticeDto;
  return 'NoticeDto(id: ${_this.id}, category: ${_this.category}, titleEn: ${_this.titleEn}, titleBn: ${_this.titleBn}, bodyEn: ${_this.bodyEn}, bodyBn: ${_this.bodyBn}, publishedAt: ${_this.publishedAt}, isRead: ${_this.isRead})';
}


}

/// @nodoc
abstract mixin class $NoticeDtoCopyWith<$Res>  {
  factory $NoticeDtoCopyWith(NoticeDto value, $Res Function(NoticeDto) _then) = _$NoticeDtoCopyWithImpl;
@useResult
$Res call({
 String id, String category, String titleEn, String titleBn, String bodyEn, String bodyBn, String publishedAt, bool isRead
});




}
/// @nodoc
class _$NoticeDtoCopyWithImpl<$Res>
    implements $NoticeDtoCopyWith<$Res> {
  _$NoticeDtoCopyWithImpl(this._self, this._then);

  final NoticeDto _self;
  final $Res Function(NoticeDto) _then;

/// Create a copy of NoticeDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? titleEn = null,Object? titleBn = null,Object? bodyEn = null,Object? bodyBn = null,Object? publishedAt = null,Object? isRead = null,}) {
  return _then(NoticeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,titleEn: null == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String,titleBn: null == titleBn ? _self.titleBn : titleBn // ignore: cast_nullable_to_non_nullable
as String,bodyEn: null == bodyEn ? _self.bodyEn : bodyEn // ignore: cast_nullable_to_non_nullable
as String,bodyBn: null == bodyBn ? _self.bodyBn : bodyBn // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticeDto].
extension NoticeDtoPatterns on NoticeDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticeDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticeDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticeDto value)  $default,){
final _that = this;
switch (_that) {
case _NoticeDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticeDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoticeDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String category,  String titleEn,  String titleBn,  String bodyEn,  String bodyBn,  String publishedAt,  bool isRead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticeDto() when $default != null:
return $default(_that.id,_that.category,_that.titleEn,_that.titleBn,_that.bodyEn,_that.bodyBn,_that.publishedAt,_that.isRead);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String category,  String titleEn,  String titleBn,  String bodyEn,  String bodyBn,  String publishedAt,  bool isRead)  $default,) {final _that = this;
switch (_that) {
case _NoticeDto():
return $default(_that.id,_that.category,_that.titleEn,_that.titleBn,_that.bodyEn,_that.bodyBn,_that.publishedAt,_that.isRead);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String category,  String titleEn,  String titleBn,  String bodyEn,  String bodyBn,  String publishedAt,  bool isRead)?  $default,) {final _that = this;
switch (_that) {
case _NoticeDto() when $default != null:
return $default(_that.id,_that.category,_that.titleEn,_that.titleBn,_that.bodyEn,_that.bodyBn,_that.publishedAt,_that.isRead);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticeDto implements NoticeDto {
  const _NoticeDto({required this.id, required this.category, required this.titleEn, required this.titleBn, required this.bodyEn, required this.bodyBn, required this.publishedAt, required this.isRead});
  factory _NoticeDto.fromJson(Map<String, dynamic> json) => _$NoticeDtoFromJson(json);

@override final  String id;
@override final  String category;
@override final  String titleEn;
@override final  String titleBn;
@override final  String bodyEn;
@override final  String bodyBn;
/// Either a full ISO-8601 date-time or, as in the brief's sample data,
/// only a time of day ("09:45:00"). See `parsePublishedAt`.
@override final  String publishedAt;
@override final  bool isRead;

/// Create a copy of NoticeDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticeDtoCopyWith<_NoticeDto> get copyWith => __$NoticeDtoCopyWithImpl<_NoticeDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticeDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticeDto&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.titleEn, titleEn) || other.titleEn == titleEn)&&(identical(other.titleBn, titleBn) || other.titleBn == titleBn)&&(identical(other.bodyEn, bodyEn) || other.bodyEn == bodyEn)&&(identical(other.bodyBn, bodyBn) || other.bodyBn == bodyBn)&&(identical(other.publishedAt, publishedAt) || other.publishedAt == publishedAt)&&(identical(other.isRead, isRead) || other.isRead == isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,category,titleEn,titleBn,bodyEn,bodyBn,publishedAt,isRead);
}

@override
String toString() {
    return 'NoticeDto(id: $id, category: $category, titleEn: $titleEn, titleBn: $titleBn, bodyEn: $bodyEn, bodyBn: $bodyBn, publishedAt: $publishedAt, isRead: $isRead)';
}


}

/// @nodoc
abstract mixin class _$NoticeDtoCopyWith<$Res> implements $NoticeDtoCopyWith<$Res> {
  factory _$NoticeDtoCopyWith(_NoticeDto value, $Res Function(_NoticeDto) _then) = __$NoticeDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String category, String titleEn, String titleBn, String bodyEn, String bodyBn, String publishedAt, bool isRead
});




}
/// @nodoc
class __$NoticeDtoCopyWithImpl<$Res>
    implements _$NoticeDtoCopyWith<$Res> {
  __$NoticeDtoCopyWithImpl(this._self, this._then);

  final _NoticeDto _self;
  final $Res Function(_NoticeDto) _then;

/// Create a copy of NoticeDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? titleEn = null,Object? titleBn = null,Object? bodyEn = null,Object? bodyBn = null,Object? publishedAt = null,Object? isRead = null,}) {
  return _then(_NoticeDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,titleEn: null == titleEn ? _self.titleEn : titleEn // ignore: cast_nullable_to_non_nullable
as String,titleBn: null == titleBn ? _self.titleBn : titleBn // ignore: cast_nullable_to_non_nullable
as String,bodyEn: null == bodyEn ? _self.bodyEn : bodyEn // ignore: cast_nullable_to_non_nullable
as String,bodyBn: null == bodyBn ? _self.bodyBn : bodyBn // ignore: cast_nullable_to_non_nullable
as String,publishedAt: null == publishedAt ? _self.publishedAt : publishedAt // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$NoticesResponseDto {

 String get serverTime;/// A missing list is treated as "no notices" (that is how the empty
/// state is triggered by commenting the mock response out).
 List<NoticeDto> get notices;
/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticesResponseDtoCopyWith<NoticesResponseDto> get copyWith => _$NoticesResponseDtoCopyWithImpl<NoticesResponseDto>(this as NoticesResponseDto, _$identity);

  /// Serializes this NoticesResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NoticesResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticesResponseDto&&(identical(other.serverTime, _this.serverTime) || other.serverTime == _this.serverTime)&&const DeepCollectionEquality().equals(other.notices, _this.notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NoticesResponseDto;
  return Object.hash(runtimeType,_this.serverTime,const DeepCollectionEquality().hash(_this.notices));
}

@override
String toString() {
  final _this = this as NoticesResponseDto;
  return 'NoticesResponseDto(serverTime: ${_this.serverTime}, notices: ${_this.notices})';
}


}

/// @nodoc
abstract mixin class $NoticesResponseDtoCopyWith<$Res>  {
  factory $NoticesResponseDtoCopyWith(NoticesResponseDto value, $Res Function(NoticesResponseDto) _then) = _$NoticesResponseDtoCopyWithImpl;
@useResult
$Res call({
 String serverTime, List<NoticeDto> notices
});




}
/// @nodoc
class _$NoticesResponseDtoCopyWithImpl<$Res>
    implements $NoticesResponseDtoCopyWith<$Res> {
  _$NoticesResponseDtoCopyWithImpl(this._self, this._then);

  final NoticesResponseDto _self;
  final $Res Function(NoticesResponseDto) _then;

/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(NoticesResponseDto(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as String,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoticesResponseDto].
extension NoticesResponseDtoPatterns on NoticesResponseDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoticesResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoticesResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _NoticesResponseDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoticesResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String serverTime,  List<NoticeDto> notices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String serverTime,  List<NoticeDto> notices)  $default,) {final _that = this;
switch (_that) {
case _NoticesResponseDto():
return $default(_that.serverTime,_that.notices);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String serverTime,  List<NoticeDto> notices)?  $default,) {final _that = this;
switch (_that) {
case _NoticesResponseDto() when $default != null:
return $default(_that.serverTime,_that.notices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NoticesResponseDto implements NoticesResponseDto {
  const _NoticesResponseDto({required this.serverTime,  List<NoticeDto> notices = const <NoticeDto>[]}): _notices = notices;
  factory _NoticesResponseDto.fromJson(Map<String, dynamic> json) => _$NoticesResponseDtoFromJson(json);

@override final  String serverTime;
/// A missing list is treated as "no notices" (that is how the empty
/// state is triggered by commenting the mock response out).
 final  List<NoticeDto> _notices;
/// A missing list is treated as "no notices" (that is how the empty
/// state is triggered by commenting the mock response out).
@override@JsonKey() List<NoticeDto> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}


/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoticesResponseDtoCopyWith<_NoticesResponseDto> get copyWith => __$NoticesResponseDtoCopyWithImpl<_NoticesResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NoticesResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoticesResponseDto&&(identical(other.serverTime, serverTime) || other.serverTime == serverTime)&&const DeepCollectionEquality().equals(other.notices, _notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,serverTime,const DeepCollectionEquality().hash(_notices));
}

@override
String toString() {
    return 'NoticesResponseDto(serverTime: $serverTime, notices: $notices)';
}


}

/// @nodoc
abstract mixin class _$NoticesResponseDtoCopyWith<$Res> implements $NoticesResponseDtoCopyWith<$Res> {
  factory _$NoticesResponseDtoCopyWith(_NoticesResponseDto value, $Res Function(_NoticesResponseDto) _then) = __$NoticesResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String serverTime, List<NoticeDto> notices
});




}
/// @nodoc
class __$NoticesResponseDtoCopyWithImpl<$Res>
    implements _$NoticesResponseDtoCopyWith<$Res> {
  __$NoticesResponseDtoCopyWithImpl(this._self, this._then);

  final _NoticesResponseDto _self;
  final $Res Function(_NoticesResponseDto) _then;

/// Create a copy of NoticesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverTime = null,Object? notices = null,}) {
  return _then(_NoticesResponseDto(
serverTime: null == serverTime ? _self.serverTime : serverTime // ignore: cast_nullable_to_non_nullable
as String,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<NoticeDto>,
  ));
}


}


/// @nodoc
mixin _$MarkReadResponseDto {

 String get id; bool get isRead;
/// Create a copy of MarkReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarkReadResponseDtoCopyWith<MarkReadResponseDto> get copyWith => _$MarkReadResponseDtoCopyWithImpl<MarkReadResponseDto>(this as MarkReadResponseDto, _$identity);

  /// Serializes this MarkReadResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MarkReadResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarkReadResponseDto&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.isRead, _this.isRead) || other.isRead == _this.isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MarkReadResponseDto;
  return Object.hash(runtimeType,_this.id,_this.isRead);
}

@override
String toString() {
  final _this = this as MarkReadResponseDto;
  return 'MarkReadResponseDto(id: ${_this.id}, isRead: ${_this.isRead})';
}


}

/// @nodoc
abstract mixin class $MarkReadResponseDtoCopyWith<$Res>  {
  factory $MarkReadResponseDtoCopyWith(MarkReadResponseDto value, $Res Function(MarkReadResponseDto) _then) = _$MarkReadResponseDtoCopyWithImpl;
@useResult
$Res call({
 String id, bool isRead
});




}
/// @nodoc
class _$MarkReadResponseDtoCopyWithImpl<$Res>
    implements $MarkReadResponseDtoCopyWith<$Res> {
  _$MarkReadResponseDtoCopyWithImpl(this._self, this._then);

  final MarkReadResponseDto _self;
  final $Res Function(MarkReadResponseDto) _then;

/// Create a copy of MarkReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? isRead = null,}) {
  return _then(MarkReadResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MarkReadResponseDto].
extension MarkReadResponseDtoPatterns on MarkReadResponseDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarkReadResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarkReadResponseDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarkReadResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _MarkReadResponseDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarkReadResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _MarkReadResponseDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool isRead)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarkReadResponseDto() when $default != null:
return $default(_that.id,_that.isRead);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool isRead)  $default,) {final _that = this;
switch (_that) {
case _MarkReadResponseDto():
return $default(_that.id,_that.isRead);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool isRead)?  $default,) {final _that = this;
switch (_that) {
case _MarkReadResponseDto() when $default != null:
return $default(_that.id,_that.isRead);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MarkReadResponseDto implements MarkReadResponseDto {
  const _MarkReadResponseDto({required this.id, required this.isRead});
  factory _MarkReadResponseDto.fromJson(Map<String, dynamic> json) => _$MarkReadResponseDtoFromJson(json);

@override final  String id;
@override final  bool isRead;

/// Create a copy of MarkReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarkReadResponseDtoCopyWith<_MarkReadResponseDto> get copyWith => __$MarkReadResponseDtoCopyWithImpl<_MarkReadResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MarkReadResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarkReadResponseDto&&(identical(other.id, id) || other.id == id)&&(identical(other.isRead, isRead) || other.isRead == isRead));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,isRead);
}

@override
String toString() {
    return 'MarkReadResponseDto(id: $id, isRead: $isRead)';
}


}

/// @nodoc
abstract mixin class _$MarkReadResponseDtoCopyWith<$Res> implements $MarkReadResponseDtoCopyWith<$Res> {
  factory _$MarkReadResponseDtoCopyWith(_MarkReadResponseDto value, $Res Function(_MarkReadResponseDto) _then) = __$MarkReadResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, bool isRead
});




}
/// @nodoc
class __$MarkReadResponseDtoCopyWithImpl<$Res>
    implements _$MarkReadResponseDtoCopyWith<$Res> {
  __$MarkReadResponseDtoCopyWithImpl(this._self, this._then);

  final _MarkReadResponseDto _self;
  final $Res Function(_MarkReadResponseDto) _then;

/// Create a copy of MarkReadResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? isRead = null,}) {
  return _then(_MarkReadResponseDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,isRead: null == isRead ? _self.isRead : isRead // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$ReadAllResponseDto {

 int get updated;
/// Create a copy of ReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReadAllResponseDtoCopyWith<ReadAllResponseDto> get copyWith => _$ReadAllResponseDtoCopyWithImpl<ReadAllResponseDto>(this as ReadAllResponseDto, _$identity);

  /// Serializes this ReadAllResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReadAllResponseDto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReadAllResponseDto&&(identical(other.updated, _this.updated) || other.updated == _this.updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReadAllResponseDto;
  return Object.hash(runtimeType,_this.updated);
}

@override
String toString() {
  final _this = this as ReadAllResponseDto;
  return 'ReadAllResponseDto(updated: ${_this.updated})';
}


}

/// @nodoc
abstract mixin class $ReadAllResponseDtoCopyWith<$Res>  {
  factory $ReadAllResponseDtoCopyWith(ReadAllResponseDto value, $Res Function(ReadAllResponseDto) _then) = _$ReadAllResponseDtoCopyWithImpl;
@useResult
$Res call({
 int updated
});




}
/// @nodoc
class _$ReadAllResponseDtoCopyWithImpl<$Res>
    implements $ReadAllResponseDtoCopyWith<$Res> {
  _$ReadAllResponseDtoCopyWithImpl(this._self, this._then);

  final ReadAllResponseDto _self;
  final $Res Function(ReadAllResponseDto) _then;

/// Create a copy of ReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? updated = null,}) {
  return _then(ReadAllResponseDto(
updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ReadAllResponseDto].
extension ReadAllResponseDtoPatterns on ReadAllResponseDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReadAllResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReadAllResponseDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReadAllResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ReadAllResponseDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReadAllResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReadAllResponseDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int updated)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReadAllResponseDto() when $default != null:
return $default(_that.updated);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int updated)  $default,) {final _that = this;
switch (_that) {
case _ReadAllResponseDto():
return $default(_that.updated);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int updated)?  $default,) {final _that = this;
switch (_that) {
case _ReadAllResponseDto() when $default != null:
return $default(_that.updated);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReadAllResponseDto implements ReadAllResponseDto {
  const _ReadAllResponseDto({required this.updated});
  factory _ReadAllResponseDto.fromJson(Map<String, dynamic> json) => _$ReadAllResponseDtoFromJson(json);

@override final  int updated;

/// Create a copy of ReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReadAllResponseDtoCopyWith<_ReadAllResponseDto> get copyWith => __$ReadAllResponseDtoCopyWithImpl<_ReadAllResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReadAllResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReadAllResponseDto&&(identical(other.updated, updated) || other.updated == updated));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,updated);
}

@override
String toString() {
    return 'ReadAllResponseDto(updated: $updated)';
}


}

/// @nodoc
abstract mixin class _$ReadAllResponseDtoCopyWith<$Res> implements $ReadAllResponseDtoCopyWith<$Res> {
  factory _$ReadAllResponseDtoCopyWith(_ReadAllResponseDto value, $Res Function(_ReadAllResponseDto) _then) = __$ReadAllResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 int updated
});




}
/// @nodoc
class __$ReadAllResponseDtoCopyWithImpl<$Res>
    implements _$ReadAllResponseDtoCopyWith<$Res> {
  __$ReadAllResponseDtoCopyWithImpl(this._self, this._then);

  final _ReadAllResponseDto _self;
  final $Res Function(_ReadAllResponseDto) _then;

/// Create a copy of ReadAllResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? updated = null,}) {
  return _then(_ReadAllResponseDto(
updated: null == updated ? _self.updated : updated // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
