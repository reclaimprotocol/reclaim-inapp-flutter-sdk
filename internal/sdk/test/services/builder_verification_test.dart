import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logging/logging.dart' show Level;
import 'package:reclaim_inapp_sdk/overrides.dart';
import 'package:reclaim_inapp_sdk/reclaim_inapp_sdk.dart';
import 'package:reclaim_inapp_sdk/src/logging/event_type.dart';
import 'package:reclaim_inapp_sdk/src/logging/logging.dart' show logging;
import 'package:reclaim_inapp_sdk/src/repository/feature_flags.dart';
import 'package:reclaim_inapp_sdk/src/services/source/source.dart' show cachedInAppSdkVersion;

const responseSessionId = '0192cc40-5ac0-7d90-8f2a-9b3c4d5e6f7a';
const responseOrganizationId = '0192cc40-5ac0-7d90-8f2a-9b3c4d5e6f7b';
const responseProviderId = '0192cc40-5ac0-7d90-8f2a-9b3c4d5e6f7c';
const responseVerificationClientId = '550e8400-e29b-41d4-a716-446655440000';

void main() {
  tearDown(ReclaimOverride.clearAll);

  test('keeps cancellation distinct in Builder terminal results', () {
    expect(builderFailureStatus(const ReclaimVerificationCancelledException('cancelled')), 'cancelled');
  });

  test('falls back to production Builder when no override is configured', () {
    final client = BuilderVerificationClient.fromConfiguredOverride();

    expect(client.baseUrl.toString(), 'https://build.reclaimprotocol.org');
    expect(client.vcId, ReclaimBuilderVerificationOverride.inAppSdkVerificationClientId);
  });

  test('Builder sessions suppress legacy lifecycle and log callbacks until completion', () async {
    var updateCount = 0;
    var logCount = 0;
    ReclaimOverride.set(
      ReclaimSessionOverride.sessionUpdates(
        updateSession: (_, _, _) async {
          updateCount++;
          return true;
        },
        logRecord: ({required appId, required providerId, required sessionId, required logType, metadata}) {
          logCount++;
        },
      ),
    );
    addTearDown(() => unregisterBuilderSession('builder-session'));

    registerBuilderSession('builder-session');
    await ReclaimSession.updateSession('builder-session', SessionStatus.USER_STARTED_VERIFICATION);
    await ReclaimSession.sendLogs(
      appId: 'builder',
      providerId: 'provider',
      sessionId: 'builder-session',
      logType: LogEventType.PROOF_GENERATED,
    );
    await ReclaimSession.sendErrorCallback(sessionId: 'builder-session', error: const {});

    expect(updateCount, 0);
    expect(logCount, 0);

    unregisterBuilderSession('builder-session');
    await ReclaimSession.updateSession('builder-session', SessionStatus.USER_STARTED_VERIFICATION);
    await ReclaimSession.sendLogs(
      appId: 'legacy',
      providerId: 'provider',
      sessionId: 'builder-session',
      logType: LogEventType.PROOF_GENERATED,
    );

    expect(updateCount, 1);
    expect(logCount, 1);
  });

  test('creates a direct Builder client from the Builder override', () async {
    late http.Request request;
    ReclaimOverride.set(
      ReclaimBuilderVerificationOverride(
        baseUrl: 'https://bridge.example.test/',
        verificationClientId: responseVerificationClientId,
        httpClient: MockClient((value) async {
          request = value;
          return successfulBridgeResponse(value);
        }),
      ),
    );

    final client = BuilderVerificationClient.fromConfiguredOverride();
    await client.getBootstrap(responseSessionId);

    expect(request.url.path, '/verifications/sessions/$responseSessionId/bootstrap');
    expect(request.url.host, 'bridge.example.test');
    expect(request.headers['x-reclaim-vc-id'], responseVerificationClientId);
  });

  test('rejects the legacy API as a Builder transport', () {
    expect(
      () => BuilderVerificationClient(baseUrl: 'https://api.reclaimprotocol.org', vcId: responseVerificationClientId),
      throwsArgumentError,
    );
  });

  test('uses direct Builder endpoints and the registered client id for every call', () async {
    final requests = <http.Request>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test/',
      vcId: '550e8400-e29b-41d4-a716-446655440000',
      httpClient: MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/attestor-auth')) {
          return http.Response(base64.encode(utf8.encode(json.encode({'data': {}, 'signature': null}))), 200);
        }
        return successfulBridgeResponse(request);
      }),
    );

    await client.getBootstrap(responseSessionId);
    await client.patchClaimant(
      sessionId: responseSessionId,
      details: {'claimantClientId': responseVerificationClientId},
    );
    await client.reportEvent(sessionId: responseSessionId, event: BuilderVerificationEvent.verificationClientReady);
    await client.getAttestorAuthentication(responseSessionId);
    await client.submitResult(sessionId: responseSessionId, status: 'success', results: const []);

    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'GET /verifications/sessions/$responseSessionId/bootstrap',
      'PATCH /verifications/sessions/$responseSessionId/claimant',
      'POST /verifications/sessions/$responseSessionId/events',
      'POST /verifications/sessions/$responseSessionId/attestor-auth',
      'POST /verifications/sessions/$responseSessionId/results',
    ]);
    expect(
      requests.every((request) => request.headers['x-reclaim-vc-id'] == '550e8400-e29b-41d4-a716-446655440000'),
      isTrue,
    );
  });

  test('omits Builder attestor auth when Builder returns an empty response', () async {
    for (final response in [http.Response('', 200), http.Response('', 204)]) {
      final client = BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: responseVerificationClientId,
        httpClient: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/verifications/sessions/$responseSessionId/attestor-auth');
          return response;
        }),
      );

      expect(await client.getAttestorAuthentication(responseSessionId), isNull);
    }
  });

  test('decodes the legacy attestor auth token returned by Builder', () async {
    final token = base64.encode(
      utf8.encode(
        json.encode({
          'data': {
            'id': responseSessionId,
            'hostWhitelist': ['example.test'],
            'expiresAtS': 1770000000,
          },
          'signature': {'type': 'uint8array', 'value': 'c2lnbmF0dXJl'},
        }),
      ),
    );
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((_) async => http.Response(token, 200)),
    );

    final authorization = await client.getAttestorAuthentication(responseSessionId);

    expect(authorization, isNotNull);
    expect(authorization?.data['id'], responseSessionId);
    expect(authorization?.data['hostWhitelist'], ['example.test']);
    expect(authorization?.signature?.type, 'uint8array');
    expect(authorization?.signature?.value, 'c2lnbmF0dXJl');
  });

  test('typed lifecycle events use canonical wire values', () async {
    late http.Request request;
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: '550e8400-e29b-41d4-a716-446655440000',
      httpClient: MockClient((value) async {
        request = value;
        return successfulBridgeResponse(value);
      }),
    );

    await client.reportCanonicalEvent(
      sessionId: 'session-1',
      event: BuilderVerificationEvent.verificationResultSubmitting,
    );

    expect(json.decode(request.body)['event'], 'verification_result_submitting');
  });

  test('best-effort event delivery does not throw on Builder failure', () async {
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: '550e8400-e29b-41d4-a716-446655440000',
      httpClient: MockClient((_) async => http.Response('unavailable', 503)),
    );

    expect(
      await client.reportCanonicalEventBestEffort(
        sessionId: 'session-1',
        event: BuilderVerificationEvent.verificationClientReady,
      ),
      isFalse,
    );
  });

  test('unknown events are never sent by the mobile reporter', () async {
    var requestCount = 0;
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: '550e8400-e29b-41d4-a716-446655440000',
      httpClient: MockClient((_) async {
        requestCount++;
        return http.Response('{}', 200);
      }),
    );

    expect(
      await client.reportCanonicalEventBestEffort(
        sessionId: 'session-1',
        event: BuilderVerificationEvent.unknownDefaultOpenApi,
      ),
      isFalse,
    );
    expect(requestCount, 0);
  });

  test('only the non-terminal submitting event precedes Builder result storage', () async {
    final requests = <http.Request>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: '550e8400-e29b-41d4-a716-446655440000',
      httpClient: MockClient((request) async {
        requests.add(request);
        return successfulBridgeResponse(request);
      }),
    );

    await client.reportCanonicalEvent(
      sessionId: 'session-1',
      event: BuilderVerificationEvent.verificationResultSubmitting,
    );
    await client.submitResult(sessionId: 'session-1', status: 'success', results: const []);

    expect(requests.map((request) => request.url.path), [
      '/verifications/sessions/session-1/events',
      '/verifications/sessions/session-1/results',
    ]);
    expect(json.decode(requests.first.body)['event'], 'verification_result_submitting');
  });

  test('derives expected-vs-completed counts on the submitting event for a full result', () async {
    final requests = <http.Request>[];
    final session = BuilderVerificationSession(
      client: BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: responseVerificationClientId,
        httpClient: MockClient((request) async {
          requests.add(request);
          return successfulBridgeResponse(request);
        }),
      ),
      sessionId: 'multi-provider-session',
      session: const {},
      // Two Providers, three expected requests between them.
      recipes: const [
        {
          'providerId': 'provider-1',
          'requests': [
            {'url': 'https://example.test/a'},
            {'url': 'https://example.test/b'},
          ],
        },
        {
          'providerId': 'provider-2',
          'requests': [
            {'url': 'https://example.test/c'},
          ],
        },
      ],
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );

    await session.submitResult(
      status: 'success',
      results: [
        _providerResultWithProofs(providerId: 'provider-1', resolvedVersion: '1.0.0', proofCount: 2),
        _providerResultWithProofs(providerId: 'provider-2', resolvedVersion: '1.0.0', proofCount: 1),
      ],
    );

    final submittingEvent = requests
        .map((request) => json.decode(request.body) as Map<String, dynamic>)
        .firstWhere((event) => event['event'] == 'verification_result_submitting');
    expect(submittingEvent['eventData'], {
      'expectedProviderCount': 2,
      'completedProviderCount': 2,
      'expectedRequestCount': 3,
      'completedRequestCount': 3,
      'completedProofCount': 3,
      'attempt': 1,
    });
  });

  test('marks a PARTIAL result: completed counts trail expected counts', () async {
    final requests = <http.Request>[];
    final session = BuilderVerificationSession(
      client: BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: responseVerificationClientId,
        httpClient: MockClient((request) async {
          requests.add(request);
          return successfulBridgeResponse(request);
        }),
      ),
      sessionId: 'partial-result-session',
      session: const {},
      // Same two-Provider, three-request plan as the full-result case above.
      recipes: const [
        {
          'providerId': 'provider-1',
          'requests': [
            {'url': 'https://example.test/a'},
            {'url': 'https://example.test/b'},
          ],
        },
        {
          'providerId': 'provider-2',
          'requests': [
            {'url': 'https://example.test/c'},
          ],
        },
      ],
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );

    // Only the first Provider produced a result; the second never completed.
    // This asymmetry between expected and completed counts is what a PARTIAL
    // submission looks like — the whole reason these fields exist.
    await session.submitResult(
      status: 'error',
      results: [_providerResultWithProofs(providerId: 'provider-1', resolvedVersion: '1.0.0', proofCount: 2)],
      problem: const {'reasonCode': 'PROOF_ENGINE_ERROR'},
    );

    final submittingEvent = requests
        .map((request) => json.decode(request.body) as Map<String, dynamic>)
        .firstWhere((event) => event['event'] == 'verification_result_submitting');
    expect(submittingEvent['eventData'], {
      'expectedProviderCount': 2,
      'completedProviderCount': 1,
      'expectedRequestCount': 3,
      'completedRequestCount': 2,
      'completedProofCount': 2,
      'attempt': 1,
    });
  });

  test('omits expected/completed counts from the submission-failed event', () async {
    final requests = <http.Request>[];
    final session = BuilderVerificationSession(
      client: BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: responseVerificationClientId,
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/results')) return http.Response('unavailable', 503);
          return successfulBridgeResponse(request);
        }),
      ),
      sessionId: 'submission-failure-session',
      session: const {},
      recipes: const [
        {
          'providerId': 'provider-1',
          'requests': [
            {'url': 'https://example.test/a'},
          ],
        },
      ],
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );

    await expectLater(
      session.submitResult(
        status: 'success',
        results: [_providerResultWithProofs(providerId: 'provider-1', resolvedVersion: '1.0.0', proofCount: 1)],
      ),
      throwsA(isA<BuilderVerificationException>()),
    );

    final failureEvent = requests
        .map((request) => json.decode(request.body) as Map<String, dynamic>)
        .firstWhere((event) => event['event'] == 'verification_result_submission_failed');
    expect(failureEvent['eventData'].keys, containsAll(['attempt', 'retryable', 'problem']));
    expect(failureEvent['eventData'], isNot(contains('expectedProviderCount')));
    expect(failureEvent['eventData'], isNot(contains('completedProviderCount')));
    expect(failureEvent['eventData'], isNot(contains('expectedRequestCount')));
    expect(failureEvent['eventData'], isNot(contains('completedRequestCount')));
    expect(failureEvent['eventData'], isNot(contains('completedProofCount')));
  });

  test('a provider rule governs only that provider\'s turn', () async {
    // The session-wide answer and the override must not bleed into each
    // other: legacy called the flag service once per provider, and a rule
    // aimed at one provider never decided another's value.
    final repository = FeatureFlagRepository();
    repository.registerBuilderRuntimeConfig(
      'multi-provider-session',
      {'IS_SINGLE_RECLAIM_REQUEST': false},
      providerValues: {
        'provider-b': {'IS_SINGLE_RECLAIM_REQUEST': true},
      },
    );
    addTearDown(() => repository.clearBuilderRuntimeConfig('multi-provider-session'));

    const targeted = SessionIdentity(appId: 'builder', providerId: 'provider-b', sessionId: 'multi-provider-session');
    const other = SessionIdentity(appId: 'builder', providerId: 'provider-a', sessionId: 'multi-provider-session');

    expect(await repository.getFeatureFlag(targeted, FeatureFlag.isSingleClaimRequest), isTrue);
    expect(
      await repository.getFeatureFlag(other, FeatureFlag.isSingleClaimRequest),
      isFalse,
      reason: 'the untargeted provider keeps the session-wide answer',
    );
  });

  test('keeps bootstrap flags when the runtime config refresh fails', () async {
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/runtime-config')) {
          return http.Response('unavailable', 503);
        }
        return successfulBridgeResponse(
          request,
          runtimeConfig: {
            'schemaVersion': 1,
            'revision': 1,
            'resolvedAt': '2026-08-27T00:00:00.000Z',
            'values': {'IS_SINGLE_RECLAIM_REQUEST': true},
            'evaluations': {
              'IS_SINGLE_RECLAIM_REQUEST': {'flagVersion': 1, 'source': 'DEFAULT'},
            },
          },
        );
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'runtime-config-refresh-failure',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);
    const identity = SessionIdentity(
      appId: 'builder',
      providerId: 'provider',
      sessionId: 'runtime-config-refresh-failure',
    );

    expect(await FeatureFlagRepository().getFeatureFlag(identity, FeatureFlag.isSingleClaimRequest), isTrue);
  });

  test('clears Builder runtime flags only after durable result storage', () async {
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        return successfulBridgeResponse(
          request,
          runtimeConfig: {
            'schemaVersion': 1,
            'revision': 1,
            'resolvedAt': '2026-08-27T00:00:00.000Z',
            'values': {'IS_SINGLE_RECLAIM_REQUEST': true},
            'evaluations': {
              'IS_SINGLE_RECLAIM_REQUEST': {'flagVersion': 1, 'source': 'DEFAULT'},
            },
          },
        );
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'builder-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    const identity = SessionIdentity(appId: 'builder', providerId: 'provider', sessionId: 'builder-session');

    expect(await FeatureFlagRepository().getFeatureFlag(identity, FeatureFlag.isSingleClaimRequest), isTrue);
    expect(FeatureFlagRepository().hasBuilderRuntimeConfig(session.sessionId), isTrue);

    await session.submitResult(status: 'success', results: const []);

    expect(FeatureFlagRepository().hasBuilderRuntimeConfig(session.sessionId), isFalse);
  });

  test('retries an identical terminal result without releasing Builder isolation', () async {
    var resultAttempts = 0;
    final resultBodies = <String>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/results')) {
          resultBodies.add(request.body);
          resultAttempts++;
          return resultAttempts == 1 ? http.Response('unavailable', 503) : http.Response('{"deliveries":0}', 202);
        }
        return successfulBridgeResponse(request);
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'retry-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );

    await session.submitResultWithRetry(
      status: 'error',
      results: const [],
      problem: const {'reasonCode': 'RETRY_TEST'},
      retryDelay: Duration.zero,
    );

    expect(resultAttempts, 2);
    expect(resultBodies, [resultBodies.first, resultBodies.first]);
    expect(isBuilderSession(session.sessionId), isFalse);
  });

  test('retries a terminal result after a dropped connection, not after a 400', () async {
    for (final (failure, expectedAttempts) in [
      (() => throw http.ClientException('Connection reset by peer'), 2),
      (() => http.Response('bad request', 400), 1),
    ]) {
      var resultAttempts = 0;
      final client = BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: responseVerificationClientId,
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/results')) {
            resultAttempts++;
            return resultAttempts == 1 ? failure() : http.Response('{"deliveries":0}', 202);
          }
          return successfulBridgeResponse(request);
        }),
      );
      final session = await BuilderVerificationSession.load(
        client: client,
        sessionId: 'transport-session-$expectedAttempts',
        claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
      );

      final submission = session.submitResultWithRetry(status: 'success', results: const [], retryDelay: Duration.zero);
      if (expectedAttempts == 1) {
        await expectLater(submission, throwsA(isA<BuilderVerificationException>()));
        session.dispose();
      } else {
        await submission;
      }
      expect(resultAttempts, expectedAttempts);
    }
  });

  test('encodes the session id into every Builder path', () async {
    final urls = <Uri>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        urls.add(request.url);
        return successfulBridgeResponse(request);
      }),
    );
    const sessionId = 'a/b?c#d';
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: sessionId,
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    await session.submitResult(status: 'success', results: const []);

    expect(urls, isNotEmpty);
    for (final url in urls) {
      expect(url.pathSegments.take(3), ['verifications', 'sessions', sessionId]);
      expect(url.query, isEmpty);
      expect(url.fragment, isEmpty);
    }
  });

  test('keeps Builder transport isolation while an expired session is executing', () async {
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        return successfulBridgeResponse(
          request,
          session: builderSessionResponse(
            expiresAt: DateTime.now().subtract(const Duration(seconds: 1)).toIso8601String(),
          ),
        );
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'expired-active-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);

    session.beginExecution();
    await Future<void>.delayed(Duration.zero);

    expect(isBuilderSession(session.sessionId), isTrue);
    session.endExecution();
  });

  test('keeps Builder transport isolation while an expired result submission is pending', () async {
    final resultGate = Completer<void>();
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/results')) {
          await resultGate.future;
          return http.Response('{"deliveries":0}', 202);
        }
        return successfulBridgeResponse(
          request,
          session: builderSessionResponse(
            expiresAt: DateTime.now().subtract(const Duration(seconds: 1)).toIso8601String(),
          ),
        );
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'expired-result-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);

    final result = session.submitResultWithRetry(status: 'success', results: const []);
    await Future<void>.delayed(Duration.zero);

    expect(isBuilderSession(session.sessionId), isTrue);

    resultGate.complete();
    await result;

    expect(isBuilderSession(session.sessionId), isFalse);
  });

  test('keeps diagnostic mode scoped to the Builder session', () async {
    final initialLevel = logging.level;
    addTearDown(() => logging.level = initialLevel);
    logging.level = Level.WARNING;
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async => successfulBridgeResponse(request)),
    );

    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'diagnostic-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
      diagnosticMode: true,
    );
    addTearDown(session.dispose);

    expect(session.diagnosticMode, isTrue);
    expect(logging.level, Level.WARNING);
  });

  test('keeps Builder state for a failed result retry and clears it when abandoned', () async {
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/results')) return http.Response('unavailable', 503);
        return successfulBridgeResponse(
          request,
          runtimeConfig: {
            'schemaVersion': 1,
            'revision': 1,
            'resolvedAt': '2026-08-27T00:00:00.000Z',
            'values': {'IS_SINGLE_RECLAIM_REQUEST': true},
            'evaluations': {
              'IS_SINGLE_RECLAIM_REQUEST': {'flagVersion': 1, 'source': 'DEFAULT'},
            },
          },
        );
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'abandoned-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);

    await expectLater(
      session.submitResult(status: 'success', results: const []),
      throwsA(isA<BuilderVerificationException>()),
    );
    expect(FeatureFlagRepository().hasBuilderRuntimeConfig(session.sessionId), isTrue);
    expect(isBuilderSession(session.sessionId), isTrue);

    session.dispose();

    expect(FeatureFlagRepository().hasBuilderRuntimeConfig(session.sessionId), isFalse);
    expect(isBuilderSession(session.sessionId), isFalse);
  });

  test('reports submitting and submission-failed events around a failed submission', () async {
    final events = <Map<String, dynamic>>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/events')) {
          events.add(json.decode(request.body) as Map<String, dynamic>);
        }
        if (request.url.path.endsWith('/results')) return http.Response('unavailable', 503);
        return successfulBridgeResponse(request);
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'submission-failed-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);
    events.clear();

    await expectLater(
      session.submitResult(status: 'success', results: const []),
      throwsA(isA<BuilderVerificationException>()),
    );

    expect(events.map((event) => event['event']), [
      'verification_result_submitting',
      'verification_result_submission_failed',
    ]);
    expect(events[0]['eventData'], {
      'expectedProviderCount': 1,
      'completedProviderCount': 0,
      'expectedRequestCount': 0,
      'completedRequestCount': 0,
      'completedProofCount': 0,
      'attempt': 1,
    });
    expect(events[1]['eventData']['attempt'], 1);
    expect(events[1]['eventData']['retryable'], isTrue);
    expect(events[1]['eventData']['problem']['reasonCode'], 'DELIVERY_FAILED');
  });

  test('reports the real attempt number for each retried submission', () async {
    final events = <Map<String, dynamic>>[];
    var resultAttempts = 0;
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/events')) {
          events.add(json.decode(request.body) as Map<String, dynamic>);
        }
        if (request.url.path.endsWith('/results')) {
          resultAttempts++;
          return resultAttempts == 1 ? http.Response('unavailable', 503) : http.Response('{"deliveries":0}', 202);
        }
        return successfulBridgeResponse(request);
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'retry-attempt-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);
    events.clear();

    await session.submitResultWithRetry(status: 'success', results: const [], retryDelay: Duration.zero);

    final submittingAttempts = [
      for (final event in events)
        if (event['event'] == 'verification_result_submitting') event['eventData']['attempt'],
    ];
    final failedAttempts = [
      for (final event in events)
        if (event['event'] == 'verification_result_submission_failed') event['eventData']['attempt'],
    ];
    expect(submittingAttempts, [1, 2]);
    expect(failedAttempts, [1]);
  });

  test('loads bootstrap before reporting startup lifecycle events', () async {
    final requests = <http.Request>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: '550e8400-e29b-41d4-a716-446655440000',
      httpClient: MockClient((request) async {
        requests.add(request);
        return successfulBridgeResponse(
          request,
          session: builderSessionResponse(
            context: {
              'accountId': '123',
              'reclaimSessionId': 'session-1',
              'attestationNonce': 'abc123',
              'attestationNonceData': {
                'applicationId': '0x1234567890123456789012345678901234567890',
                'sessionId': 'session-1',
                'timestamp': '1774346557104',
                'attestationVersion': 'v3',
              },
            },
            theme: {
              'id': '0192cc40-5ac0-7d90-8f2a-9b3c4d5e6f71',
              'orgId': responseOrganizationId,
              'label': 'Example theme',
              'preferredLocale': 'hi-IN',
              'termsAndConditionLink': 'https://example.test/terms',
              'privacyPolicyLink': 'https://example.test/privacy',
              'status': 'ACTIVE',
              'createMetadata': {'doneAt': '2026-08-27T00:00:00.000Z'},
              'updateMetadata': {'doneAt': '2026-08-27T00:00:00.000Z'},
            },
          ),
        );
      }),
    );

    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'session-1',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );

    expect(session.context['accountId'], '123');
    expect(session.appInfo?.appName, 'Example organization');
    expect(session.appInfo?.appImage, 'https://example.test/org.png');
    expect(session.appInfo?.theme?.preferredLocale, 'hi-IN');
    expect(session.appInfo?.theme?.termsAndConditionLink, 'https://example.test/terms');
    expect(session.appInfo?.theme?.privacyPolicyLink, 'https://example.test/privacy');
    expect(session.applicationId, '0x1234567890123456789012345678901234567890');
    expect(jsonDecode(session.contextString), session.context);
    expect((jsonDecode(session.contextString) as Map)['attestationNonceData'], {
      'applicationId': '0x1234567890123456789012345678901234567890',
      'sessionId': 'session-1',
      'timestamp': '1774346557104',
      'attestationVersion': 'v3',
    });
    expect(session.recipes, hasLength(1));
    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'GET /verifications/sessions/session-1/bootstrap',
      'POST /verifications/sessions/session-1/events',
      'PATCH /verifications/sessions/session-1/claimant',
      // Resolved after the claimant patch: Builder derives the operating
      // system from the claimant details.
      'POST /verifications/sessions/session-1/runtime-config',
      'POST /verifications/sessions/session-1/events',
    ]);
  });

  test('continues Builder load when optional claimant telemetry fails', () async {
    final requests = <http.Request>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: '550e8400-e29b-41d4-a716-446655440000',
      httpClient: MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/claimant')) {
          return http.Response('unavailable', 503);
        }
        return successfulBridgeResponse(request);
      }),
    );

    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'claimant-patch-failure',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);

    expect(session.recipes, hasLength(1));
    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'GET /verifications/sessions/claimant-patch-failure/bootstrap',
      'POST /verifications/sessions/claimant-patch-failure/events',
      'PATCH /verifications/sessions/claimant-patch-failure/claimant',
      'POST /verifications/sessions/claimant-patch-failure/events',
      'POST /verifications/sessions/claimant-patch-failure/runtime-config',
      'POST /verifications/sessions/claimant-patch-failure/events',
    ]);
    final events = [
      for (final request in requests.where((request) => request.url.path.endsWith('/events')))
        json.decode(request.body) as Map<String, dynamic>,
    ];
    expect(events.map((event) => event['event']), [
      'verification_client_opened',
      'verification_client_warning',
      'verification_client_ready',
    ]);
    expect(events[1]['eventData'], {'warningCode': 'TELEMETRY_DEGRADED', 'detail': 'CLAIMANT_PATCH_FAILED'});
  });

  group('resolveBuilderAssetUrl', () {
    final base = Uri.parse('https://build.reclaimprotocol.org');

    test('resolves a Builder-hosted image path against the Builder origin', () {
      expect(
        resolveBuilderAssetUrl('/images/a50a599d-9c5c-4b78-9b96-550742fae568', base),
        'https://build.reclaimprotocol.org/images/a50a599d-9c5c-4b78-9b96-550742fae568',
      );
    });

    test('keeps absolute URLs unchanged', () {
      expect(resolveBuilderAssetUrl('https://cdn.example.com/logo.png', base), 'https://cdn.example.com/logo.png');
    });
  });

  group('logicalViewportSize', () {
    test('uses the MediaQuery size once the view is laid out', () {
      expect(
        logicalViewportSize(
          mediaQuerySize: const Size(430, 932),
          physicalSize: const Size(1290, 2796),
          devicePixelRatio: 3,
        ),
        const Size(430, 932),
      );
    });

    test('falls back to the physical size before the first layout', () {
      // An add-to-app host on an iPhone 15 Pro Max reported a 0x0 viewport.
      expect(
        logicalViewportSize(mediaQuerySize: Size.zero, physicalSize: const Size(1290, 2796), devicePixelRatio: 3),
        const Size(430, 932),
      );
    });

    test('is unknown rather than zero when nothing is laid out', () {
      expect(logicalViewportSize(mediaQuerySize: Size.zero, physicalSize: Size.zero, devicePixelRatio: 3), isNull);
      expect(logicalViewportSize(), isNull);
    });
  });

  group('runtime config and client version', () {
    const claimantId = '550e8400-e29b-41d4-a716-446655440001';

    test('resolves runtime config after the claimant patch', () async {
      final requests = <http.Request>[];
      final client = BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: responseVerificationClientId,
        httpClient: MockClient((request) async {
          requests.add(request);
          if (request.url.path.endsWith('/runtime-config')) {
            return http.Response(
              json.encode({
                ...emptyRuntimeConfig(),
                'values': {'IS_SINGLE_RECLAIM_REQUEST': true},
              }),
              200,
            );
          }
          return successfulBridgeResponse(
            request,
            runtimeConfig: {
              ...emptyRuntimeConfig(),
              'values': {'IS_SINGLE_RECLAIM_REQUEST': false},
            },
          );
        }),
      );

      final session = await BuilderVerificationSession.load(
        client: client,
        sessionId: 'refresh-after-patch',
        claimantClientId: claimantId,
        clientVersion: '9.9.9',
      );
      addTearDown(session.dispose);

      final paths = [for (final request in requests) request.url.path];
      final claimantIndex = paths.indexWhere((path) => path.endsWith('/claimant'));
      final runtimeIndex = paths.indexWhere((path) => path.endsWith('/runtime-config'));
      final readyIndex = requests.indexWhere(
        (request) =>
            request.url.path.endsWith('/events') &&
            (json.decode(request.body) as Map)['event'] == 'verification_client_ready',
      );
      expect(claimantIndex, lessThan(runtimeIndex));
      expect(runtimeIndex, lessThan(readyIndex));
      expect(
        await FeatureFlagRepository().getFeatureFlag(
          const SessionIdentity(appId: 'builder', providerId: 'provider', sessionId: 'refresh-after-patch'),
          FeatureFlag.isSingleClaimRequest,
        ),
        isTrue,
      );
      expect(json.decode(requests[runtimeIndex].body), {'claimantClientId': claimantId, 'clientVersion': '9.9.9'});
    });

    Future<Map<String, dynamic>> runtimeConfigBody(String sessionId, {String? clientVersion}) async {
      late http.Request runtimeRequest;
      final client = BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: responseVerificationClientId,
        httpClient: MockClient((request) async {
          if (request.url.path.endsWith('/runtime-config')) runtimeRequest = request;
          return successfulBridgeResponse(request);
        }),
      );
      final session = await BuilderVerificationSession.load(
        client: client,
        sessionId: sessionId,
        claimantClientId: claimantId,
        clientVersion: clientVersion,
      );
      addTearDown(session.dispose);
      return json.decode(runtimeRequest.body) as Map<String, dynamic>;
    }

    test('defaults clientVersion to the SDK version', () async {
      cachedInAppSdkVersion = '0.43.0';
      addTearDown(() => cachedInAppSdkVersion = null);

      expect(await runtimeConfigBody('default-version'), {'claimantClientId': claimantId, 'clientVersion': '0.43.0'});
    });

    test('omits an out-of-range clientVersion', () async {
      cachedInAppSdkVersion = '0.43.0';
      addTearDown(() => cachedInAppSdkVersion = null);

      expect(await runtimeConfigBody('empty-version', clientVersion: ''), {'claimantClientId': claimantId});
      expect(await runtimeConfigBody('long-version', clientVersion: 'x' * 65), {'claimantClientId': claimantId});
    });
  });

  test('preserves open claimant device fields', () async {
    late http.Request patch;
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.method == 'PATCH') patch = request;
        return successfulBridgeResponse(request);
      }),
    );
    const device = {
      'id': 'device-1',
      'category': 'mobile',
      'manufacturer': 'Google',
      'model': 'Pixel 9',
      'architectures': ['arm64-v8a'],
      'bitness': '64',
    };
    const operatingSystem = {'name': 'Android', 'version': '15'};

    await client.patchClaimant(
      sessionId: 'device-session',
      details: {
        'claimantClientId': '550e8400-e29b-41d4-a716-446655440001',
        'device': device,
        'operatingSystem': operatingSystem,
      },
    );

    final body = json.decode(patch.body) as Map<String, dynamic>;
    expect(body['device'], device);
    expect(body['operatingSystem'], operatingSystem);
  });

  test('submits problem reasonCode and retryable', () async {
    late http.Request results;
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/results')) results = request;
        return successfulBridgeResponse(request);
      }),
    );
    const problem = {
      'type': 'https://build.reclaimprotocol.org/problems/proof-engine-error',
      'title': 'Proof generation failed',
      'reasonCode': 'PROOF_ENGINE_ERROR',
      'retryable': true,
    };

    await client.submitResult(sessionId: 'problem-session', status: 'error', results: const [], problem: problem);

    expect((json.decode(results.body) as Map<String, dynamic>)['problem'], problem);
  });

  test('defaults a missing witness claimAttestation type to embedded-attestor', () async {
    late http.Request results;
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        if (request.url.path.endsWith('/results')) results = request;
        return successfulBridgeResponse(request);
      }),
    );
    final result = json.decode(
      json.encode(_providerResultWithProofs(providerId: 'provider-1', resolvedVersion: '1.0.0', proofCount: 1)),
    ) as Map<String, dynamic>;
    final request = (result['requests'] as List).single as Map<String, dynamic>;
    final witness = ((request['proof'] as Map<String, dynamic>)['witnesses'] as List).single as Map<String, dynamic>;
    (witness['claimAttestation'] as Map<String, dynamic>).remove('type');

    await client.submitResult(sessionId: 'legacy-session', status: 'success', results: [result]);

    final body = json.decode(results.body) as Map<String, dynamic>;
    final sentRequest = ((body['results'] as List).single as Map<String, dynamic>)['requests'] as List;
    final sentWitness =
        (((sentRequest.single as Map<String, dynamic>)['proof'] as Map<String, dynamic>)['witnesses'] as List).single
            as Map<String, dynamic>;
    expect((sentWitness['claimAttestation'] as Map<String, dynamic>)['type'], 'embedded-attestor');
    // The caller's data is not mutated.
    expect((witness['claimAttestation'] as Map<String, dynamic>).containsKey('type'), isFalse);
  });

  test('never retries a 422 invalid-proof result', () async {
    var resultCalls = 0;
    final requests = <http.Request>[];
    final client = BuilderVerificationClient(
      baseUrl: 'https://bridge.example.test',
      vcId: responseVerificationClientId,
      httpClient: MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/results')) {
          resultCalls++;
          return http.Response(
            json.encode({
              'type': 'about:blank',
              'title': 'Unprocessable Entity',
              'status': 422,
              'detail': 'The submitted proof failed Builder verification: x',
              'reason': 'invalid-proof',
              'event': 'verification_error',
              'sessionId': responseSessionId,
            }),
            422,
          );
        }
        return successfulBridgeResponse(request);
      }),
    );
    final session = await BuilderVerificationSession.load(
      client: client,
      sessionId: 'invalid-proof-session',
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );
    addTearDown(session.dispose);

    await expectLater(
      session.submitResultWithRetry(status: 'success', results: const [], maxAttempts: 3, retryDelay: Duration.zero),
      throwsA(isA<BuilderVerificationException>().having((e) => e.statusCode, 'statusCode', 422)),
    );

    expect(resultCalls, 1);
    final failed = requests
        .where((request) => request.url.path.endsWith('/events'))
        .map((request) => json.decode(request.body) as Map<String, dynamic>)
        .firstWhere((event) => event['event'] == 'verification_result_submission_failed');
    expect(failed['eventData']['retryable'], isFalse);
    expect(failed['eventData']['problem']['reasonCode'], 'INVALID_PROOF');
    expect(failed['eventData']['problem']['retryable'], isFalse);
  });

  test('builderProblem treats a plain 4xx body as terminal', () {
    expect(builderProblem(const BuilderVerificationException(400, 'plain'))['retryable'], isFalse);
  });

  test('uses Builder context as an unprefixed template fallback', () {
    final session = BuilderVerificationSession(
      client: BuilderVerificationClient(
        baseUrl: 'https://bridge.example.test',
        vcId: '550e8400-e29b-41d4-a716-446655440000',
        httpClient: MockClient((_) async => http.Response('{}', 200)),
      ),
      sessionId: 'session-1',
      session: {
        'context': {
          'accountId': 'context-account',
          'merchantId': 'context-merchant',
          'sharedId': 'context-shared',
          'redactionId': 'context-redaction',
          'headerToken': 'context-header-token',
          'amount': 42,
          'approved': true,
          'details': {'nested': 'value'},
          'reclaimSessionId': 'builder-session',
          'attestationNonce': 'tee-only',
        },
      },
      recipes: const [],
      claimantClientId: '550e8400-e29b-41d4-a716-446655440001',
    );

    final recipe = {
      'providerId': 'provider',
      'initialUrl': 'https://example.test/{{context_accountId}}/{{reclaimSessionId}}/{{attestationNonce}}',
      'scriptParamValues': {'accountId': '', 'amount': ''},
      'requests': [
        {
          'url': 'https://example.test/{{amount}}/{{context_merchantId}}',
          'responseMatches': [
            {'value': '{{context.approved}}'},
            {'value': '{{sharedId}}/{{context.sharedId}}'},
          ],
          'responseRedactions': [
            {'regex': '{{context_redactionId}}'},
          ],
          'headers': {
            'authorization': 'Bearer {{context.headerToken}}/{{accountId}}/{{sharedId}}/{{missing}}',
            'x-amount': '{{amount}}',
          },
        },
      ],
    };

    final parameters = session.templateParameters(recipe: recipe);

    expect(parameters['accountId'], '');
    expect(parameters['amount'], '');
    // `{{context_accountId}}` is referenced, so that spelling is supplied and
    // the unreferenced `context.` one is not.
    expect(parameters['context_accountId'], 'context-account');
    expect(parameters.containsKey('context.accountId'), isFalse);
    // Bare `{{amount}}` is referenced, but scriptParamValues already set it,
    // so the context value does not override it — and no `context.` spelling
    // is added.
    expect(parameters.containsKey('context.amount'), isFalse);
    expect(parameters.containsKey('merchantId'), isFalse);
    expect(parameters['context_merchantId'], 'context-merchant');
    // `{{context_merchantId}}` is what the recipe uses; the `context.`
    // spelling is unreferenced and stays out of the signed parameters.
    expect(parameters.containsKey('context.merchantId'), isFalse);
    expect(parameters.containsKey('approved'), isFalse);
    expect(parameters['context.approved'], 'true');
    expect(parameters.containsKey('sharedId'), isFalse);
    expect(parameters['context.sharedId'], 'context-shared');
    expect(parameters['context_redactionId'], 'context-redaction');
    expect(parameters.containsKey('details'), isFalse);
    expect(parameters.containsKey('context.details'), isFalse);
    // Session plumbing the recipe never names: it reaches the attestor through
    // the signed claim context, not through parameters.
    expect(parameters.containsKey('reclaimSessionId'), isFalse);
    expect(parameters.containsKey('context.reclaimSessionId'), isFalse);
    expect(parameters.containsKey('attestationNonce'), isFalse);
    expect(parameters.containsKey('context.attestationNonce'), isFalse);

    final provider = BuilderRecipeAdapter.toHttpProvider(recipe, templateParameters: parameters);

    expect(provider.requestData.single.headers, {
      'authorization': 'Bearer context-header-token//{{sharedId}}/{{missing}}',
      'x-amount': '',
    });
  });

  test('normalises a mobile proof for Builder without dropping legacy fields', () {
    final proof = CreateClaimOutput(
      identifier: 'proof-id',
      claimData: const ProviderClaimData(
        provider: 'provider',
        parameters: '{"email":"person@example.test"}',
        owner: 'owner',
        timestampS: 1,
        context: '{"extractedParameters":{"email":"person@example.test"}}',
        identifier: 'claim-id',
        epoch: 1,
      ),
      signatures: const ['signature'],
      witnesses: [
        WitnessData(
          id: 'witness',
          url: 'https://witness.example.test',
          claimAttestation: const VerificationCredentials(
            type: embeddedAttestorType,
            attestorAddress: 'attestor',
            claimSignature: 'claim-signature',
          ),
        ),
      ],
      taskId: 7,
      publicData: const {'display': 'value'},
      providerRequest: DataProviderRequest(
        url: 'https://provider.example.test/api',
        method: RequestMethodType.POST,
        responseMatches: const [],
        responseRedactions: const [],
        credentials: WebCredentialsType.INCLUDE,
      ),
    );

    final result = BuilderProofResultAdapter.providerResult(
      providerId: 'provider',
      resolvedVersion: '1.0.0',
      proofs: [proof],
    );
    final request =
        (json.decode(json.encode(result)) as Map<String, dynamic>)['requests'].single as Map<String, dynamic>;
    final bridgeProof = request['proof'] as Map<String, dynamic>;

    expect(bridgeProof['identifier'], 'proof-id');
    expect(bridgeProof['claimData'], isA<Map<String, dynamic>>());
    expect(bridgeProof['signatures'], ['signature']);
    expect(bridgeProof['witnesses'], isA<List<dynamic>>());
    expect(bridgeProof['extractedParameterValues'], {'email': 'person@example.test'});
    expect(bridgeProof['publicData'], {'display': 'value'});
    expect(bridgeProof['taskId'], 7);
    expect((bridgeProof['witnesses'] as List).single['claimAttestation']['claim_signature'], 'claim-signature');
    expect(bridgeProof.containsKey('providerRequest'), isFalse);
  });

  test('builds a proof the Builder request models can read directly', () {
    // The test above round-trips through json.encode/decode before asserting,
    // which the submission path does NOT: it hands this map straight to
    // SubmitVerificationClientResultRequest.fromJson. That parser reads nested
    // values as maps, so a Dart object left in place throws a null check with
    // the proof already generated — and witnesses would be dropped silently.
    final proof = CreateClaimOutput(
      identifier: 'proof-id',
      claimData: const ProviderClaimData(
        provider: 'provider',
        parameters: '{}',
        owner: 'owner',
        timestampS: 1,
        context: '{"extractedParameters":{"email":"person@example.test"}}',
        identifier: 'claim-id',
        epoch: 1,
      ),
      signatures: const ['signature'],
      witnesses: [
        WitnessData(
          id: 'witness',
          url: 'https://witness.example.test',
          claimAttestation: const VerificationCredentials(
            type: embeddedAttestorType,
            attestorAddress: 'attestor',
            claimSignature: 'claim-signature',
          ),
        ),
      ],
      publicData: null,
    );

    final result = BuilderProofResultAdapter.providerResult(
      providerId: 'provider',
      resolvedVersion: '1.0.0',
      proofs: [proof],
    );

    // No encode/decode here — read it exactly as the submission path does.
    final request = (result['requests'] as List).single as Map<String, dynamic>;
    final bridgeProof = request['proof'] as Map<String, dynamic>;

    expect(bridgeProof['claimData'], isA<Map<String, dynamic>>());
    expect(bridgeProof['witnesses'], isA<List<dynamic>>());
    expect((bridgeProof['witnesses'] as List).single, isA<Map<String, dynamic>>());
    expect((bridgeProof['witnesses'] as List), isNotEmpty);
  });
}

