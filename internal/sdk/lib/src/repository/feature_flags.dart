import 'dart:async';

import 'package:async/async.dart' show StreamGroup;
import 'package:flutter/foundation.dart';
import 'package:synchronized/synchronized.dart';

import '../constants.dart';
import '../data/identity.dart';
import '../logging/logging.dart';
import '../overrides/overrides.dart';
import '../services/feature_flag.dart';
import '../utils/restoration_identifier.dart';

typedef FeatureFlagSelector<T> = T? Function(ReclaimFeatureFlagData data);

/// A feature flag and the fallback used when no source supplies a value.
///
/// Each `valueIfNull` mirrors what the feature-flag backend serves, so legacy
/// sessions behave the same when the fetch fails or omits a key, and Builder
/// sessions behave the same when their runtime config does not set one.
class FeatureFlag<T> {
  final String key;
  final bool canFetchFromRemote;
  final T _valueIfNull;
  final FeatureFlagSelector<T>? _selector;
  final bool isSessionIndependent;

  FeatureFlag({
    required this.canFetchFromRemote,
    required this.key,
    this._selector,
    required this._valueIfNull,
    this.isSessionIndependent = false,
  }) {
    FeatureFlag.entries[key] = this;
  }

  static final Map<String, FeatureFlag> entries = {};

  // only a developer override for testing purposes.
  static final canSaveWebStorageDev = FeatureFlag<bool>(
    key: 'cookiePersist',
    canFetchFromRemote: false,
    valueIfNull: false,
    isSessionIndependent: true,
    selector: (data) => data.cookiePersist,
  );

  static final attestorBrowserRpcUrl = FeatureFlag<String>(
    key: 'attestor3BrowserRpcUrl',
    canFetchFromRemote: true,
    valueIfNull: ReclaimUrls.DEFAULT_ATTESTOR_WEB_URL,
    selector: (data) => data.attestor3BrowserRpcUrl,
  );

  static final isSingleClaimRequest = FeatureFlag<bool>(
    key: 'IS_SINGLE_RECLAIM_REQUEST',
    canFetchFromRemote: true,
    valueIfNull: false,
    selector: (data) => data.singleReclaimRequest,
  );

  // only a developer override for testing purposes.
  static final isWebInspectable = FeatureFlag<bool>(
    key: 'IS_WEB_INSPECTABLE',
    canFetchFromRemote: false,
    isSessionIndependent: true,
    valueIfNull: false,
  );

  static final idleTimeThresholdForManualVerificationTrigger = FeatureFlag<int>(
    key: 'idleTimeThresholdForManualVerificationTrigger',
    canFetchFromRemote: true,
    valueIfNull: 6,
    selector: (data) => data.idleTimeThresholdForManualVerificationTrigger,
  );

  static final sessionTimeoutForManualVerificationTrigger = FeatureFlag<int>(
    key: 'sessionTimeoutForManualVerificationTrigger',
    canFetchFromRemote: true,
    valueIfNull: 120,
    selector: (data) => data.sessionTimeoutForManualVerificationTrigger,
  );

  static final manualReviewMessage = FeatureFlag<String?>(
    key: 'manualReviewMessage',
    canFetchFromRemote: true,
    valueIfNull: '{ "message": "Tap Share to send data for manual review", "submitLabel": "Share", "canSubmit": true, "rule": "TIMEOUT" }',
    selector: (data) => data.manualReviewMessage,
  );

  static final loginPromptMessage = FeatureFlag<String?>(
    key: 'loginPromptMessage',
    canFetchFromRemote: true,
    valueIfNull: null,
    selector: (data) => data.loginPromptMessage,
  );

  static final useTEE = FeatureFlag<bool>(
    key: 'useTEE',
    canFetchFromRemote: true,
    valueIfNull: false,
    selector: (data) => data.useTEE,
  );

  static final canUseAiFlow = FeatureFlag<bool>(
    key: 'canUseAiFlow',
    canFetchFromRemote: true,
    valueIfNull: false,
    selector: (data) => data.canUseAiFlow,
  );

  static final interceptionOptions = FeatureFlag<String>(
    key: 'interceptionOptions',
    canFetchFromRemote: true,
    valueIfNull: '{"disableFormIntercept":true,"delayFormSubmitForFetch":false,"interceptionMethod":"PROXY"}',
    selector: (data) => data.interceptorOptions,
  );

  static final claimCreationTimeoutDurationInMins = FeatureFlag<int>(
    key: 'claimCreationTimeoutDurationInMins',
    canFetchFromRemote: true,
    valueIfNull: 2,
    selector: (data) => data.claimCreationTimeoutDurationInMins,
  );

