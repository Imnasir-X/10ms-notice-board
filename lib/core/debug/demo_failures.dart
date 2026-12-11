import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'demo_failures.g.dart';

/// The brief's "small debug switch": the next load and/or the next save
/// fails exactly once, then the switch turns itself off. There are no random
/// errors anywhere else.
typedef DemoFailureFlags = ({bool failNextLoad, bool failNextSave});

@Riverpod(keepAlive: true)
class DemoFailures extends _$DemoFailures {
  @override
  DemoFailureFlags build() => (failNextLoad: false, failNextSave: false);

  void setFailNextLoad(bool value) =>
      state = (failNextLoad: value, failNextSave: state.failNextSave);

  void setFailNextSave(bool value) =>
      state = (failNextLoad: state.failNextLoad, failNextSave: value);

  /// Returns true (and switches off) if the next load should fail.
  bool takeLoadFailure() {
    if (!state.failNextLoad) return false;
    setFailNextLoad(false);
    return true;
  }

  /// Returns true (and switches off) if the next save should fail.
  bool takeSaveFailure() {
    if (!state.failNextSave) return false;
    setFailNextSave(false);
    return true;
  }
}