/// Builds a Builder provider result with [proofCount] minimal-but-valid
/// proofs, in the exact shape `submitResult` hands to the generated bridge
/// models — anything less (e.g. a bare `{'url': ...}` map) fails the bridge
/// model's own required-field assertions before this test's counts are ever
/// exercised.
Map<String, dynamic> _providerResultWithProofs({
  required String providerId,
  required String resolvedVersion,
  required int proofCount,
}) {
  final proofs = [
    for (var i = 0; i < proofCount; i++)
      CreateClaimOutput(
        identifier: 'claim-$providerId-$i',
        claimData: ProviderClaimData(
          provider: providerId,
          parameters: '{}',
          owner: 'owner',
          timestampS: 1,
          context: '{}',
          identifier: 'claim-$providerId-$i',
          epoch: 1,
        ),
        signatures: const ['signature'],
        witnesses: [
          WitnessData(
            id: 'witness',
            url: 'https://witness.example.test',
            claimAttestation: const VerificationCredentials(
              type: embeddedAttestorType,
              attestorAddress: 'attestor',
              claimSignature: 'claim-signature',
            ),
          ),
        ],
        publicData: null,
      ),
  ];
  return BuilderProofResultAdapter.providerResult(
    providerId: providerId,
    resolvedVersion: resolvedVersion,
    proofs: proofs,
  );
}

