//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class VerificationClientProviderResult {
  /// Returns a new [VerificationClientProviderResult] instance.
  VerificationClientProviderResult({
    required this.providerId,
    required this.resolvedVersion,
    this.requests = const [],
  });

  final String providerId;

  final String resolvedVersion;

  final List<VerificationClientRequestResult> requests;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationClientProviderResult &&
          other.providerId == providerId &&
          other.resolvedVersion == resolvedVersion &&
          _deepEquality.equals(other.requests, requests);

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (providerId.hashCode) + (resolvedVersion.hashCode) + (requests.hashCode);

  @override
  String toString() =>
      'VerificationClientProviderResult[providerId=$providerId, resolvedVersion=$resolvedVersion, requests=$requests]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'providerId'] = this.providerId;
    json[r'resolvedVersion'] = this.resolvedVersion;
    json[r'requests'] = this.requests;
    return json;
  }

  /// Clones this instance of [VerificationClientProviderResult] and returns a new one where some of the
  /// properties have changed.
  VerificationClientProviderResult copyWith({
    String? providerId,
    String? resolvedVersion,
    List<VerificationClientRequestResult>? requests,
  }) =>
      VerificationClientProviderResult(
        providerId: providerId ?? this.providerId,
        resolvedVersion: resolvedVersion ?? this.resolvedVersion,
        requests: requests ?? this.requests,
      );

  /// Returns a new [VerificationClientProviderResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerificationClientProviderResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'providerId'),
            'Required key "VerificationClientProviderResult[providerId]" is missing from JSON.');
        assert(json[r'providerId'] != null,
            'Required key "VerificationClientProviderResult[providerId]" has a null value in JSON.');
        assert(json.containsKey(r'resolvedVersion'),
            'Required key "VerificationClientProviderResult[resolvedVersion]" is missing from JSON.');
        assert(json[r'resolvedVersion'] != null,
            'Required key "VerificationClientProviderResult[resolvedVersion]" has a null value in JSON.');
        assert(json.containsKey(r'requests'),
            'Required key "VerificationClientProviderResult[requests]" is missing from JSON.');
        assert(json[r'requests'] != null,
            'Required key "VerificationClientProviderResult[requests]" has a null value in JSON.');
        return true;
      }());

      return VerificationClientProviderResult(
        providerId: mapValueOfType<String>(json, r'providerId')!,
        resolvedVersion: mapValueOfType<String>(json, r'resolvedVersion')!,
        requests: VerificationClientRequestResult.listFromJson(json[r'requests']),
      );
    }
    return null;
  }

  static List<VerificationClientProviderResult> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationClientProviderResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationClientProviderResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerificationClientProviderResult> mapFromJson(dynamic json) {
    final map = <String, VerificationClientProviderResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerificationClientProviderResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerificationClientProviderResult-objects as value to a dart map
  static Map<String, List<VerificationClientProviderResult>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<VerificationClientProviderResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerificationClientProviderResult.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'providerId',
    'resolvedVersion',
    'requests',
  };
}