  static final sessionNoActivityTimeoutDurationInMins = FeatureFlag<int>(
    key: 'sessionNoActivityTimeoutDurationInMins',
    canFetchFromRemote: true,
    valueIfNull: 20,
    selector: (data) => data.sessionNoActivityTimeoutDurationInMins,
  );

  static final aiProviderNoActivityTimeoutDurationInSecs = FeatureFlag<int>(
    key: 'aiProviderNoActivityTimeoutDurationInSecs',
    canFetchFromRemote: true,
    valueIfNull: 40,
    selector: (data) => data.aiProviderNoActivityTimeoutDurationInSecs,
  );

  static final pageLoadedCompletedDebounceTimeoutMs = FeatureFlag<int>(
    key: 'pageLoadedCompletedDebounceTimeoutMs',
    canFetchFromRemote: true,
    valueIfNull: 7000,
    selector: (data) => data.pageLoadedCompletedDebounceTimeoutMs,
  );

  static final potentialLoginTimeoutS = FeatureFlag<int>(
    key: 'potentialLoginTimeoutS',
    canFetchFromRemote: true,
    valueIfNull: 30,
    selector: (data) => data.potentialLoginTimeoutS,
  );

  static final screenshotCaptureIntervalSeconds = FeatureFlag<int>(
    key: 'screenshotCaptureIntervalSeconds',
    canFetchFromRemote: true,
    valueIfNull: 2,
    selector: (data) => data.screenshotCaptureIntervalSeconds,
  );

  /// Only `teeAttestorUrl` and `routerUrl` are read (see
  /// `ZkOperatorManager.getTeeUrls`); each falls back to its `ReclaimUrls`
  /// default. `teekUrl` and `teetUrl` are unused leftovers of the old TEE-K/T
  /// setup, kept so this fallback matches what the backend serves.
  static final teeUrls = FeatureFlag<String>(
    key: 'teeUrlsv3',
    canFetchFromRemote: true,
    valueIfNull: '{"teekUrl":"wss://tk.reclaimprotocol.org/ws","teetUrl":"wss://tt.reclaimprotocol.org/ws","teeAttestorUrl":"wss://attestor.reclaimprotocol.org:444/ws"}',
    selector: (data) => data.teeUrls,
  );

  static final privacyPolicyUrl = FeatureFlag<String>(
    key: 'privacyPolicyUrl',
    canFetchFromRemote: true,
    valueIfNull: 'https://reclaimprotocol.notion.site/Privacy-Policy-Reclaim-Protocol-115275b816cb80ab94b8ca8616673658',
    selector: (data) => data.privacyPolicyUrl,
  );

  static final termsOfServiceUrl = FeatureFlag<String>(
    key: 'termsOfServiceUrl',
    canFetchFromRemote: true,
    valueIfNull:
        'https://reclaimprotocol.notion.site/Terms-of-Service-Reclaim-Protocol-13c275b816cb80b1a5ade76c6f2532dd',
    selector: (data) => data.termsOfServiceUrl,
  );

  static final potentialFailureReasonsUrl = FeatureFlag<String>(
    key: 'potentialFailureReasonsUrl',
    canFetchFromRemote: true,
    valueIfNull: ReclaimUrls.POTENTIAL_FAILURE_REASONS_URL,
    selector: (data) => data.potentialFailureReasonsUrl,
  );

  T? _select(ReclaimFeatureFlagData data) => _selector?.call(data);

  static bool isFlagSessionIndependent(String key) {
    return FeatureFlag.entries.values.any((e) => e.key == key && e.isSessionIndependent);
  }
}

T? _valueOrNull<T>(T? value) {
  if (value == null) return value;
  if (value is String) {
    if (value.trim().isEmpty) return null;
  }
  if (value is Map) {
    if (value.isEmpty) return null;
  }
  if (value is List) {
    if (value.isEmpty) return null;
  }
  return value;
}

class FeatureFlagRepository {
  FeatureFlagRepository._();

  static final _instance = FeatureFlagRepository._();

  factory FeatureFlagRepository() => _instance;

  final log = logging.child('FeatureFlagRepository');

  @protected
  T? getOverridenValue<T>(FeatureFlag<T> featureFlag) {
    final override = ReclaimOverrides.featureFlag;

    if (override == null) return null;

    return _valueOrNull(featureFlag._select(override));
  }

  static final _preferredFlagsCache = <SessionIdentity, Map<String, dynamic>>{};
  static var _preferredSessionIndependentFlagsCache = <String, dynamic>{};
  static final _builderRuntimeFlags = <String, Map<String, dynamic>>{};
  static final _builderProviderFlags = <String, Map<String, Map<String, dynamic>>>{};

