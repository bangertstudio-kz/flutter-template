/// Turns an error into the sentence shown to the user.
typedef FailureMessage = String Function(Object error);

/// The [FailureMessage] notifiers use unless given another: one English
/// sentence for every error.
String defaultFailureMessage(Object error) =>
    'Something went wrong. Try again.';
