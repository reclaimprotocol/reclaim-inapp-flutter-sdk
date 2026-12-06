import 'dart:async';

import 'builder_verification.dart';

/// One host-owned Builder verification attempt for a single session id.
///
/// Obtained from [BuilderVerificationRuns.begin]. The owner must call [finish]
/// when the attempt ends (in a `finally`), and should stop quietly, without
/// reporting failure or redirecting, when [superseded] is true: a newer session
/// replaced it and the claimant is no longer in this flow.
class BuilderVerificationRun {
  BuilderVerificationRun._(this.sessionId);

  /// Builder session id of this attempt.
  final String sessionId;

  final _finished = Completer<void>();
  var _superseded = false;

  /// Whether a newer session replaced this attempt.
  bool get superseded => _superseded;

  /// Whether [finish] was called.
  bool get isFinished => _finished.isCompleted;

  /// Completes when the attempt has ended.
  Future<void> get finished => _finished.future;

  /// Marks the attempt as ended and releases its session state.
  ///
  /// Always disposes: a session whose result was not stored (or that was
  /// abandoned) must not stay registered after the claimant leaves it.
  void finish([BuilderVerificationSession? session]) {
    session?.dispose();
    if (!_finished.isCompleted) _finished.complete();
    if (identical(BuilderVerificationRuns._active, this)) {
      BuilderVerificationRuns._active = null;
    }
  }
}

/// Makes sure a new Builder session id always starts fresh.
///
/// Only one Builder attempt exists at a time. Starting another session id
/// cancels the pending verification UI, waits for the old attempt to unwind,
/// and drops every earlier session's local state (pending, failed or
/// completed). A repeated delivery of the session that is already running is
/// refused instead of restarting it.
class BuilderVerificationRuns {
  BuilderVerificationRuns._();

  static BuilderVerificationRun? _active;
  static final _seen = <String>{};
  static const _unwindTimeout = Duration(seconds: 10);

  /// The attempt currently in progress, if any.
  static BuilderVerificationRun? get active => _active;

  /// Whether [sessionId] was already handled in this process.
  ///
  /// Used to ignore a stale copy of a link (e.g. one left on the clipboard).
  static bool hasSeen(String sessionId) => _seen.contains(sessionId);

  /// Starts a fresh attempt for [sessionId], or returns null when that same
  /// session is already running.
  ///
  /// [cancelPending] closes any verification UI that is open (typically
  /// `ReclaimVerification.cancelPendingVerifications`). The returned run may
  /// itself already be [BuilderVerificationRun.superseded] if yet another link
  /// arrived while this one was tearing down; callers must check.
  static Future<BuilderVerificationRun?> begin(String sessionId, {Future<void> Function()? cancelPending}) async {
    final previous = _active;
    if (previous != null && !previous.isFinished && previous.sessionId == sessionId) {
      return null;
    }
    final run = BuilderVerificationRun._(sessionId);
    _active = run;
    _seen.add(sessionId);
    previous?._superseded = true;
    try {
      await cancelPending?.call();
      if (previous != null) {
        await previous.finished.timeout(_unwindTimeout, onTimeout: () {});
      }
    } catch (_) {
      // A failed cancel must not keep the new session from starting; the state
      // reset below still runs.
    }
    if (identical(_active, run)) BuilderVerificationSession.disposeAll();
    return run;
  }

  /// Clears all tracking. For tests.
  static void resetForTesting() {
    _active = null;
    _seen.clear();
  }
}
