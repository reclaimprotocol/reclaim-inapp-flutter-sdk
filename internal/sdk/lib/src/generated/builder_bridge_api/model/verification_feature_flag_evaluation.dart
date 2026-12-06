//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class VerificationFeatureFlagEvaluation {
  /// Returns a new [VerificationFeatureFlagEvaluation] instance.
  VerificationFeatureFlagEvaluation({
    required this.flagVersion,
    required this.source_,
    this.ruleId = const Optional.absent(),
    this.rulePriority = const Optional.absent(),
  });

  /// Minimum value: 1
  final int flagVersion;

  final VerificationFeatureFlagEvaluationSource_Enum source_;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> ruleId;

  /// Minimum value: 1
  /// Maximum value: 32767
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> rulePriority;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationFeatureFlagEvaluation &&
          other.flagVersion == flagVersion &&
          other.source_ == source_ &&
          other.ruleId == ruleId &&
          other.rulePriority == rulePriority;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (flagVersion.hashCode) +
      (source_.hashCode) +
      (ruleId == null ? 0 : ruleId!.hashCode) +
      (rulePriority == null ? 0 : rulePriority!.hashCode);

  @override
  String toString() =>
      'VerificationFeatureFlagEvaluation[flagVersion=$flagVersion, source_=$source_, ruleId=$ruleId, rulePriority=$rulePriority]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'flagVersion'] = this.flagVersion;
    json[r'source'] = this.source_;
    if (this.ruleId.isPresent) {
      final value = this.ruleId.value;
      json[r'ruleId'] = value;
    }
    if (this.rulePriority.isPresent) {
      final value = this.rulePriority.value;
      json[r'rulePriority'] = value;
    }
    return json;
  }

  /// Clones this instance of [VerificationFeatureFlagEvaluation] and returns a new one where some of the
  /// properties have changed.
  VerificationFeatureFlagEvaluation copyWith({
    int? flagVersion,
    VerificationFeatureFlagEvaluationSource_Enum? source_,
    Optional<String?>? ruleId,
    Optional<int?>? rulePriority,
  }) =>
      VerificationFeatureFlagEvaluation(
        flagVersion: flagVersion ?? this.flagVersion,
        source_: source_ ?? this.source_,
        ruleId: ruleId ?? this.ruleId,
        rulePriority: rulePriority ?? this.rulePriority,
      );

  /// Returns a new [VerificationFeatureFlagEvaluation] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerificationFeatureFlagEvaluation? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'flagVersion'),
            'Required key "VerificationFeatureFlagEvaluation[flagVersion]" is missing from JSON.');
        assert(json[r'flagVersion'] != null,
            'Required key "VerificationFeatureFlagEvaluation[flagVersion]" has a null value in JSON.');
        assert(json.containsKey(r'source'),
            'Required key "VerificationFeatureFlagEvaluation[source]" is missing from JSON.');
        assert(json[r'source'] != null,
            'Required key "VerificationFeatureFlagEvaluation[source]" has a null value in JSON.');
        return true;
      }());

      return VerificationFeatureFlagEvaluation(
        flagVersion: mapValueOfType<int>(json, r'flagVersion')!,
        source_: VerificationFeatureFlagEvaluationSource_Enum.fromJson(json[r'source'])!,
        ruleId: json.containsKey(r'ruleId')
            ? Optional.present(mapValueOfType<String>(json, r'ruleId'))
            : const Optional.absent(),
        rulePriority: json.containsKey(r'rulePriority')
            ? Optional.present(json[r'rulePriority'] == null ? null : int.parse('${json[r'rulePriority']}'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<VerificationFeatureFlagEvaluation> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationFeatureFlagEvaluation>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationFeatureFlagEvaluation.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerificationFeatureFlagEvaluation> mapFromJson(dynamic json) {
    final map = <String, VerificationFeatureFlagEvaluation>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerificationFeatureFlagEvaluation.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerificationFeatureFlagEvaluation-objects as value to a dart map
  static Map<String, List<VerificationFeatureFlagEvaluation>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<VerificationFeatureFlagEvaluation>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerificationFeatureFlagEvaluation.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'flagVersion',
    'source',
  };
}

enum VerificationFeatureFlagEvaluationSource_Enum {
  DEFAULT._(r'DEFAULT'),
  RULE._(r'RULE'),
  unknownDefaultOpenApi._(r'unknown_default_open_api'),
  ;

  /// Instantiate a new enum with the provided value.
  const VerificationFeatureFlagEvaluationSource_Enum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [VerificationFeatureFlagEvaluationSource_Enum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static VerificationFeatureFlagEvaluationSource_Enum? fromJson(dynamic value) =>
      VerificationFeatureFlagEvaluationSource_EnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [VerificationFeatureFlagEvaluationSource_Enum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<VerificationFeatureFlagEvaluationSource_Enum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationFeatureFlagEvaluationSource_Enum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationFeatureFlagEvaluationSource_Enum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [VerificationFeatureFlagEvaluationSource_Enum] to String,
/// and [decode] dynamic data back to [VerificationFeatureFlagEvaluationSource_Enum].
class VerificationFeatureFlagEvaluationSource_EnumTypeTransformer {
  factory VerificationFeatureFlagEvaluationSource_EnumTypeTransformer() =>
      _instance ??= const VerificationFeatureFlagEvaluationSource_EnumTypeTransformer._();

  const VerificationFeatureFlagEvaluationSource_EnumTypeTransformer._();

  String encode(VerificationFeatureFlagEvaluationSource_Enum data) => data._value;

  /// Returns the instance of [VerificationFeatureFlagEvaluationSource_Enum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  VerificationFeatureFlagEvaluationSource_Enum? decode(dynamic data, {bool allowNull = true}) {
    if (data is VerificationFeatureFlagEvaluationSource_Enum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'DEFAULT':
          return VerificationFeatureFlagEvaluationSource_Enum.DEFAULT;
        case r'RULE':
          return VerificationFeatureFlagEvaluationSource_Enum.RULE;
        case r'unknown_default_open_api':
          return VerificationFeatureFlagEvaluationSource_Enum.unknownDefaultOpenApi;
        default:
          return VerificationFeatureFlagEvaluationSource_Enum.unknownDefaultOpenApi;
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static VerificationFeatureFlagEvaluationSource_EnumTypeTransformer? _instance;
}
