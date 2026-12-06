//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class VerificationRuntimeConfigInputs {
  /// Returns a new [VerificationRuntimeConfigInputs] instance.
  VerificationRuntimeConfigInputs({
    this.claimantClientId = const Optional.absent(),
    this.clientVersion = const Optional.absent(),
    this.operatingSystem = const Optional.absent(),
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> claimantClientId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> clientVersion;

  /// Normalized from ordinary claimant details. This is available whether or not diagnostics mode is enabled.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> operatingSystem;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationRuntimeConfigInputs &&
          other.claimantClientId == claimantClientId &&
          other.clientVersion == clientVersion &&
          other.operatingSystem == operatingSystem;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (claimantClientId == null ? 0 : claimantClientId!.hashCode) +
      (clientVersion == null ? 0 : clientVersion!.hashCode) +
      (operatingSystem == null ? 0 : operatingSystem!.hashCode);

  @override
  String toString() =>
      'VerificationRuntimeConfigInputs[claimantClientId=$claimantClientId, clientVersion=$clientVersion, operatingSystem=$operatingSystem]';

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
    if (this.operatingSystem.isPresent) {
      final value = this.operatingSystem.value;
      json[r'operatingSystem'] = value;
    }
    return json;
  }

  /// Clones this instance of [VerificationRuntimeConfigInputs] and returns a new one where some of the
  /// properties have changed.
  VerificationRuntimeConfigInputs copyWith({
    Optional<String?>? claimantClientId,
    Optional<String?>? clientVersion,
    Optional<String?>? operatingSystem,
  }) =>
      VerificationRuntimeConfigInputs(
        claimantClientId: claimantClientId ?? this.claimantClientId,
        clientVersion: clientVersion ?? this.clientVersion,
        operatingSystem: operatingSystem ?? this.operatingSystem,
      );

  /// Returns a new [VerificationRuntimeConfigInputs] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerificationRuntimeConfigInputs? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return VerificationRuntimeConfigInputs(
        claimantClientId: json.containsKey(r'claimantClientId')
            ? Optional.present(mapValueOfType<String>(json, r'claimantClientId'))
            : const Optional.absent(),
        clientVersion: json.containsKey(r'clientVersion')
            ? Optional.present(mapValueOfType<String>(json, r'clientVersion'))
            : const Optional.absent(),
        operatingSystem: json.containsKey(r'operatingSystem')
            ? Optional.present(mapValueOfType<String>(json, r'operatingSystem'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<VerificationRuntimeConfigInputs> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationRuntimeConfigInputs>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationRuntimeConfigInputs.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerificationRuntimeConfigInputs> mapFromJson(dynamic json) {
    final map = <String, VerificationRuntimeConfigInputs>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerificationRuntimeConfigInputs.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerificationRuntimeConfigInputs-objects as value to a dart map
  static Map<String, List<VerificationRuntimeConfigInputs>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<VerificationRuntimeConfigInputs>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerificationRuntimeConfigInputs.listFromJson(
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
