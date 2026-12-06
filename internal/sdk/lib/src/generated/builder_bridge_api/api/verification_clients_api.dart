//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class VerificationClientsApi {
  VerificationClientsApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Bootstrap a Builder-mode Verification Client
  ///
  /// Returns the immutable session snapshot and its resolved provider recipes in one request. This is the entry point for claimant-facing `api=2` clients. It is served directly by Builder; legacy clients keep using the legacy backend. The registered `x-reclaim-vc-id` must match the client selected when the session was created.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  Future<Response> bootstrapVerificationClientWithHttpInfo(
    String sessionId, {
    Future<void>? abortTrigger,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/verifications/sessions/{sessionId}/bootstrap'.replaceAll('{sessionId}', Uri.encodeComponent(sessionId));

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];

    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Bootstrap a Builder-mode Verification Client
  ///
  /// Returns the immutable session snapshot and its resolved provider recipes in one request. This is the entry point for claimant-facing `api=2` clients. It is served directly by Builder; legacy clients keep using the legacy backend. The registered `x-reclaim-vc-id` must match the client selected when the session was created.
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  Future<void> bootstrapVerificationClient(
    String sessionId, {
    Future<void>? abortTrigger,
  }) async {
    final response = await bootstrapVerificationClientWithHttpInfo(
      sessionId,
      abortTrigger: abortTrigger,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Create session-bound attestor authorization
  ///
  /// Creates the legacy-compatible attestor authorization for this Builder session when `ATTESTOR_AUTH_PRIVATE_KEY` is configured. The request accepts no application secret or provider signature. An empty response means attestor authorization is disabled for this deployment.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [Map<String, Object?>] requestBody:
  Future<Response> createVerificationAttestorAuthWithHttpInfo(
    String sessionId, {
    Map<String, Object?>? requestBody,
    Future<void>? abortTrigger,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/verifications/sessions/{sessionId}/attestor-auth'.replaceAll('{sessionId}', Uri.encodeComponent(sessionId));

    // ignore: prefer_final_locals
    Object? postBody = requestBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Create session-bound attestor authorization
  ///
  /// Creates the legacy-compatible attestor authorization for this Builder session when `ATTESTOR_AUTH_PRIVATE_KEY` is configured. The request accepts no application secret or provider signature. An empty response means attestor authorization is disabled for this deployment.
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [Map<String, Object?>] requestBody:
  Future<String?> createVerificationAttestorAuth(
    String sessionId, {
    Map<String, Object?>? requestBody,
    Future<void>? abortTrigger,
  }) async {
    final response = await createVerificationAttestorAuthWithHttpInfo(
      sessionId,
      requestBody: requestBody,
      abortTrigger: abortTrigger,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'String',
      ) as String;
    }
    return null;
  }

  /// Update claimant details
  ///
  /// Updates the session's latest diagnostic claimant and device snapshot. The Builder captures the request's Reclaim client headers, HTTP user agent, and peer IP separately from client-reported values. These details never affect proof validity. The x-reclaim-vc-id must match the registered Verification Client selected at session creation. `claimantDetails.network` (the claimant's IP addresses) is stored only when the session's `diagnostics` field is true — see ClaimantDetails.network.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [ClaimantDetailsRequest] body (required):
  Future<Response> patchVerificationClaimantWithHttpInfo(
    String sessionId,
    ClaimantDetailsRequest body, {
    Future<void>? abortTrigger,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/verifications/sessions/{sessionId}/claimant'.replaceAll('{sessionId}', Uri.encodeComponent(sessionId));

    // ignore: prefer_final_locals
    Object? postBody = body;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Update claimant details
  ///
  /// Updates the session's latest diagnostic claimant and device snapshot. The Builder captures the request's Reclaim client headers, HTTP user agent, and peer IP separately from client-reported values. These details never affect proof validity. The x-reclaim-vc-id must match the registered Verification Client selected at session creation. `claimantDetails.network` (the claimant's IP addresses) is stored only when the session's `diagnostics` field is true — see ClaimantDetails.network.
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [ClaimantDetailsRequest] body (required):
  Future<void> patchVerificationClaimant(
    String sessionId,
    ClaimantDetailsRequest body, {
    Future<void>? abortTrigger,
  }) async {
    final response = await patchVerificationClaimantWithHttpInfo(
      sessionId,
      body,
      abortTrigger: abortTrigger,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Report a verification status event
  ///
  /// Used by the session's Verification Client, identified by the `x-reclaim-vc-id` header, to report status pings (opened, ready, per-request progress, and terminal events). Never carries the proof — the signed result is submitted via the result endpoint.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [ReportEventRequest] reportEventRequest (required):
  Future<Response> reportVerificationEventWithHttpInfo(
    String sessionId,
    ReportEventRequest reportEventRequest, {
    Future<void>? abortTrigger,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/verifications/sessions/{sessionId}/events'.replaceAll('{sessionId}', Uri.encodeComponent(sessionId));

    // ignore: prefer_final_locals
    Object? postBody = reportEventRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Report a verification status event
  ///
  /// Used by the session's Verification Client, identified by the `x-reclaim-vc-id` header, to report status pings (opened, ready, per-request progress, and terminal events). Never carries the proof — the signed result is submitted via the result endpoint.
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [ReportEventRequest] reportEventRequest (required):
  Future<VerificationEventRecord?> reportVerificationEvent(
    String sessionId,
    ReportEventRequest reportEventRequest, {
    Future<void>? abortTrigger,
  }) async {
    final response = await reportVerificationEventWithHttpInfo(
      sessionId,
      reportEventRequest,
      abortTrigger: abortTrigger,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'VerificationEventRecord',
      ) as VerificationEventRecord;
    }
    return null;
  }

  /// Report client inputs and read the session's feature configuration
  ///
  /// Binds the inputs a Verification Client only learns at runtime — the claimant it is serving, and its own build — and returns this session's feature configuration. Call it once, after bootstrap, when the claimant is actually in front of the client. Feature flag rules may target a client version or roll out to a percentage of claimants; neither can be evaluated when the session is created, because neither exists yet. Both inputs are first-write-wins, and the configuration is recomputed only when one of them actually changes. Calling again with the same inputs returns the stored document unchanged, so this is safe to retry and a flag edited in the meantime cannot alter a verification already under way. The registered `x-reclaim-vc-id` must match the client selected when the session was created.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [ResolveVerificationRuntimeConfigRequest] resolveVerificationRuntimeConfigRequest (required):
  Future<Response> resolveVerificationRuntimeConfigWithHttpInfo(
    String sessionId,
    ResolveVerificationRuntimeConfigRequest resolveVerificationRuntimeConfigRequest, {
    Future<void>? abortTrigger,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/verifications/sessions/{sessionId}/runtime-config'.replaceAll('{sessionId}', Uri.encodeComponent(sessionId));

    // ignore: prefer_final_locals
    Object? postBody = resolveVerificationRuntimeConfigRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Report client inputs and read the session's feature configuration
  ///
  /// Binds the inputs a Verification Client only learns at runtime — the claimant it is serving, and its own build — and returns this session's feature configuration. Call it once, after bootstrap, when the claimant is actually in front of the client. Feature flag rules may target a client version or roll out to a percentage of claimants; neither can be evaluated when the session is created, because neither exists yet. Both inputs are first-write-wins, and the configuration is recomputed only when one of them actually changes. Calling again with the same inputs returns the stored document unchanged, so this is safe to retry and a flag edited in the meantime cannot alter a verification already under way. The registered `x-reclaim-vc-id` must match the client selected when the session was created.
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [ResolveVerificationRuntimeConfigRequest] resolveVerificationRuntimeConfigRequest (required):
  Future<VerificationRuntimeConfig?> resolveVerificationRuntimeConfig(
    String sessionId,
    ResolveVerificationRuntimeConfigRequest resolveVerificationRuntimeConfigRequest, {
    Future<void>? abortTrigger,
  }) async {
    final response = await resolveVerificationRuntimeConfigWithHttpInfo(
      sessionId,
      resolveVerificationRuntimeConfigRequest,
      abortTrigger: abortTrigger,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'VerificationRuntimeConfig',
      ) as VerificationRuntimeConfig;
    }
    return null;
  }

  /// Submit exact proofs as a managed Builder result
  ///
  /// Accepts exact `Proof` objects from a claimant-facing `api=2` client. Builder atomically records the first terminal outcome, checks it against the submitted status, signs the outer Builder JWS with its managed key, optionally encrypts it for matching callback subscriptions, and enqueues delivery. Retrying the same terminal outcome is idempotent. This is the only result-submission endpoint; Verification Clients never receive signing or encryption keys. Before it accepts a `success` result, Builder verifies every proof with the same trust a default `@reclaimprotocol/client` consumer uses: Builder's attestor addresses and image digests, the session recipe's provider hashes, and the session binding. If a proof fails, Builder records the session as a terminal `error` with a `problem` whose `reasonCode` is `invalid-proof`, enqueues the `verification_error` delivery, and returns `422`. Don't retry a `422`; the session is already terminal.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [SubmitVerificationClientResultRequest] submitVerificationClientResultRequest (required):
  Future<Response> submitVerificationClientResultWithHttpInfo(
    String sessionId,
    SubmitVerificationClientResultRequest submitVerificationClientResultRequest, {
    Future<void>? abortTrigger,
  }) async {
    // ignore: prefer_const_declarations
    final path =
        r'/verifications/sessions/{sessionId}/results'.replaceAll('{sessionId}', Uri.encodeComponent(sessionId));

    // ignore: prefer_final_locals
    Object? postBody = submitVerificationClientResultRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];

    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
      abortTrigger: abortTrigger,
    );
  }

  /// Submit exact proofs as a managed Builder result
  ///
  /// Accepts exact `Proof` objects from a claimant-facing `api=2` client. Builder atomically records the first terminal outcome, checks it against the submitted status, signs the outer Builder JWS with its managed key, optionally encrypts it for matching callback subscriptions, and enqueues delivery. Retrying the same terminal outcome is idempotent. This is the only result-submission endpoint; Verification Clients never receive signing or encryption keys. Before it accepts a `success` result, Builder verifies every proof with the same trust a default `@reclaimprotocol/client` consumer uses: Builder's attestor addresses and image digests, the session recipe's provider hashes, and the session binding. If a proof fails, Builder records the session as a terminal `error` with a `problem` whose `reasonCode` is `invalid-proof`, enqueues the `verification_error` delivery, and returns `422`. Don't retry a `422`; the session is already terminal.
  ///
  /// Parameters:
  ///
  /// * [String] sessionId (required):
  ///
  /// * [SubmitVerificationClientResultRequest] submitVerificationClientResultRequest (required):
  Future<SubmitVerificationClientResult202Response?> submitVerificationClientResult(
    String sessionId,
    SubmitVerificationClientResultRequest submitVerificationClientResultRequest, {
    Future<void>? abortTrigger,
  }) async {
    final response = await submitVerificationClientResultWithHttpInfo(
      sessionId,
      submitVerificationClientResultRequest,
      abortTrigger: abortTrigger,
    );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(
        await _decodeBodyBytes(response),
        'SubmitVerificationClientResult202Response',
      ) as SubmitVerificationClientResult202Response;
    }
    return null;
  }
}
