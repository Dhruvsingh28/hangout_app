enum HangoutError {
  full,
  alreadyJoined,
  notJoined,
  alreadyStarted,
  hostCannotLeave,
  notFound,
}

/// A join/leave that the rules don't allow. [message] is safe to show as is.
class HangoutException implements Exception {
  final HangoutError error;

  const HangoutException(this.error);

  String get message => switch (error) {
    HangoutError.full => 'This hangout is full.',
    HangoutError.alreadyJoined => "You're already in.",
    HangoutError.notJoined => "You haven't joined this one.",
    HangoutError.alreadyStarted => 'This hangout has already started.',
    HangoutError.hostCannotLeave => "You're hosting this one.",
    HangoutError.notFound => 'This hangout is no longer available.',
  };

  @override
  String toString() => 'HangoutException(${error.name})';
}
