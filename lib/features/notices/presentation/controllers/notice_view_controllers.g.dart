// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_view_controllers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NoticeFilterController)
final noticeFilterControllerProvider = NoticeFilterControllerProvider._();

final class NoticeFilterControllerProvider
    extends $NotifierProvider<NoticeFilterController, NoticeFilter> {
  NoticeFilterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeFilterControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeFilterControllerHash();

  @$internal
  @override
  NoticeFilterController create() => NoticeFilterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilter>(value),
    );
  }
}

String _$noticeFilterControllerHash() =>
    r'360026eed216cca5d993cc54283b91aabbf18e5c';

abstract class _$NoticeFilterController extends $Notifier<NoticeFilter> {
  NoticeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilter, NoticeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilter, NoticeFilter>,
              NoticeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Which notice is open in place (at most one).

@ProviderFor(ExpandedNotice)
final expandedNoticeProvider = ExpandedNoticeProvider._();

/// Which notice is open in place (at most one).
final class ExpandedNoticeProvider
    extends $NotifierProvider<ExpandedNotice, String?> {
  /// Which notice is open in place (at most one).
  ExpandedNoticeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeHash();

  @$internal
  @override
  ExpandedNotice create() => ExpandedNotice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeHash() => r'b21ef55da7c63d4799eb4ce1a4eb8705c5d135b8';

/// Which notice is open in place (at most one).

abstract class _$ExpandedNotice extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