http.Response successfulBridgeResponse(
  http.Request request, {
  Map<String, dynamic>? session,
  Map<String, dynamic>? runtimeConfig,
}) {
  final path = request.url.path;
  if (path.endsWith('/bootstrap')) {
    return http.Response(
      json.encode({
        'session': session ?? builderSessionResponse(),
        'recipes': [builderRecipeResponse()],
        'runtimeConfig': ?runtimeConfig,
      }),
      200,
    );
  }
  if (path.endsWith('/runtime-config')) {
    return http.Response(json.encode(runtimeConfig ?? emptyRuntimeConfig()), 200);
  }
  if (path.endsWith('/claimant')) {
    return http.Response(json.encode(session ?? builderSessionResponse()), 200);
  }
  if (path.endsWith('/events')) {
    final body = json.decode(request.body);
    return http.Response(json.encode(builderEventResponse(body['event'] as String)), 200);
  }
  if (path.endsWith('/results')) {
    return http.Response(json.encode({'deliveries': 0}), 202);
  }
  throw StateError('Unexpected bridge request: ${request.method} $path');
}

Map<String, dynamic> emptyRuntimeConfig() => {
  'schemaVersion': 1,
  'revision': 0,
  'resolvedAt': '2026-01-01T00:00:00.000Z',
  'values': <String, dynamic>{},
  'evaluations': <String, dynamic>{},
};

