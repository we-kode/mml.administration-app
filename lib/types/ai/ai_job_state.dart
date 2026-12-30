/// States of AI jobs, by which the list of jobs is filtered.
abstract final class AiJobState {
  /// The job waits for its first attempt.
  static const int waiting = 0;

  /// The job is running.
  static const int running = 1;

  /// An attempt failed and the job is tried again.
  static const int retrying = 2;

  /// The job failed finally.
  static const int failed = 3;

  /// All states.
  static const List<int> all = [waiting, running, retrying, failed];
}
