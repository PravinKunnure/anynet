class RetryPolicy {
  final int maxRetries;
  final Duration baseDelay;

  const RetryPolicy({
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 400),
  });

  Duration delayForAttempt(int attempt) {
    return baseDelay * (1 << attempt);
  }
}
