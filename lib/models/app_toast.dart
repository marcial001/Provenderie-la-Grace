/// The two flavours of transient feedback banner the app shows.
enum ToastKind {
  /// Confirmation of a completed action (forest green banner).
  success,

  /// A warning such as a failed or refused action (red banner).
  alert,
}

/// A transient message shown at the top of the screen.
///
/// Mirrors the wireframe's toast overlay: an icon, one line of text, a close
/// button and an automatic dismissal after a few seconds.
class ToastMessage {
  const ToastMessage({required this.text, required this.kind});

  final String text;
  final ToastKind kind;
}
