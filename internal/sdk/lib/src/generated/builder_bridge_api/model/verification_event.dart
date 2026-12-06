//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

/// Canonical Builder lifecycle event. Names use lower snake case; metadata uses camel case. Provider events include providerId, resolvedVersion, and ordinal. Request events also include requestId. New values are additive, so clients must tolerate unknown response values. For field requirements and funnel semantics, see docs/verification-analytics-events.md.
enum VerificationEvent {
  billingRequired._(r'billing_required'),
  sessionPending._(r'session_pending'),
  verificationClientOpened._(r'verification_client_opened'),
  verificationClientReady._(r'verification_client_ready'),
  verificationClientWarning._(r'verification_client_warning'),
  verificationClientVisibilityShown._(r'verification_client_visibility_shown'),
  verificationClientVisibilityHidden._(r'verification_client_visibility_hidden'),
  verificationDiagnosticsModeChanged._(r'verification_diagnostics_mode_changed'),
  verificationCancelled._(r'verification_cancelled'),
  consentViewed._(r'consent_viewed'),
  consentScrolled._(r'consent_scrolled'),
  consentAgreed._(r'consent_agreed'),
  verificationBrowserStarted._(r'verification_browser_started'),
  verificationBrowserReady._(r'verification_browser_ready'),
  verificationBrowserReconnectStarted._(r'verification_browser_reconnect_started'),
  verificationBrowserReconnected._(r'verification_browser_reconnected'),
  verificationBrowserFailed._(r'verification_browser_failed'),
  verificationProviderStarted._(r'verification_provider_started'),
  providerConfig._(r'provider_config'),
  providerScriptLog._(r'provider_script_log'),
  networkRequestObserved._(r'network_request_observed'),
  verificationPageReady._(r'verification_page_ready'),
  verificationRequestInterceptorReady._(r'verification_request_interceptor_ready'),
  verificationProviderCompleted._(r'verification_provider_completed'),
  authRequired._(r'auth_required'),
  authSubmitted._(r'auth_submitted'),
  authChallengeRemains._(r'auth_challenge_remains'),
  authRejected._(r'auth_rejected'),
  authSubmissionFailed._(r'auth_submission_failed'),
  authChallengeCompleted._(r'auth_challenge_completed'),
  authGateNotDetected._(r'auth_gate_not_detected'),
  authenticated._(r'authenticated'),
  userInteractionStarted._(r'user_interaction_started'),
  userInputStarted._(r'user_input_started'),
  userInteractionSummary._(r'user_interaction_summary'),
  verificationInactivityDetected._(r'verification_inactivity_detected'),
  requestMatched._(r'request_matched'),
  requestMatchFailed._(r'request_match_failed'),
  requestClaimParametersCaptured._(r'request_claim_parameters_captured'),
  requestClaimCreated._(r'request_claim_created'),
  requestClaimRetrying._(r'request_claim_retrying'),
  requestClaimCompleted._(r'request_claim_completed'),
  requestClaimRejected._(r'request_claim_rejected'),
  requestClaimFailed._(r'request_claim_failed'),
  verificationProofsCompleted._(r'verification_proofs_completed'),
  verificationResultSubmitting._(r'verification_result_submitting'),
  verificationResultSubmissionFailed._(r'verification_result_submission_failed'),
  verificationSuccess._(r'verification_success'),
  verificationRejected._(r'verification_rejected'),
  verificationError._(r'verification_error'),
  sessionExpired._(r'session_expired'),
  unknownDefaultOpenApi._(r'unknown_default_open_api'),
  ;

  /// Instantiate a new enum with the provided value.
  const VerificationEvent._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [VerificationEvent] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static VerificationEvent? fromJson(dynamic value) => VerificationEventTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [VerificationEvent]
  /// that were successfully decoded from the passed [JSON][json].
  static List<VerificationEvent> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationEvent>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationEvent.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [VerificationEvent] to String,
/// and [decode] dynamic data back to [VerificationEvent].
class VerificationEventTypeTransformer {
  factory VerificationEventTypeTransformer() => _instance ??= const VerificationEventTypeTransformer._();

  const VerificationEventTypeTransformer._();

  /// Encodes this enum as a value suitable for JSON.
  String encode(VerificationEvent data) => data._value;

