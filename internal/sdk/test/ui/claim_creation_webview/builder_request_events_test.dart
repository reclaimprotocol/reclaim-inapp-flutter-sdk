import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/ui/claim_creation_webview/builder_request_events.dart';

void main() {
  group('requestClaimCreatedEventData', () {
    test('a claim started by a matched request reports trigger MATCHED_REQUEST', () {
      final eventData = requestClaimCreatedEventData(
        trigger: ClaimTrigger.matchedRequest,
        proofEngine: 'ZK',
        requestId: 'req-hash-1',
        attempt: 1,
      );

      expect(eventData['trigger'], 'MATCHED_REQUEST');
      expect(eventData['proofEngine'], 'ZK');
      expect(eventData['requestId'], 'req-hash-1');
      expect(eventData['attempt'], 1);
    });

    test('a claim started by a provider script reports trigger PROVIDER_SCRIPT', () {
      final eventData = requestClaimCreatedEventData(
        trigger: ClaimTrigger.providerScript,
        proofEngine: 'TEE',
        requestId: 'req-hash-2',
        attempt: 1,
      );

      expect(eventData['trigger'], 'PROVIDER_SCRIPT');
      expect(eventData['proofEngine'], 'TEE');
      expect(eventData['requestId'], 'req-hash-2');
    });

    test('a manually triggered claim reports trigger MANUAL', () {
      final eventData = requestClaimCreatedEventData(trigger: ClaimTrigger.manual, proofEngine: 'ZK', attempt: 1);

      expect(eventData['trigger'], 'MANUAL');
    });

    test('omits requestId when the claim has none', () {
      final eventData = requestClaimCreatedEventData(
        trigger: ClaimTrigger.matchedRequest,
        proofEngine: 'ZK',
        attempt: 1,
      );

      expect(eventData.containsKey('requestId'), isFalse);
    });

    test('reports a retry attempt number as given by the caller', () {
      final eventData = requestClaimCreatedEventData(
        trigger: ClaimTrigger.matchedRequest,
        proofEngine: 'ZK',
        requestId: 'req-hash-1',
        attempt: 3,
      );

      expect(eventData['attempt'], 3);
    });
  });

  group('computeClaimAttempt', () {
    test('the first attempt for a request reports 1', () {
      final result = computeClaimAttempt(const {}, 'req-hash-1');

      expect(result.attempt, 1);
      expect(result.attemptCountByRequestId, {'req-hash-1': 1});
    });

    test('a retry of the same request increments', () {
      final first = computeClaimAttempt(const {}, 'req-hash-1');
      final second = computeClaimAttempt(first.attemptCountByRequestId, 'req-hash-1');
      final third = computeClaimAttempt(second.attemptCountByRequestId, 'req-hash-1');

      expect(first.attempt, 1);
      expect(second.attempt, 2);
      expect(third.attempt, 3);
    });

    test('a different request in the same session starts at 1', () {
      final first = computeClaimAttempt(const {}, 'req-hash-1');
      final retryOfFirst = computeClaimAttempt(first.attemptCountByRequestId, 'req-hash-1');
      final second = computeClaimAttempt(retryOfFirst.attemptCountByRequestId, 'req-hash-2');

      expect(retryOfFirst.attempt, 2);
      expect(second.attempt, 1);
      expect(second.attemptCountByRequestId, {'req-hash-1': 2, 'req-hash-2': 1});
    });

    test('a fresh map for a new provider resets the count to 1', () {
      final beforeReset = computeClaimAttempt(const {}, 'req-hash-1');
      expect(beforeReset.attempt, 1);
      final retried = computeClaimAttempt(beforeReset.attemptCountByRequestId, 'req-hash-1');
      expect(retried.attempt, 2);

      // A new provider constructs a fresh `ClaimCreationControllerState`, so
      // the caller starts this function over with an empty map rather than
      // the one accumulated by the previous provider.
      final afterReset = computeClaimAttempt(const {}, 'req-hash-1');

      expect(afterReset.attempt, 1);
    });

    test('a null requestId always reports attempt 1 without accumulating', () {
      final first = computeClaimAttempt(const {}, null);
      final second = computeClaimAttempt(first.attemptCountByRequestId, null);

      expect(first.attempt, 1);
      expect(second.attempt, 1);
    });
  });

  group('requestClaimRetryingEventData', () {
    test('carries the attempt number and problem for the failed attempt being retried', () {
      final eventData = requestClaimRetryingEventData(
        attempt: 2,
        problem: const {'reasonCode': 'ATTESTOR_TIMEOUT'},
        requestId: 'req-hash-1',
      );

      expect(eventData['attempt'], 2);
      expect(eventData['problem'], {'reasonCode': 'ATTESTOR_TIMEOUT'});
      expect(eventData['requestId'], 'req-hash-1');
    });

    test('omits requestId when the claim has none', () {
      final eventData = requestClaimRetryingEventData(attempt: 2, problem: const {});

      expect(eventData.containsKey('requestId'), isFalse);
    });
  });

  group('requestMatchedEventData', () {
    test('carries httpMethod and requestId but never a URL', () {
      final eventData = requestMatchedEventData(httpMethod: 'POST', requestId: 'req-hash-3');

      expect(eventData['httpMethod'], 'POST');
      expect(eventData['requestId'], 'req-hash-3');
      expect(eventData.containsKey('url'), isFalse);
    });

    test('omits requestId when the match has none', () {
      final eventData = requestMatchedEventData(httpMethod: 'GET');

      expect(eventData.containsKey('requestId'), isFalse);
    });
  });

  group('providerScriptLogEventData', () {
    test('normal mode sanitizes and truncates the message', () {
      final longMessage = 'a' * (maxNormalMessageLength + 100);
      final eventData = providerScriptLogEventData(level: 'info', message: longMessage, diagnosticMode: false);

      expect(eventData['level'], 'info');
      expect((eventData['message'] as String).length, maxNormalMessageLength);
    });

    test('normal mode redacts personal data from the message', () {
      final eventData = providerScriptLogEventData(
        level: 'info',
        message: 'signed in as claimant@example.com',
        diagnosticMode: false,
      );

      expect(eventData['message'], isNot(contains('claimant@example.com')));
    });

    test('diagnostic mode reports the full, untruncated message', () {
      final longMessage = 'b' * (maxNormalMessageLength + 100);
      final eventData = providerScriptLogEventData(level: 'error', message: longMessage, diagnosticMode: true);

      expect(eventData['level'], 'error');
      expect(eventData['message'], longMessage);
    });

    test('diagnostic mode keeps personal data but still redacts credentials', () {
      final eventData = providerScriptLogEventData(
        level: 'info',
        message: 'signed in as claimant@example.com with token=abc123secret',
        diagnosticMode: true,
      );

      expect(eventData['message'], contains('claimant@example.com'));
      expect(eventData['message'], isNot(contains('abc123secret')));
    });
  });

  group('claimRequestData', () {
    test('returns a provider-script claim request', () {
      expect(claimRequestData('{"url":"https://example.com/api/me","method":"GET"}'), {
        'url': 'https://example.com/api/me',
        'method': 'GET',
      });
    });

    test('rejects a site message posted to the ReactNativeWebView shim', () {
      // Ticketmaster's Ketch consent banner posts these on every page load.
      expect(claimRequestData('{"event":"geoip","data":"{\\"countryCode\\":\\"US\\"}"}'), isNull);
      expect(claimRequestData('{"url":""}'), isNull);
      expect(claimRequestData('not json'), isNull);
      expect(claimRequestData(null), isNull);
    });
  });

  group('InteractionSummaryWindow', () {
    test('sums page deltas into one bounded window', () {
      var now = DateTime.utc(2026, 11, 4, 19, 58);
      final window = InteractionSummaryWindow(now: () => now);
      window.add({
        'clickCount': 2,
        'characterCount': 5,
        'specialKeyCounts': {'BACKSPACE': 1},
      });
      window.add({
        'clickCount': 1,
        'scrollCount': 1,
        'authSubmitCount': 1,
        'specialKeyCounts': {'BACKSPACE': 2, 'a': 9},
      });
      now = now.add(const Duration(seconds: 30));

      expect(window.flush(isVisible: true), {
        'windowStartedAt': '2026-11-04T19:58:00.000Z',
        'windowEndedAt': '2026-11-04T19:58:30.000Z',
        'windowDurationMs': 30000,
        'clickCount': 3,
        'scrollCount': 1,
        'characterCount': 5,
        'specialKeyCounts': {'BACKSPACE': 3},
        'authSubmitCount': 1,
        'wasVisible': true,
      });
    });

    test('reports nothing for a quiet window and starts a fresh one after a flush', () {
      final window = InteractionSummaryWindow();
      expect(window.flush(isVisible: true), isNull);
      window.add({'clickCount': 1});
      expect(window.flush(isVisible: true)?['clickCount'], 1);
      expect(window.flush(isVisible: true), isNull);
    });

    test('marks a window that was hidden at any point as not visible', () {
      final window = InteractionSummaryWindow();
      window.add({'clickCount': 1});
      window.markHidden();
      expect(window.flush(isVisible: true)?['wasVisible'], isFalse);
    });

    test('ignores malformed counts', () {
      final window = InteractionSummaryWindow();
      window.add({'clickCount': -4, 'scrollCount': '3', 'specialKeyCounts': 'BACKSPACE'});
      expect(window.flush(isVisible: true), isNull);
    });
  });

  group('appVisibilityEventData', () {
    test('reports the time spent in the previous state', () {
      expect(appVisibilityEventData(isVisible: false, duration: const Duration(seconds: 2)), {
        'visibilitySource': 'APP_LIFECYCLE',
        'visibleDurationMs': 2000,
      });
      expect(appVisibilityEventData(isVisible: true, duration: const Duration(minutes: 12)), {
        'visibilitySource': 'APP_LIFECYCLE',
        'hiddenDurationMs': 720000,
      });
    });
  });

  group('requestClaimParametersCapturedEventData', () {
    test('normal mode reports only sorted parameter names', () {
      final eventData = requestClaimParametersCapturedEventData(
        parameterValuesByName: {'username': 'claimant', 'email': 'claimant@example.com'},
        diagnosticMode: false,
      );

      expect(eventData['parameterNames'], ['email', 'username']);
      expect(eventData.containsKey('parameterValues'), isFalse);
    });

    test('diagnostic mode reports names and values', () {
      final eventData = requestClaimParametersCapturedEventData(
        parameterValuesByName: {'username': 'claimant42'},
        diagnosticMode: true,
      );

      expect(eventData['parameterNames'], ['username']);
      expect(eventData['parameterValues'], {'username': 'claimant42'});
    });

    test('diagnostic mode still redacts a credential-shaped parameter value', () {
      final eventData = requestClaimParametersCapturedEventData(
        parameterValuesByName: {'apiKey': 'sk-live-abc123'},
        diagnosticMode: true,
      );

      expect((eventData['parameterValues'] as Map)['apiKey'], isNot(contains('sk-live-abc123')));
    });
  });

  group('shouldEmitPageReady', () {
    test('emits on the first page load for a provider', () {
      expect(shouldEmitPageReady(hasAlreadyEmittedPageReadyForProvider: false), isTrue);
    });

    test('does not emit again once the provider already reported one', () {
      expect(shouldEmitPageReady(hasAlreadyEmittedPageReadyForProvider: true), isFalse);
    });
  });

  group('pageReadyEventData', () {
    test('omits loadDurationMs when no load-start instant is known', () {
      final eventData = pageReadyEventData(loadStartTime: null, pageReadyTime: DateTime(2026, 1, 1));

      expect(eventData, isEmpty);
    });

    test('reports loadDurationMs as the gap between load start and page ready', () {
      final loadStartTime = DateTime(2026, 1, 1, 10, 0, 0);
      final pageReadyTime = loadStartTime.add(const Duration(milliseconds: 4200));

      final eventData = pageReadyEventData(loadStartTime: loadStartTime, pageReadyTime: pageReadyTime);

      expect(eventData['loadDurationMs'], 4200);
    });
  });

  group('decideProviderScriptLogAction', () {
    test('reports every call up to and including the cap', () {
      expect(decideProviderScriptLogAction(1), ProviderScriptLogAction.report);
      expect(decideProviderScriptLogAction(maxProviderScriptLogEventsPerSession), ProviderScriptLogAction.report);
    });

    test('reports a cap-reached notice exactly once, right after the cap', () {
      expect(
        decideProviderScriptLogAction(maxProviderScriptLogEventsPerSession + 1),
        ProviderScriptLogAction.reportCapReachedNotice,
      );
    });

    test('drops every call after the cap-reached notice', () {
      expect(decideProviderScriptLogAction(maxProviderScriptLogEventsPerSession + 2), ProviderScriptLogAction.drop);
      expect(decideProviderScriptLogAction(maxProviderScriptLogEventsPerSession + 500), ProviderScriptLogAction.drop);
    });
  });
  group('BuilderAuthFunnel', () {
    List<String> names(List<BuilderAuthEvent> events) => [for (final e in events) e.event];

    List<String> probes(BuilderAuthFunnel f, List<String> readings, {bool hasPassword = false}) => [
      for (final r in readings) ...names(f.onProbe(r, hasPassword: hasPassword)),
    ];

    test('probe: url needs two consecutive readings, then one auth_required AUTH_REDIRECT', () {
      final funnel = BuilderAuthFunnel();

      expect(funnel.onProbe('url'), isEmpty);
      final events = funnel.onProbe('url');

      expect(names(events), ['auth_required']);
      expect(events.single.data['detectionMethod'], 'URL_CHANGE');
      expect(events.single.data['indicatorType'], 'AUTH_REDIRECT');
      expect(funnel.onProbe('url'), isEmpty);
    });

    test('probe: element maps to PASSWORD_FIELD or AUTH_FORM', () {
      final withPassword = BuilderAuthFunnel()..onProbe('element', hasPassword: true);
      final a = withPassword.onProbe('element', hasPassword: true).single.data;
      expect(a['detectionMethod'], 'DOM_INDICATOR');
      expect(a['indicatorType'], 'PASSWORD_FIELD');

      final without = BuilderAuthFunnel()..onProbe('element');
      expect(without.onProbe('element').single.data['indicatorType'], 'AUTH_FORM');
    });

    test('probe: flapping and unknown readings emit nothing until stable', () {
      final funnel = BuilderAuthFunnel();

      expect(probes(funnel, ['url', 'none', 'url', 'none', 'element', 'url', 'error', 'false']), isEmpty);
      expect(names(funnel.onProbe('url')), ['auth_required']);
    });

    test('probe: none alone never emits authenticated', () {
      final funnel = BuilderAuthFunnel();

      expect(probes(funnel, ['none', 'none', 'none', 'none']), isEmpty);
    });

    test('probe: login completed in session, once', () {
      final funnel = BuilderAuthFunnel();
      probes(funnel, ['url', 'url']);

      expect(funnel.onProbe('none'), isEmpty);
      final events = funnel.onProbe('none');

      expect(names(events), ['authenticated']);
      expect(events.single.data, {
        'detectionMethod': 'DOM_INDICATOR',
        'indicatorType': 'POST_AUTH_ROUTE',
        'authStateOrigin': 'COMPLETED_IN_SESSION',
        'attemptCount': 0,
        'mfaObserved': false,
      });
      expect(probes(funnel, ['none', 'none']), isEmpty);
    });

    test('request_matched: PREEXISTING without a prior challenge, once', () {
      final funnel = BuilderAuthFunnel();

      final events = funnel.onRequestMatched();

      expect(names(events), ['authenticated']);
      expect(events.single.data['detectionMethod'], 'NETWORK');
      expect(events.single.data['indicatorType'], 'AUTHENTICATED_RESPONSE');
      expect(events.single.data['authStateOrigin'], 'PREEXISTING');
      expect(funnel.onRequestMatched(), isEmpty);
      expect(probes(funnel, ['none', 'none']), isEmpty);
    });

    test('request_matched after a stable login indicator is COMPLETED_IN_SESSION', () {
      final funnel = BuilderAuthFunnel();
      probes(funnel, ['element', 'element']);

      final events = funnel.onRequestMatched();

      expect(events.single.data['authStateOrigin'], 'COMPLETED_IN_SESSION');
      expect(probes(funnel, ['none', 'none']), isEmpty);
    });

    test('request_matched is ignored when already authenticated, and only the first counts', () {
      final funnel = BuilderAuthFunnel()..onUserLoggedIn();
      expect(funnel.onRequestMatched(), isEmpty);

      final other = BuilderAuthFunnel()..onRequestMatched();
      probes(other, ['url', 'url']);
      expect(other.onRequestMatched(), isEmpty);
    });

    test('provider script keeps precedence: no duplicate auth_required or authenticated', () {
      final funnel = BuilderAuthFunnel();
      expect(names(funnel.onUserInteractionRequired(true)), ['auth_required']);
      expect(probes(funnel, ['url', 'url', 'url']), isEmpty);

      final signedIn = funnel.onUserLoggedIn();
      expect(names(signedIn), ['authenticated']);
      expect(signedIn.single.data['detectionMethod'], 'PROVIDER_SCRIPT');
      expect(funnel.onRequestMatched(), isEmpty);
      expect(probes(funnel, ['none', 'none']), isEmpty);
    });

    test('script signed-in first, then probes cannot repeat authenticated', () {
      final funnel = BuilderAuthFunnel();
      probes(funnel, ['url', 'url']);

      expect(names(funnel.onUserLoggedIn()), ['authenticated']);
      expect(funnel.onUserLoggedIn(), isEmpty);
      expect(funnel.onRequestMatched(), isEmpty);
    });

    test('already signed in: auth_gate_not_detected then PREEXISTING authenticated, once', () {
      final funnel = BuilderAuthFunnel();

      final events = funnel.onUserLoggedIn();

      expect(names(events), ['auth_gate_not_detected', 'authenticated']);
      expect(events.first.data, {'authStep': 'PRIMARY', 'authMethod': 'UNKNOWN', 'detectionMethod': 'PROVIDER_SCRIPT'});
      expect(events.last.data, {
        'detectionMethod': 'PROVIDER_SCRIPT',
        'indicatorType': 'PROVIDER_ASSERTION',
        'authStateOrigin': 'PREEXISTING',
        'attemptCount': 0,
        'mfaObserved': false,
      });
      expect(funnel.onUserLoggedIn(), isEmpty);
    });

    test('login form seen first: one auth_required, then COMPLETED_IN_SESSION without a gate event', () {
      final funnel = BuilderAuthFunnel();

      final required = funnel.onUserInteractionRequired(true);
      expect(names(required), ['auth_required']);
      expect(required.single.data['indicatorType'], 'AUTH_FORM');
      expect(required.single.data['detectionMethod'], 'PROVIDER_SCRIPT');
      expect(funnel.onUserInteractionRequired(true), isEmpty);
      expect(funnel.onUserInteractionRequired(false), isEmpty);

      final signedIn = funnel.onUserLoggedIn();
      expect(names(signedIn), ['authenticated']);
      expect(signedIn.single.data['authStateOrigin'], 'COMPLETED_IN_SESSION');
    });

    test('a later login challenge retracts the confirmation so authenticated can repeat', () {
      final funnel = BuilderAuthFunnel();
      funnel.onUserLoggedIn();

      expect(names(funnel.onUserInteractionRequired(true)), ['auth_required']);
      final again = funnel.onUserLoggedIn();

      expect(names(again), ['authenticated']);
      expect(again.single.data['authStateOrigin'], 'COMPLETED_IN_SESSION');
    });

    test('each provider of a multi-provider session reports its own auth events with its own ids', () {
      // Mirrors the reporting wrapper in `startBuilderVerification`, which
      // merges providerId/resolvedVersion/ordinal into every event.
      final reported = <Map<String, dynamic>>[];
      void run({required String providerId, required int ordinal, required bool loginForm}) {
        final funnel = BuilderAuthFunnel(); // one per provider execution
        for (final e in [if (loginForm) ...funnel.onUserInteractionRequired(true), ...funnel.onUserLoggedIn()]) {
          reported.add({
            'event': e.event,
            ...e.data,
            'providerId': providerId,
            'resolvedVersion': '1.0.0',
            'ordinal': ordinal,
          });
        }
      }

      run(providerId: 'provider-a', ordinal: 0, loginForm: true);
      run(providerId: 'provider-b', ordinal: 1, loginForm: false);

      expect(
        [for (final e in reported) '${e['providerId']}:${e['ordinal']}:${e['event']}'],
        [
          'provider-a:0:auth_required',
          'provider-a:0:authenticated',
          'provider-b:1:auth_gate_not_detected',
          'provider-b:1:authenticated',
        ],
      );
      expect(reported.where((e) => e['event'] == 'authenticated').map((e) => e['authStateOrigin']), [
        'COMPLETED_IN_SESSION',
        'PREEXISTING',
      ]);
    });
  });
}
