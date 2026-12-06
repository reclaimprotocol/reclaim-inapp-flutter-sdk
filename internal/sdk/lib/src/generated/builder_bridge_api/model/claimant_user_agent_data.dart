//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ClaimantUserAgentData {
  /// Returns a new [ClaimantUserAgentData] instance.
  ClaimantUserAgentData({
    this.architecture = const Optional.absent(),
    this.bitness = const Optional.absent(),
    this.brands = const Optional.present(const []),
    this.formFactors = const Optional.present(const []),
    this.fullVersionList = const Optional.present(const []),
    this.mobile = const Optional.absent(),
    this.model = const Optional.absent(),
    this.platform = const Optional.absent(),
    this.platformVersion = const Optional.absent(),
    this.uaFullVersion = const Optional.absent(),
    this.wow64 = const Optional.absent(),
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> architecture;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> bitness;

  final Optional<List<UserAgentBrandVersion>?> brands;

  final Optional<List<String>?> formFactors;

  final Optional<List<UserAgentBrandVersion>?> fullVersionList;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<bool?> mobile;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> model;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> platform;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> platformVersion;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> uaFullVersion;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<bool?> wow64;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClaimantUserAgentData &&
          other.architecture == architecture &&
          other.bitness == bitness &&
          _deepEquality.equals(other.brands, brands) &&
          _deepEquality.equals(other.formFactors, formFactors) &&
          _deepEquality.equals(other.fullVersionList, fullVersionList) &&
          other.mobile == mobile &&
          other.model == model &&
          other.platform == platform &&
          other.platformVersion == platformVersion &&
          other.uaFullVersion == uaFullVersion &&
          other.wow64 == wow64;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (architecture == null ? 0 : architecture!.hashCode) +
      (bitness == null ? 0 : bitness!.hashCode) +
      (brands.hashCode) +
      (formFactors.hashCode) +
      (fullVersionList.hashCode) +
      (mobile == null ? 0 : mobile!.hashCode) +
      (model == null ? 0 : model!.hashCode) +
      (platform == null ? 0 : platform!.hashCode) +
      (platformVersion == null ? 0 : platformVersion!.hashCode) +
      (uaFullVersion == null ? 0 : uaFullVersion!.hashCode) +
      (wow64 == null ? 0 : wow64!.hashCode);

  @override
  String toString() =>
      'ClaimantUserAgentData[architecture=$architecture, bitness=$bitness, brands=$brands, formFactors=$formFactors, fullVersionList=$fullVersionList, mobile=$mobile, model=$model, platform=$platform, platformVersion=$platformVersion, uaFullVersion=$uaFullVersion, wow64=$wow64]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.architecture.isPresent) {
      final value = this.architecture.value;
      json[r'architecture'] = value;
    }
    if (this.bitness.isPresent) {
      final value = this.bitness.value;
      json[r'bitness'] = value;
    }
    if (this.brands.isPresent) {
      final value = this.brands.value;
      json[r'brands'] = value;
    }
    if (this.formFactors.isPresent) {
      final value = this.formFactors.value;
      json[r'formFactors'] = value;
    }
    if (this.fullVersionList.isPresent) {
      final value = this.fullVersionList.value;
      json[r'fullVersionList'] = value;
    }
    if (this.mobile.isPresent) {
      final value = this.mobile.value;
      json[r'mobile'] = value;
    }
    if (this.model.isPresent) {
      final value = this.model.value;
      json[r'model'] = value;
    }
    if (this.platform.isPresent) {
      final value = this.platform.value;
      json[r'platform'] = value;
    }
    if (this.platformVersion.isPresent) {
      final value = this.platformVersion.value;
      json[r'platformVersion'] = value;
    }
    if (this.uaFullVersion.isPresent) {
      final value = this.uaFullVersion.value;
      json[r'uaFullVersion'] = value;
    }
    if (this.wow64.isPresent) {
      final value = this.wow64.value;
      json[r'wow64'] = value;
    }
    return json;
  }

  /// Clones this instance of [ClaimantUserAgentData] and returns a new one where some of the
  /// properties have changed.
  ClaimantUserAgentData copyWith({
    Optional<String?>? architecture,
    Optional<String?>? bitness,
    Optional<List<UserAgentBrandVersion>?>? brands,
    Optional<List<String>?>? formFactors,
    Optional<List<UserAgentBrandVersion>?>? fullVersionList,
    Optional<bool?>? mobile,
    Optional<String?>? model,
    Optional<String?>? platform,
    Optional<String?>? platformVersion,
    Optional<String?>? uaFullVersion,
    Optional<bool?>? wow64,
  }) =>
      ClaimantUserAgentData(
        architecture: architecture ?? this.architecture,
        bitness: bitness ?? this.bitness,
        brands: brands ?? this.brands,
        formFactors: formFactors ?? this.formFactors,
        fullVersionList: fullVersionList ?? this.fullVersionList,
        mobile: mobile ?? this.mobile,
        model: model ?? this.model,
        platform: platform ?? this.platform,
        platformVersion: platformVersion ?? this.platformVersion,
        uaFullVersion: uaFullVersion ?? this.uaFullVersion,
        wow64: wow64 ?? this.wow64,
      );

  /// Returns a new [ClaimantUserAgentData] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimantUserAgentData? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return ClaimantUserAgentData(
        architecture: json.containsKey(r'architecture')
            ? Optional.present(mapValueOfType<String>(json, r'architecture'))
            : const Optional.absent(),
        bitness: json.containsKey(r'bitness')
            ? Optional.present(mapValueOfType<String>(json, r'bitness'))
            : const Optional.absent(),
        brands: json.containsKey(r'brands')
            ? Optional.present(UserAgentBrandVersion.listFromJson(json[r'brands']))
            : const Optional.absent(),
        formFactors: json.containsKey(r'formFactors')
            ? Optional.present(json[r'formFactors'] is Iterable
                ? (json[r'formFactors'] as Iterable).cast<String>().toList(growable: false)
                : const [])
            : const Optional.absent(),
        fullVersionList: json.containsKey(r'fullVersionList')
            ? Optional.present(UserAgentBrandVersion.listFromJson(json[r'fullVersionList']))
            : const Optional.absent(),
        mobile: json.containsKey(r'mobile')
            ? Optional.present(mapValueOfType<bool>(json, r'mobile'))
            : const Optional.absent(),
        model: json.containsKey(r'model')
            ? Optional.present(mapValueOfType<String>(json, r'model'))
            : const Optional.absent(),
        platform: json.containsKey(r'platform')
            ? Optional.present(mapValueOfType<String>(json, r'platform'))
            : const Optional.absent(),
        platformVersion: json.containsKey(r'platformVersion')
            ? Optional.present(mapValueOfType<String>(json, r'platformVersion'))
            : const Optional.absent(),
        uaFullVersion: json.containsKey(r'uaFullVersion')
            ? Optional.present(mapValueOfType<String>(json, r'uaFullVersion'))
            : const Optional.absent(),
        wow64: json.containsKey(r'wow64')
            ? Optional.present(mapValueOfType<bool>(json, r'wow64'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ClaimantUserAgentData> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ClaimantUserAgentData>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimantUserAgentData.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimantUserAgentData> mapFromJson(dynamic json) {
    final map = <String, ClaimantUserAgentData>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimantUserAgentData.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimantUserAgentData-objects as value to a dart map
  static Map<String, List<ClaimantUserAgentData>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ClaimantUserAgentData>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimantUserAgentData.listFromJson(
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