  /// Uses Builder-evaluated feature flags for [sessionId].
  ///
  /// Registering an empty map is intentional: Builder mode must not fall back
  /// to the legacy feature-flag API when no Builder flag is configured.
  ///
  /// [providerValues] holds per-provider differences keyed by provider id.
  /// A rule scoped to a provider lands there rather than in [values], so the
  /// session's other providers keep the session-wide answer — matching the
  /// legacy service, which is called once per provider and answers per
  /// provider.
  void registerBuilderRuntimeConfig(
    String sessionId,
    Map<String, dynamic> values, {
    Map<String, dynamic> providerValues = const {},
  }) {
    _builderRuntimeFlags[sessionId] = Map.unmodifiable(values);
    _builderProviderFlags[sessionId] = Map.unmodifiable({
      for (final entry in providerValues.entries)
        if (entry.value case final Map<String, dynamic> flags) entry.key: Map<String, dynamic>.unmodifiable(flags),
    });
  }

  /// Removes Builder runtime flags after a session or test is complete.
  void clearBuilderRuntimeConfig(String sessionId) {
    _builderRuntimeFlags.remove(sessionId);
    _builderProviderFlags.remove(sessionId);
  }

  @visibleForTesting
  bool hasBuilderRuntimeConfig(String sessionId) => _builderRuntimeFlags.containsKey(sessionId);

  Future<void> _onUpdated(
    SessionIdentity identity,
    Map<String, dynamic> flags,
    Map<String, dynamic> sessionIndependentFlags,
  ) async {
    _preferredFlagsCache[identity] = flags;
    _preferredSessionIndependentFlagsCache = sessionIndependentFlags;

    final savingFlagsToLocal = FeatureFlagService.setFeatureFlagsToLocal(
      identity,
      flags,
      FeatureFlag.isFlagSessionIndependent,
    );

    final flagsForNotification = {...flags, ...sessionIndependentFlags};

    for (final entry in flagsForNotification.entries) {
      // ignore: close_sinks
      final ctrl = _getStreamController(identity, entry.key);
      if (ctrl != null) {
        ctrl.add(entry.value);
      }
    }

    await savingFlagsToLocal;
  }

  static final _fetchFlagsLock = Lock();

  static final Map<SessionIdentity, Set<String>> __freshFlagsPerSession = {};
  void _clear(SessionIdentity identity) {
    __freshFlagsPerSession[identity]?.clear();
  }

  Set<String> _freshFlags(SessionIdentity identity) => __freshFlagsPerSession.putIfAbsent(identity, () => <String>{});
  void addFreshFlags(SessionIdentity identity, Iterable<String> keys) {
    if (keys.contains('useTEE')) {
      log.info(StackTrace.current);
    }
    final currentFlags = _freshFlags(identity);
    log.info('Adding fresh flags: $keys, old: $currentFlags, identity: ${identity.sessionId}');
    currentFlags.addAll(keys);
  }

  static final Map<SessionIdentity, DateTime> _freshFlagsExpiryPerSession = {};

  void checkAndClearExpiredFlags(SessionIdentity identity) {
    final now = DateTime.now();
    final expiry = _freshFlagsExpiryPerSession[identity];
    if (expiry == null) {
      _freshFlagsExpiryPerSession[identity] = now;
      return;
    }
    final hasExpired = now.difference(expiry).inHours > 1;
    if (hasExpired) {
      _clear(identity);
      _freshFlagsExpiryPerSession[identity] = now;
    }
  }

  @protected
  Future<Map<String, dynamic>> fetchFlags(SessionIdentity identity, FeatureFlag<dynamic> featureFlag) async {
    return _fetchFlagsLock.synchronized(() async {
      final cachedFlags = _preferredFlagsCache[identity];
      final freshFlagsForSession = _freshFlags(identity);

      log.config(
        'before fetchFlag: ${featureFlag.key}, cachedFlags: ${cachedFlags?.keys}, _freshFlags: $freshFlagsForSession, sessionId: ${identity.sessionId}',
      );

      if (cachedFlags != null && freshFlagsForSession.contains(featureFlag.key)) return cachedFlags;

      final localFlags = await FeatureFlagService.getFeatureFlagsFromLocal(identity);
      final flags = <String, dynamic>{...localFlags};
      final localSessionIndependentFlags = await FeatureFlagService.getSessionIndependentFeatureFlagsFromLocal();
      final sessionIndependentFlags = <String, dynamic>{...localSessionIndependentFlags};

      final updatingFlags = List<String>.unmodifiable(
        FeatureFlag.entries.values
            .where((it) {
              return it.canFetchFromRemote &&
                  // don't have this key in in-memory cache
                  !freshFlagsForSession.contains(it.key);
            })
            .map((e) => e.key),
      );
      try {
        log.finest('before updatingFlags: $updatingFlags, _freshFlags: $freshFlagsForSession');
        final remoteFlags = await FeatureFlagService.getFeatureFlagsFromRemote(identity, updatingFlags).then((value) {
          return <String, dynamic>{...value}..removeWhere((k, v) => _valueOrNull(v) == null);
        });
        log.finest(
          'after sessionIndependentFlags: $sessionIndependentFlags, flags: $flags, remoteFlags: $remoteFlags _freshFlags: $freshFlagsForSession, updatingFlags: $updatingFlags',
        );
        if (remoteFlags.isNotEmpty) {
          flags.addAll(remoteFlags);
          sessionIndependentFlags.addAll(remoteFlags);
        }
        log.finest('after (before addAll) _freshFlags: $freshFlagsForSession, updatingFlags: $updatingFlags');
        addFreshFlags(identity, updatingFlags);
        log.finest('after (after addAll) _freshFlags: $freshFlagsForSession, updatingFlags: $updatingFlags');
      } catch (e, s) {
        log.severe('Failed to fetch feature flags from remote', e, s);
      }

      _onUpdated(identity, flags, sessionIndependentFlags);
      return flags;
    });
  }

