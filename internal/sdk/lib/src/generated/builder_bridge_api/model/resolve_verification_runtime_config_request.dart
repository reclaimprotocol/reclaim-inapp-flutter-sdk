//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ResolveVerificationRuntimeConfigRequest {
  /// Returns a new [ResolveVerificationRuntimeConfigRequest] instance.
  ResolveVerificationRuntimeConfigRequest({
    this.claimantClientId = const Optional.absent(),
    this.clientVersion = const Optional.absent(),
  });

  /// The claimant's stable, client-generated id — the same value reported to PatchVerificationClaimant. It is the subject a percentage rollout buckets on, which is what keeps a claimant in one cohort across retries and new sessions. First write wins.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> claimantClientId;

  /// The Verification Client's own build, for rules targeting a specific version. Self-asserted and unauthenticated. First write wins.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> clientVersion;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ResolveVerificationRuntimeConfigRequest &&
          other.claimantClientId == claimantClientId &&
          other.clientVersion == clientVersion;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (claimantClientId == null ? 0 : claimantClientId!.hashCode) +
      (clientVersion == null ? 0 : clientVersion!.hashCode);

  @override
  String toString() =>
      'ResolveVerificationRuntimeConfigRequest[claimantClientId=$claimantClientId, clientVersion=$clientVersion]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.claimantClientId.isPresent) {
      final value = this.claimantClientId.value;
      json[r'claimantClientId'] = value;
    }
    if (this.clientVersion.isPresent) {
      final value = this.clientVersion.value;
      json[r'clientVersion'] = value;
    }
    return json;
  }

  /// Clones this instance of [ResolveVerificationRuntimeConfigRequest] and returns a new one where some of the
  /// properties have changed.
  ResolveVerificationRuntimeConfigRequest copyWith({
    Optional<String?>? claimantClientId,
    Optional<String?>? clientVersion,
  }) =>
      ResolveVerificationRuntimeConfigRequest(
        claimantClientId: claimantClientId ?? this.claimantClientId,
        clientVersion: clientVersion ?? this.clientVersion,
      );

  /// Returns a new [ResolveVerificationRuntimeConfigRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ResolveVerificationRuntimeConfigRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return ResolveVerificationRuntimeConfigRequest(
        claimantClientId: json.containsKey(r'claimantClientId')
            ? Optional.present(mapValueOfType<String>(json, r'claimantClientId'))
            : const Optional.absent(),
        clientVersion: json.containsKey(r'clientVersion')
            ? Optional.present(mapValueOfType<String>(json, r'clientVersion'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ResolveVerificationRuntimeConfigRequest> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ResolveVerificationRuntimeConfigRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ResolveVerificationRuntimeConfigRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ResolveVerificationRuntimeConfigRequest> mapFromJson(dynamic json) {
    final map = <String, ResolveVerificationRuntimeConfigRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ResolveVerificationRuntimeConfigRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ResolveVerificationRuntimeConfigRequest-objects as value to a dart map
  static Map<String, List<ResolveVerificationRuntimeConfigRequest>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ResolveVerificationRuntimeConfigRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ResolveVerificationRuntimeConfigRequest.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{};
}
