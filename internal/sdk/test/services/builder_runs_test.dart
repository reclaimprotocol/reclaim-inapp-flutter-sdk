import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:reclaim_inapp_sdk/reclaim_inapp_sdk.dart';
import 'package:reclaim_inapp_sdk/src/repository/feature_flags.dart';

import 'builder_verification_test.dart' show successfulBridgeResponse;

void main() {
  setUp(BuilderVerificationRuns.resetForTesting);
  tearDown(() {
    BuilderVerificationSession.disposeAll();
    BuilderVerificationRuns.resetForTesting();
  });

  final client = BuilderVerificationClient(
    baseUrl: 'https://bridge.example.test',
    vcId: '550e8400-e29b-41d4-a716-446655440000',
    httpClient: MockClient((request) async => successfulBridgeResponse(request)),
  );

  Future<BuilderVerificationSession> load(String id) =>
      BuilderVerificationSession.load(client: client, sessionId: id, claimantClientId: 'claimant');

  test('a new session id supersedes a pending one and clears its state', () async {
    var cancelled = 0;
    final first = (await BuilderVerificationRuns.begin('session-a', cancelPending: () async => cancelled++))!;
    await load('session-a'); // pending: registered, never submitted
    expect(isBuilderSession('session-a'), isTrue);

    var secondStarted = false;
    final secondFuture = BuilderVerificationRuns.begin('session-b', cancelPending: () async => cancelled++).then((r) {
      secondStarted = true;
      return r;
    });
    await Future<void>.delayed(Duration.zero);
    expect(first.superseded, isTrue);
    // Waits for the old attempt to unwind before tearing it down.
    expect(secondStarted, isFalse);

    first.finish();
    final second = (await secondFuture)!;

    expect(cancelled, 2);
    expect(second.superseded, isFalse);
    expect(isBuilderSession('session-a'), isFalse);
    expect(FeatureFlagRepository().hasBuilderRuntimeConfig('session-a'), isFalse);
    expect(BuilderVerificationRuns.active, same(second));
  });

  test('a new session id clears a finished session whose state was left behind', () async {
    final first = (await BuilderVerificationRuns.begin('session-a'))!;
    await load('session-a');
    first.finish(); // attempt over, but nothing disposed the session
    expect(isBuilderSession('session-a'), isTrue);

    await BuilderVerificationRuns.begin('session-b');

    expect(isBuilderSession('session-a'), isFalse);
    expect(FeatureFlagRepository().hasBuilderRuntimeConfig('session-a'), isFalse);
  });

  test('finish disposes the session it is given', () async {
    final run = (await BuilderVerificationRuns.begin('session-a'))!;
    final session = await load('session-a');

    run.finish(session);

    expect(isBuilderSession('session-a'), isFalse);
    expect(BuilderVerificationRuns.active, isNull);
  });

  test('the same session id is not restarted while running, but can run again once finished', () async {
    final first = (await BuilderVerificationRuns.begin('session-a'))!;

    expect(await BuilderVerificationRuns.begin('session-a'), isNull);
    expect(first.superseded, isFalse);

    first.finish();
    expect(await BuilderVerificationRuns.begin('session-a'), isNotNull);
  });

  test('remembers handled session ids so stale links can be ignored', () async {
    expect(BuilderVerificationRuns.hasSeen('session-a'), isFalse);
    await BuilderVerificationRuns.begin('session-a');
    expect(BuilderVerificationRuns.hasSeen('session-a'), isTrue);
  });

  test('a failing cancel does not block the new session', () async {
    final run = await BuilderVerificationRuns.begin('session-a', cancelPending: () async => throw StateError('x'));
    expect(run, isNotNull);
  });
}
