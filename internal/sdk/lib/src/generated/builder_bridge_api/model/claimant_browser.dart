//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ClaimantBrowser {
  /// Returns a new [ClaimantBrowser] instance.
  ClaimantBrowser({
    this.name = const Optional.absent(),
    this.version = const Optional.absent(),
    this.userAgent = const Optional.absent(),
    this.userAgentData = const Optional.absent(),
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> name;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> version;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> userAgent;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<ClaimantUserAgentData?> userAgentData;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClaimantBrowser &&
          other.name == name &&
          other.version == version &&
          other.userAgent == userAgent &&
          other.userAgentData == userAgentData;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (name == null ? 0 : name!.hashCode) +
      (version == null ? 0 : version!.hashCode) +
      (userAgent == null ? 0 : userAgent!.hashCode) +
      (userAgentData == null ? 0 : userAgentData!.hashCode);

  @override
  String toString() =>
      'ClaimantBrowser[name=$name, version=$version, userAgent=$userAgent, userAgentData=$userAgentData]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.name.isPresent) {
      final value = this.name.value;
      json[r'name'] = value;
    }
    if (this.version.isPresent) {
      final value = this.version.value;
      json[r'version'] = value;
    }
    if (this.userAgent.isPresent) {
      final value = this.userAgent.value;
      json[r'userAgent'] = value;
    }
    if (this.userAgentData.isPresent) {
      final value = this.userAgentData.value;
      json[r'userAgentData'] = value;
    }
    return json;
  }

  /// Clones this instance of [ClaimantBrowser] and returns a new one where some of the
  /// properties have changed.
  ClaimantBrowser copyWith({
    Optional<String?>? name,
    Optional<String?>? version,
    Optional<String?>? userAgent,
    Optional<ClaimantUserAgentData?>? userAgentData,
  }) =>
      ClaimantBrowser(
        name: name ?? this.name,
        version: version ?? this.version,
        userAgent: userAgent ?? this.userAgent,
        userAgentData: userAgentData ?? this.userAgentData,
      );

  /// Returns a new [ClaimantBrowser] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimantBrowser? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return ClaimantBrowser(
        name: json.containsKey(r'name')
            ? Optional.present(mapValueOfType<String>(json, r'name'))
            : const Optional.absent(),
        version: json.containsKey(r'version')
            ? Optional.present(mapValueOfType<String>(json, r'version'))
            : const Optional.absent(),
        userAgent: json.containsKey(r'userAgent')
            ? Optional.present(mapValueOfType<String>(json, r'userAgent'))
            : const Optional.absent(),
        userAgentData: json.containsKey(r'userAgentData')
            ? Optional.present(ClaimantUserAgentData.fromJson(json[r'userAgentData']))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ClaimantBrowser> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ClaimantBrowser>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimantBrowser.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimantBrowser> mapFromJson(dynamic json) {
    final map = <String, ClaimantBrowser>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimantBrowser.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimantBrowser-objects as value to a dart map
  static Map<String, List<ClaimantBrowser>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ClaimantBrowser>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimantBrowser.listFromJson(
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
