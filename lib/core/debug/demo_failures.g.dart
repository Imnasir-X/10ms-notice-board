// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'demo_failures.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DemoFailures)
final demoFailuresProvider = DemoFailuresProvider._();

final class DemoFailuresProvider
    extends $NotifierProvider<DemoFailures, DemoFailureFlags> {
  DemoFailuresProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'demoFailuresProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$demoFailuresHash();

  @$internal
  @override
  DemoFailures create() => DemoFailures();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DemoFailureFlags value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DemoFailureFlags>(value),
    );
  }
}

String _$demoFailuresHash() => r'4a4f4f724d73a713a5958636df37c6db311e1e74';

abstract class _$DemoFailures extends $Notifier<DemoFailureFlags> {
  DemoFailureFlags build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DemoFailureFlags, DemoFailureFlags>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DemoFailureFlags, DemoFailureFlags>,
              DemoFailureFlags,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
