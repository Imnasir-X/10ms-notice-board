/// Why a notice request failed, in words the UI can turn into friendly copy.
/// Raw exceptions never leave the data layer.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// The device has no connection.
final class NoticeOfflineFailure extends NoticeFailure {
  const NoticeOfflineFailure();
}

/// The server answered with an error, or something unexpected happened.
final class NoticeServerFailure extends NoticeFailure {
  const NoticeServerFailure([this.debugMessage]);

  /// For logs only, never shown to the student.
  final String? debugMessage;

  @override
  String toString() => 'NoticeServerFailure($debugMessage)';
}
