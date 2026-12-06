//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ClaimantDetailsRequest {
  /// Returns a new [ClaimantDetailsRequest] instance.
  ClaimantDetailsRequest({
    required this.claimantClientId,
    this.claimantId = const Optional.absent(),
    this.collectedAt = const Optional.absent(),
    this.apiClient = const Optional.absent(),
    this.locale = const Optional.absent(),
    this.httpUserAgent = const Optional.absent(),
    this.client = const Optional.present(const {}),
    this.device = const Optional.present(const {}),
    this.operatingSystem = const Optional.present(const {}),
    this.browser = const Optional.absent(),
    this.viewport = const Optional.absent(),
    this.display = const Optional.absent(),
    this.network = const Optional.absent(),
    this.metadata = const Optional.present(const {}),
  });

  /// Verification Client installation identifier. The Builder also stores it in the session's dedicated claimantClientId field.
  final String claimantClientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> claimantId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<DateTime?> collectedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> apiClient;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> locale;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> httpUserAgent;

  final Optional<Map<String, Object>?> client;

  final Optional<Map<String, Object>?> device;

  final Optional<Map<String, Object>?> operatingSystem;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<ClaimantBrowser?> browser;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<ClaimantDimensions?> viewport;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<ClaimantDimensions?> display;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<ClaimantDetailsRequestNetwork?> network;

  final Optional<Map<String, Object>?> metadata;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClaimantDetailsRequest &&
          other.claimantClientId == claimantClientId &&
          other.claimantId == claimantId &&
          other.collectedAt == collectedAt &&
          other.apiClient == apiClient &&
          other.locale == locale &&
          other.httpUserAgent == httpUserAgent &&
          _deepEquality.equals(other.client, client) &&
          _deepEquality.equals(other.device, device) &&
          _deepEquality.equals(other.operatingSystem, operatingSystem) &&
          other.browser == browser &&
          other.viewport == viewport &&
          other.display == display &&
          other.network == network &&
          _deepEquality.equals(other.metadata, metadata);

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (claimantClientId.hashCode) +
      (claimantId == null ? 0 : claimantId!.hashCode) +
      (collectedAt == null ? 0 : collectedAt!.hashCode) +
      (apiClient == null ? 0 : apiClient!.hashCode) +
      (locale == null ? 0 : locale!.hashCode) +
      (httpUserAgent == null ? 0 : httpUserAgent!.hashCode) +
      (client.hashCode) +
      (device.hashCode) +
      (operatingSystem.hashCode) +
      (browser == null ? 0 : browser!.hashCode) +
      (viewport == null ? 0 : viewport!.hashCode) +
      (display == null ? 0 : display!.hashCode) +
      (network == null ? 0 : network!.hashCode) +
      (metadata.hashCode);

  @override
  String toString() =>
      'ClaimantDetailsRequest[claimantClientId=$claimantClientId, claimantId=$claimantId, collectedAt=$collectedAt, apiClient=$apiClient, locale=$locale, httpUserAgent=$httpUserAgent, client=$client, device=$device, operatingSystem=$operatingSystem, browser=$browser, viewport=$viewport, display=$display, network=$network, metadata=$metadata]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'claimantClientId'] = this.claimantClientId;
    if (this.claimantId.isPresent) {
      final value = this.claimantId.value;
      json[r'claimantId'] = value;
    }
    if (this.collectedAt.isPresent) {
      final value = this.collectedAt.value;
      json[r'collectedAt'] = value == null ? null : value.toUtc().toIso8601String();
    }
    if (this.apiClient.isPresent) {
      final value = this.apiClient.value;
      json[r'apiClient'] = value;
    }
    if (this.locale.isPresent) {
      final value = this.locale.value;
      json[r'locale'] = value;
    }
    if (this.httpUserAgent.isPresent) {
      final value = this.httpUserAgent.value;
      json[r'httpUserAgent'] = value;
    }
    if (this.client.isPresent) {
      final value = this.client.value;
      json[r'client'] = value;
    }
    if (this.device.isPresent) {
      final value = this.device.value;
      json[r'device'] = value;
    }
    if (this.operatingSystem.isPresent) {
      final value = this.operatingSystem.value;
      json[r'operatingSystem'] = value;
    }
    if (this.browser.isPresent) {
      final value = this.browser.value;
      json[r'browser'] = value;
    }
    if (this.viewport.isPresent) {
      final value = this.viewport.value;
      json[r'viewport'] = value;
    }
    if (this.display.isPresent) {
      final value = this.display.value;
      json[r'display'] = value;
    }
    if (this.network.isPresent) {
      final value = this.network.value;
      json[r'network'] = value;
    }
    if (this.metadata.isPresent) {
      final value = this.metadata.value;
      json[r'metadata'] = value;
    }
    return json;
  }

  /// Clones this instance of [ClaimantDetailsRequest] and returns a new one where some of the
  /// properties have changed.
  ClaimantDetailsRequest copyWith({
    String? claimantClientId,
    Optional<String?>? claimantId,
    Optional<DateTime?>? collectedAt,
    Optional<String?>? apiClient,
    Optional<String?>? locale,
    Optional<String?>? httpUserAgent,
    Optional<Map<String, Object>?>? client,
    Optional<Map<String, Object>?>? device,
    Optional<Map<String, Object>?>? operatingSystem,
    Optional<ClaimantBrowser?>? browser,
    Optional<ClaimantDimensions?>? viewport,
    Optional<ClaimantDimensions?>? display,
    Optional<ClaimantDetailsRequestNetwork?>? network,
    Optional<Map<String, Object>?>? metadata,
  }) =>
      ClaimantDetailsRequest(
        claimantClientId: claimantClientId ?? this.claimantClientId,
        claimantId: claimantId ?? this.claimantId,
        collectedAt: collectedAt ?? this.collectedAt,
        apiClient: apiClient ?? this.apiClient,
        locale: locale ?? this.locale,
        httpUserAgent: httpUserAgent ?? this.httpUserAgent,
        client: client ?? this.client,
        device: device ?? this.device,
        operatingSystem: operatingSystem ?? this.operatingSystem,
        browser: browser ?? this.browser,
        viewport: viewport ?? this.viewport,
        display: display ?? this.display,
        network: network ?? this.network,
        metadata: metadata ?? this.metadata,
      );

  /// Returns a new [ClaimantDetailsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimantDetailsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'claimantClientId'),
            'Required key "ClaimantDetailsRequest[claimantClientId]" is missing from JSON.');
        assert(json[r'claimantClientId'] != null,
            'Required key "ClaimantDetailsRequest[claimantClientId]" has a null value in JSON.');
        return true;
      }());

      return ClaimantDetailsRequest(
        claimantClientId: mapValueOfType<String>(json, r'claimantClientId')!,
        claimantId: json.containsKey(r'claimantId')
            ? Optional.present(mapValueOfType<String>(json, r'claimantId'))
            : const Optional.absent(),
        collectedAt: json.containsKey(r'collectedAt')
            ? Optional.present(mapDateTime(json, r'collectedAt', r''))
            : const Optional.absent(),
        apiClient: json.containsKey(r'apiClient')
            ? Optional.present(mapValueOfType<String>(json, r'apiClient'))
            : const Optional.absent(),
        locale: json.containsKey(r'locale')
            ? Optional.present(mapValueOfType<String>(json, r'locale'))
            : const Optional.absent(),
        httpUserAgent: json.containsKey(r'httpUserAgent')
            ? Optional.present(mapValueOfType<String>(json, r'httpUserAgent'))
            : const Optional.absent(),
        client: json.containsKey(r'client')
            ? Optional.present(mapCastOfType<String, Object>(json, r'client'))
            : const Optional.absent(),
        device: json.containsKey(r'device')
            ? Optional.present(mapCastOfType<String, Object>(json, r'device'))
            : const Optional.absent(),
        operatingSystem: json.containsKey(r'operatingSystem')
            ? Optional.present(mapCastOfType<String, Object>(json, r'operatingSystem'))
            : const Optional.absent(),
        browser: json.containsKey(r'browser')
            ? Optional.present(ClaimantBrowser.fromJson(json[r'browser']))
            : const Optional.absent(),
        viewport: json.containsKey(r'viewport')
            ? Optional.present(ClaimantDimensions.fromJson(json[r'viewport']))
            : const Optional.absent(),
        display: json.containsKey(r'display')
            ? Optional.present(ClaimantDimensions.fromJson(json[r'display']))
            : const Optional.absent(),
        network: json.containsKey(r'network')
            ? Optional.present(ClaimantDetailsRequestNetwork.fromJson(json[r'network']))
            : const Optional.absent(),
        metadata: json.containsKey(r'metadata')
            ? Optional.present(mapCastOfType<String, Object>(json, r'metadata'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ClaimantDetailsRequest> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ClaimantDetailsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimantDetailsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimantDetailsRequest> mapFromJson(dynamic json) {
    final map = <String, ClaimantDetailsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimantDetailsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimantDetailsRequest-objects as value to a dart map
  static Map<String, List<ClaimantDetailsRequest>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ClaimantDetailsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimantDetailsRequest.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'claimantClientId',
  };
}
