//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class SubmitVerificationClientResultRequestProblemAllOfProofsInner {
  /// Returns a new [SubmitVerificationClientResultRequestProblemAllOfProofsInner] instance.
  SubmitVerificationClientResultRequestProblemAllOfProofsInner({
    this.providerId = const Optional.absent(),
    this.resolvedVersion = const Optional.absent(),
    this.requestIds = const Optional.present(const []),
    this.reason = const Optional.absent(),
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> providerId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> resolvedVersion;

  final Optional<List<String>?> requestIds;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> reason;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubmitVerificationClientResultRequestProblemAllOfProofsInner &&
          other.providerId == providerId &&
          other.resolvedVersion == resolvedVersion &&
          _deepEquality.equals(other.requestIds, requestIds) &&
          other.reason == reason;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (providerId == null ? 0 : providerId!.hashCode) +
      (resolvedVersion == null ? 0 : resolvedVersion!.hashCode) +
      (requestIds.hashCode) +
      (reason == null ? 0 : reason!.hashCode);

  @override
  String toString() =>
      'SubmitVerificationClientResultRequestProblemAllOfProofsInner[providerId=$providerId, resolvedVersion=$resolvedVersion, requestIds=$requestIds, reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.providerId.isPresent) {
      final value = this.providerId.value;
      json[r'providerId'] = value;
    }
    if (this.resolvedVersion.isPresent) {
      final value = this.resolvedVersion.value;
      json[r'resolvedVersion'] = value;
    }
    if (this.requestIds.isPresent) {
      final value = this.requestIds.value;
      json[r'requestIds'] = value;
    }
    if (this.reason.isPresent) {
      final value = this.reason.value;
      json[r'reason'] = value;
    }
    return json;
  }

  /// Clones this instance of [SubmitVerificationClientResultRequestProblemAllOfProofsInner] and returns a new one where some of the
  /// properties have changed.
  SubmitVerificationClientResultRequestProblemAllOfProofsInner copyWith({
    Optional<String?>? providerId,
    Optional<String?>? resolvedVersion,
    Optional<List<String>?>? requestIds,
    Optional<String?>? reason,
  }) =>
      SubmitVerificationClientResultRequestProblemAllOfProofsInner(
        providerId: providerId ?? this.providerId,
        resolvedVersion: resolvedVersion ?? this.resolvedVersion,
        requestIds: requestIds ?? this.requestIds,
        reason: reason ?? this.reason,
      );

  /// Returns a new [SubmitVerificationClientResultRequestProblemAllOfProofsInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SubmitVerificationClientResultRequestProblemAllOfProofsInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return SubmitVerificationClientResultRequestProblemAllOfProofsInner(
        providerId: json.containsKey(r'providerId')
            ? Optional.present(mapValueOfType<String>(json, r'providerId'))
            : const Optional.absent(),
        resolvedVersion: json.containsKey(r'resolvedVersion')
            ? Optional.present(mapValueOfType<String>(json, r'resolvedVersion'))
            : const Optional.absent(),
        requestIds: json.containsKey(r'requestIds')
            ? Optional.present(json[r'requestIds'] is Iterable
                ? (json[r'requestIds'] as Iterable).cast<String>().toList(growable: false)
                : const [])
            : const Optional.absent(),
        reason: json.containsKey(r'reason')
            ? Optional.present(mapValueOfType<String>(json, r'reason'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<SubmitVerificationClientResultRequestProblemAllOfProofsInner> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <SubmitVerificationClientResultRequestProblemAllOfProofsInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubmitVerificationClientResultRequestProblemAllOfProofsInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SubmitVerificationClientResultRequestProblemAllOfProofsInner> mapFromJson(dynamic json) {
    final map = <String, SubmitVerificationClientResultRequestProblemAllOfProofsInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SubmitVerificationClientResultRequestProblemAllOfProofsInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SubmitVerificationClientResultRequestProblemAllOfProofsInner-objects as value to a dart map
  static Map<String, List<SubmitVerificationClientResultRequestProblemAllOfProofsInner>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<SubmitVerificationClientResultRequestProblemAllOfProofsInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SubmitVerificationClientResultRequestProblemAllOfProofsInner.listFromJson(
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