  Future<T> getFeatureFlag<T>(SessionIdentity identity, FeatureFlag<T> featureFlag) async {
    final override = getOverridenValue(featureFlag);
    if (override != null) return override;

    final builderFlags = _builderRuntimeFlags[identity.sessionId];
    if (featureFlag.canFetchFromRemote && builderFlags != null) {
      // The provider being verified wins over the session-wide answer, so a
      // rule aimed at one provider does not govern another's turn.
      final providerFlags = _builderProviderFlags[identity.sessionId]?[identity.providerId];
      final value = _valueOrNull(
        providerFlags != null && providerFlags.containsKey(featureFlag.key)
            ? providerFlags[featureFlag.key]
            : builderFlags[featureFlag.key],
      );
      return value is T ? value : featureFlag._valueIfNull;
    }

    try {
      if (featureFlag.isSessionIndependent) {
        final value = _valueOrNull(_preferredSessionIndependentFlagsCache[featureFlag.key]);
        if (value != null) {
          return value as T;
        }
      }

      final flags = await fetchFlags(identity, featureFlag);

      final value = _valueOrNull(flags[featureFlag.key]);

      if (value != null) {
        return value as T;
      }
    } catch (e, s) {
      log.severe('Failed to get feature flag ${featureFlag.key}', e, s);
    }
    return featureFlag._valueIfNull;
  }

  Future<void> setFeatureFlag<T>(SessionIdentity identity, FeatureFlag<T> featureFlag, T value) async {
    assert(!featureFlag.canFetchFromRemote, 'Cannot set feature flag $featureFlag because it is fetched from remote');

    final override = getOverridenValue(featureFlag);

    // do nothing for overriden flags
    if (override != null) return;

    final updated = {..._preferredFlagsCache[identity] ?? {}, featureFlag.key: value};

    final updatedSessionIndependent = {
      ..._preferredSessionIndependentFlagsCache,
      if (FeatureFlag.isFlagSessionIndependent(featureFlag.key)) featureFlag.key: value,
    };

    return _onUpdated(identity, updated, updatedSessionIndependent);
  }

  static final _controllers = <String, StreamController<dynamic>>{};

  String _getStreamIdentifier(SessionIdentity identity, String featureFlagKey) {
    if (FeatureFlag.isFlagSessionIndependent(featureFlagKey)) {
      return 'feature-flag-session-independent-$featureFlagKey';
    }
    return createRestorationIdentifier(
      {...identity.toJson(), 'key': featureFlagKey}..remove('sessionId'),
      prefix: 'feature-flag:',
    );
  }

  StreamController? _getStreamController<T>(SessionIdentity identity, String featureFlagKey) {
    final identifier = _getStreamIdentifier(identity, featureFlagKey);

    return _controllers[identifier];
  }

  StreamController _requireStreamController<T>(SessionIdentity identity, String featureFlagKey) {
    final identifier = _getStreamIdentifier(identity, featureFlagKey);

    // ignore: close_sinks
    final controller = _controllers.putIfAbsent(identifier, () => StreamController<T>.broadcast());

    return controller;
  }

  Stream<T> watchFeatureFlag<T>(SessionIdentity identity, FeatureFlag<T> featureFlag) {
    // ignore: close_sinks
    final controller = _requireStreamController(identity, featureFlag.key);

    final stream = getFeatureFlag(identity, featureFlag).asStream();

    final updatesStream = controller.stream.where((value) => value is T).cast<T>();

    return StreamGroup.merge([stream, updatesStream]);
  }
}
