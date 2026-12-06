//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ClaimantDimensions {
  /// Returns a new [ClaimantDimensions] instance.
  ClaimantDimensions({
    required this.width,
    required this.height,
    required this.unit,
  });

  /// Minimum value: 0
  /// Maximum value: 100000
  final int width;

  /// Minimum value: 0
  /// Maximum value: 100000
  final int height;

  final ClaimantDimensionsUnitEnum unit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClaimantDimensions && other.width == width && other.height == height && other.unit == unit;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (width.hashCode) + (height.hashCode) + (unit.hashCode);

  @override
  String toString() => 'ClaimantDimensions[width=$width, height=$height, unit=$unit]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'width'] = this.width;
    json[r'height'] = this.height;
    json[r'unit'] = this.unit;
    return json;
  }

  /// Clones this instance of [ClaimantDimensions] and returns a new one where some of the
  /// properties have changed.
  ClaimantDimensions copyWith({
    int? width,
    int? height,
    ClaimantDimensionsUnitEnum? unit,
  }) =>
      ClaimantDimensions(
        width: width ?? this.width,
        height: height ?? this.height,
        unit: unit ?? this.unit,
      );

  /// Returns a new [ClaimantDimensions] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ClaimantDimensions? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'width'), 'Required key "ClaimantDimensions[width]" is missing from JSON.');
        assert(json[r'width'] != null, 'Required key "ClaimantDimensions[width]" has a null value in JSON.');
        assert(json.containsKey(r'height'), 'Required key "ClaimantDimensions[height]" is missing from JSON.');
        assert(json[r'height'] != null, 'Required key "ClaimantDimensions[height]" has a null value in JSON.');
        assert(json.containsKey(r'unit'), 'Required key "ClaimantDimensions[unit]" is missing from JSON.');
        assert(json[r'unit'] != null, 'Required key "ClaimantDimensions[unit]" has a null value in JSON.');
        return true;
      }());

      return ClaimantDimensions(
        width: mapValueOfType<int>(json, r'width')!,
        height: mapValueOfType<int>(json, r'height')!,
        unit: ClaimantDimensionsUnitEnum.fromJson(json[r'unit'])!,
      );
    }
    return null;
  }

  static List<ClaimantDimensions> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ClaimantDimensions>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimantDimensions.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ClaimantDimensions> mapFromJson(dynamic json) {
    final map = <String, ClaimantDimensions>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ClaimantDimensions.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ClaimantDimensions-objects as value to a dart map
  static Map<String, List<ClaimantDimensions>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ClaimantDimensions>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ClaimantDimensions.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'width',
    'height',
    'unit',
  };
}

enum ClaimantDimensionsUnitEnum {
  cssPx._(r'css-px'),
  logicalPx._(r'logical-px'),
  physicalPx._(r'physical-px'),
  unknownDefaultOpenApi._(r'unknown_default_open_api'),
  ;

  /// Instantiate a new enum with the provided value.
  const ClaimantDimensionsUnitEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [ClaimantDimensionsUnitEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static ClaimantDimensionsUnitEnum? fromJson(dynamic value) =>
      ClaimantDimensionsUnitEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [ClaimantDimensionsUnitEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<ClaimantDimensionsUnitEnum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ClaimantDimensionsUnitEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ClaimantDimensionsUnitEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ClaimantDimensionsUnitEnum] to String,
/// and [decode] dynamic data back to [ClaimantDimensionsUnitEnum].
class ClaimantDimensionsUnitEnumTypeTransformer {
  factory ClaimantDimensionsUnitEnumTypeTransformer() =>
      _instance ??= const ClaimantDimensionsUnitEnumTypeTransformer._();

  const ClaimantDimensionsUnitEnumTypeTransformer._();

  String encode(ClaimantDimensionsUnitEnum data) => data._value;

  /// Returns the instance of [ClaimantDimensionsUnitEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ClaimantDimensionsUnitEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is ClaimantDimensionsUnitEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'css-px':
          return ClaimantDimensionsUnitEnum.cssPx;
        case r'logical-px':
          return ClaimantDimensionsUnitEnum.logicalPx;
        case r'physical-px':
          return ClaimantDimensionsUnitEnum.physicalPx;
        case r'unknown_default_open_api':
          return ClaimantDimensionsUnitEnum.unknownDefaultOpenApi;
        default:
          return ClaimantDimensionsUnitEnum.unknownDefaultOpenApi;
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static ClaimantDimensionsUnitEnumTypeTransformer? _instance;
}