  /// Returns the instance of [VerificationEvent] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  VerificationEvent? decode(dynamic data, {bool allowNull = true}) {
    if (data is VerificationEvent) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'billing_required':
          return VerificationEvent.billingRequired;
        case r'session_pending':
          return VerificationEvent.sessionPending;
        case r'verification_client_opened':
          return VerificationEvent.verificationClientOpened;
        case r'verification_client_ready':
          return VerificationEvent.verificationClientReady;
        case r'verification_client_warning':
          return VerificationEvent.verificationClientWarning;
        case r'verification_client_visibility_shown':
          return VerificationEvent.verificationClientVisibilityShown;
        case r'verification_client_visibility_hidden':
          return VerificationEvent.verificationClientVisibilityHidden;
        case r'verification_diagnostics_mode_changed':
          return VerificationEvent.verificationDiagnosticsModeChanged;
        case r'verification_cancelled':
          return VerificationEvent.verificationCancelled;
        case r'consent_viewed':
          return VerificationEvent.consentViewed;
        case r'consent_scrolled':
          return VerificationEvent.consentScrolled;
        case r'consent_agreed':
          return VerificationEvent.consentAgreed;
        case r'verification_browser_started':
          return VerificationEvent.verificationBrowserStarted;
        case r'verification_browser_ready':
          return VerificationEvent.verificationBrowserReady;
        case r'verification_browser_reconnect_started':
          return VerificationEvent.verificationBrowserReconnectStarted;
        case r'verification_browser_reconnected':
          return VerificationEvent.verificationBrowserReconnected;
        case r'verification_browser_failed':
          return VerificationEvent.verificationBrowserFailed;
        case r'verification_provider_started':
          return VerificationEvent.verificationProviderStarted;
        case r'provider_config':
          return VerificationEvent.providerConfig;
        case r'provider_script_log':
          return VerificationEvent.providerScriptLog;
        case r'network_request_observed':
          return VerificationEvent.networkRequestObserved;
        case r'verification_page_ready':
          return VerificationEvent.verificationPageReady;
        case r'verification_request_interceptor_ready':
          return VerificationEvent.verificationRequestInterceptorReady;
        case r'verification_provider_completed':
          return VerificationEvent.verificationProviderCompleted;
        case r'auth_required':
          return VerificationEvent.authRequired;
        case r'auth_submitted':
          return VerificationEvent.authSubmitted;
        case r'auth_challenge_remains':
          return VerificationEvent.authChallengeRemains;
        case r'auth_rejected':
          return VerificationEvent.authRejected;
        case r'auth_submission_failed':
          return VerificationEvent.authSubmissionFailed;
        case r'auth_challenge_completed':
          return VerificationEvent.authChallengeCompleted;
        case r'auth_gate_not_detected':
          return VerificationEvent.authGateNotDetected;
        case r'authenticated':
          return VerificationEvent.authenticated;
        case r'user_interaction_started':
          return VerificationEvent.userInteractionStarted;
        case r'user_input_started':
          return VerificationEvent.userInputStarted;
        case r'user_interaction_summary':
          return VerificationEvent.userInteractionSummary;
        case r'verification_inactivity_detected':
          return VerificationEvent.verificationInactivityDetected;
        case r'request_matched':
          return VerificationEvent.requestMatched;
        case r'request_match_failed':
          return VerificationEvent.requestMatchFailed;
        case r'request_claim_parameters_captured':
          return VerificationEvent.requestClaimParametersCaptured;
        case r'request_claim_created':
          return VerificationEvent.requestClaimCreated;
        case r'request_claim_retrying':
          return VerificationEvent.requestClaimRetrying;
        case r'request_claim_completed':
          return VerificationEvent.requestClaimCompleted;
        case r'request_claim_rejected':
          return VerificationEvent.requestClaimRejected;
        case r'request_claim_failed':
          return VerificationEvent.requestClaimFailed;
        case r'verification_proofs_completed':
          return VerificationEvent.verificationProofsCompleted;
        case r'verification_result_submitting':
          return VerificationEvent.verificationResultSubmitting;
        case r'verification_result_submission_failed':
          return VerificationEvent.verificationResultSubmissionFailed;
        case r'verification_success':
          return VerificationEvent.verificationSuccess;
        case r'verification_rejected':
          return VerificationEvent.verificationRejected;
        case r'verification_error':
          return VerificationEvent.verificationError;
        case r'session_expired':
          return VerificationEvent.sessionExpired;
        case r'unknown_default_open_api':
          return VerificationEvent.unknownDefaultOpenApi;
        default:
          return VerificationEvent.unknownDefaultOpenApi;
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static VerificationEventTypeTransformer? _instance;
}