Map<String, dynamic> builderSessionResponse({
  Map<String, dynamic> context = const {},
  Map<String, dynamic>? theme,
  Map<String, dynamic>? runtimeConfig,
  String? expiresAt,
}) => {
  'id': responseSessionId,
  'orgId': responseOrganizationId,
  'application': {
    'id': responseOrganizationId,
    'name': 'Example organization',
    'logoUrl': 'https://example.test/org.png',
  },
  'providers': [
    {'providerId': responseProviderId, 'resolvedVersion': '1.0.0'},
  ],
  'context': context,
  'runtimeConfig': ?runtimeConfig,
  if (theme != null) 'themeId': theme['id'],
  'theme': ?theme,
  'status': 'pending',
  'verificationClientId': responseVerificationClientId,
  'verificationClientIssuer': 'https://verify.example.test',
  'verificationClientJwksUrl': 'https://verify.example.test/.well-known/jwks.json',
  'verificationClientUrl': 'https://verify.example.test',
  'verificationUrl': 'https://verify.example.test/?sessionId=$responseSessionId&api=2',
  'createdAt': '2026-08-27T00:00:00.000Z',
  'expiresAt': expiresAt ?? '2999-08-27T01:00:00.000Z',
  'mode': 'SANDBOX',
};

Map<String, dynamic> builderRecipeResponse() => {
  'providerId': responseProviderId,
  'provider': {'id': responseProviderId, 'name': 'Example provider'},
  'resolvedVersion': '1.0.0',
  'initialUrl': 'https://example.test',
  'preferAiAgent': false,
  'requests': <Object>[],
};

Map<String, dynamic> builderEventResponse(String event) => {
  'id': 1,
  'sessionId': responseSessionId,
  'event': event,
  'organizationId': responseOrganizationId,
  'verificationClientId': responseVerificationClientId,
  'occurredAt': '2026-08-27T00:00:00.000Z',
  'receivedAt': '2026-08-27T00:00:00.000Z',
  'createdAt': '2026-08-27T00:00:00.000Z',
};
