import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock_provider.g.dart';

typedef Clock = DateTime Function();

/// The current time, injectable so tests and screenshots are deterministic.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => DateTime.now;
