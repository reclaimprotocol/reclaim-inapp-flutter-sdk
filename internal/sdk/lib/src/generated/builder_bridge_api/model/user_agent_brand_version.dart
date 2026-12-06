//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class UserAgentBrandVersion {
  /// Returns a new [UserAgentBrandVersion] instance.
  UserAgentBrandVersion({
    required this.brand,
    required this.version,
  });

  final String brand;

  final String version;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is UserAgentBrandVersion && other.brand == brand && other.version == version;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (brand.hashCode) + (version.hashCode);

  @override
  String toString() => 'UserAgentBrandVersion[brand=$brand, version=$version]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'brand'] = this.brand;
    json[r'version'] = this.version;
    return json;
  }

  /// Clones this instance of [UserAgentBrandVersion] and returns a new one where some of the
  /// properties have changed.
  UserAgentBrandVersion copyWith({
    String? brand,
    String? version,
  }) =>
      UserAgentBrandVersion(
        brand: brand ?? this.brand,
        version: version ?? this.version,
      );

  /// Returns a new [UserAgentBrandVersion] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UserAgentBrandVersion? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'brand'), 'Required key "UserAgentBrandVersion[brand]" is missing from JSON.');
        assert(json[r'brand'] != null, 'Required key "UserAgentBrandVersion[brand]" has a null value in JSON.');
        assert(json.containsKey(r'version'), 'Required key "UserAgentBrandVersion[version]" is missing from JSON.');
        assert(json[r'version'] != null, 'Required key "UserAgentBrandVersion[version]" has a null value in JSON.');
        return true;
      }());

      return UserAgentBrandVersion(
        brand: mapValueOfType<String>(json, r'brand')!,
        version: mapValueOfType<String>(json, r'version')!,
      );
    }
    return null;
  }

  static List<UserAgentBrandVersion> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <UserAgentBrandVersion>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UserAgentBrandVersion.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UserAgentBrandVersion> mapFromJson(dynamic json) {
    final map = <String, UserAgentBrandVersion>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UserAgentBrandVersion.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UserAgentBrandVersion-objects as value to a dart map
  static Map<String, List<UserAgentBrandVersion>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<UserAgentBrandVersion>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UserAgentBrandVersion.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'brand',
    'version',
  };
}
