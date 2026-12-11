// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the list and every change to read state.
///
/// Rules:
/// * Opening a notice and "Mark all read" are optimistic: the UI changes at
///   once and the save runs behind it.
/// * A failed save rolls back only the notices that save touched.
/// * A save already in flight is never sent twice (double-tap guard).
/// * Pull to refresh keeps the optimistic value of pending notices, so a
///   refresh that lands mid-save cannot flip them back to unread.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the list and every change to read state.
///
/// Rules:
/// * Opening a notice and "Mark all read" are optimistic: the UI changes at
///   once and the save runs behind it.
/// * A failed save rolls back only the notices that save touched.
/// * A save already in flight is never sent twice (double-tap guard).
/// * Pull to refresh keeps the optimistic value of pending notices, so a
///   refresh that lands mid-save cannot flip them back to unread.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// Owns the list and every change to read state.
  ///
  /// Rules:
  /// * Opening a notice and "Mark all read" are optimistic: the UI changes at
  ///   once and the save runs behind it.
  /// * A failed save rolls back only the notices that save touched.
  /// * A save already in flight is never sent twice (double-tap guard).
  /// * Pull to refresh keeps the optimistic value of pending notices, so a
  ///   refresh that lands mid-save cannot flip them back to unread.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'506ba21499f535df89ee1d65098361d09622932d';

/// Owns the list and every change to read state.
///
/// Rules:
/// * Opening a notice and "Mark all read" are optimistic: the UI changes at
///   once and the save runs behind it.
/// * A failed save rolls back only the notices that save touched.
/// * A save already in flight is never sent twice (double-tap guard).
/// * Pull to refresh keeps the optimistic value of pending notices, so a
///   refresh that lands mid-save cannot flip them back to unread.

abstract class _$NoticesController extends $AsyncNotifier<NoticesState> {
  FutureOr<NoticesState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesState>, NoticesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesState>, NoticesState>,
              AsyncValue<NoticesState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
