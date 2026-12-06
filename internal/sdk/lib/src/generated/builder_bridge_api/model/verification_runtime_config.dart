//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class VerificationRuntimeConfig {
  /// Returns a new [VerificationRuntimeConfig] instance.
  VerificationRuntimeConfig({
    required this.schemaVersion,
    required this.revision,
    required this.resolvedAt,
    this.inputs = const Optional.absent(),
    this.values = const {},
    this.providerValues = const Optional.present(const {}),
    this.evaluations = const {},
  });

  final VerificationRuntimeConfigSchemaVersionEnum schemaVersion;

  /// Minimum value: 0
  final int revision;

  final DateTime resolvedAt;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<VerificationRuntimeConfigInputs?> inputs;

  /// The session-wide answer, resolved as though no single provider were in play. A rule scoped to a provider never contributes here.
  final Map<String, Object> values;

  /// Per-provider differences, keyed by provider id. Holds only the flags whose answer changes once that provider is the one being verified, so read `providerValues[currentProviderId]?.[key]` first and fall back to `values[key]`. This is what makes a provider selector mean \"this provider\" rather than \"the session contains this provider\". The map is empty when no provider-specific rule changes the baseline; ignoring it altogether yields the session-wide baseline.
  final Optional<Map<String, Map<String, Object>>?> providerValues;

  /// Why each flag resolved as it did, for the session-wide baseline. Provider overrides are not broken out here; `providerValues` says what changed, and the flag's rules say why.
  final Map<String, VerificationFeatureFlagEvaluation> evaluations;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationRuntimeConfig &&
          other.schemaVersion == schemaVersion &&
          other.revision == revision &&
          other.resolvedAt == resolvedAt &&
          other.inputs == inputs &&
          _deepEquality.equals(other.values, values) &&
          _deepEquality.equals(other.providerValues, providerValues) &&
          _deepEquality.equals(other.evaluations, evaluations);

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (schemaVersion.hashCode) +
      (revision.hashCode) +
      (resolvedAt.hashCode) +
      (inputs == null ? 0 : inputs!.hashCode) +
      (values.hashCode) +
      (providerValues.hashCode) +
      (evaluations.hashCode);

  @override
  String toString() =>
      'VerificationRuntimeConfig[schemaVersion=$schemaVersion, revision=$revision, resolvedAt=$resolvedAt, inputs=$inputs, values=$values, providerValues=$providerValues, evaluations=$evaluations]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'schemaVersion'] = this.schemaVersion;
    json[r'revision'] = this.revision;
    json[r'resolvedAt'] = this.resolvedAt.toUtc().toIso8601String();
    if (this.inputs.isPresent) {
      final value = this.inputs.value;
      json[r'inputs'] = value;
    }
    json[r'values'] = this.values;
    if (this.providerValues.isPresent) {
      final value = this.providerValues.value;
      json[r'providerValues'] = value;
    }
    json[r'evaluations'] = this.evaluations;
    return json;
  }

  /// Clones this instance of [VerificationRuntimeConfig] and returns a new one where some of the
  /// properties have changed.
  VerificationRuntimeConfig copyWith({
    VerificationRuntimeConfigSchemaVersionEnum? schemaVersion,
    int? revision,
    DateTime? resolvedAt,
    Optional<VerificationRuntimeConfigInputs?>? inputs,
    Map<String, Object>? values,
    Optional<Map<String, Map<String, Object>>?>? providerValues,
    Map<String, VerificationFeatureFlagEvaluation>? evaluations,
  }) =>
      VerificationRuntimeConfig(
        schemaVersion: schemaVersion ?? this.schemaVersion,
        revision: revision ?? this.revision,
        resolvedAt: resolvedAt ?? this.resolvedAt,
        inputs: inputs ?? this.inputs,
        values: values ?? this.values,
        providerValues: providerValues ?? this.providerValues,
        evaluations: evaluations ?? this.evaluations,
      );

  /// Returns a new [VerificationRuntimeConfig] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerificationRuntimeConfig? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'schemaVersion'),
            'Required key "VerificationRuntimeConfig[schemaVersion]" is missing from JSON.');
        assert(json[r'schemaVersion'] != null,
            'Required key "VerificationRuntimeConfig[schemaVersion]" has a null value in JSON.');
        assert(
            json.containsKey(r'revision'), 'Required key "VerificationRuntimeConfig[revision]" is missing from JSON.');
        assert(
            json[r'revision'] != null, 'Required key "VerificationRuntimeConfig[revision]" has a null value in JSON.');
        assert(json.containsKey(r'resolvedAt'),
            'Required key "VerificationRuntimeConfig[resolvedAt]" is missing from JSON.');
        assert(json[r'resolvedAt'] != null,
            'Required key "VerificationRuntimeConfig[resolvedAt]" has a null value in JSON.');
        assert(json.containsKey(r'values'), 'Required key "VerificationRuntimeConfig[values]" is missing from JSON.');
        assert(json[r'values'] != null, 'Required key "VerificationRuntimeConfig[values]" has a null value in JSON.');
        assert(json.containsKey(r'evaluations'),
            'Required key "VerificationRuntimeConfig[evaluations]" is missing from JSON.');
        assert(json[r'evaluations'] != null,
            'Required key "VerificationRuntimeConfig[evaluations]" has a null value in JSON.');
        return true;
      }());

      return VerificationRuntimeConfig(
        schemaVersion: VerificationRuntimeConfigSchemaVersionEnum.fromJson(json[r'schemaVersion'])!,
        revision: mapValueOfType<int>(json, r'revision')!,
        resolvedAt: mapDateTime(json, r'resolvedAt', r'')!,
        inputs: json.containsKey(r'inputs')
            ? Optional.present(VerificationRuntimeConfigInputs.fromJson(json[r'inputs']))
            : const Optional.absent(),
        values: mapCastOfType<String, Object>(json, r'values')!,
        providerValues: json.containsKey(r'providerValues')
            ? Optional.present(
                mapCastOfType<String, dynamic>(json, r'providerValues')?.map(
                  (providerId, values) => MapEntry(
                    providerId,
                    // OpenAPI Generator represents the nested object as dynamic;
                    // validate and narrow it to the declared map value type here.
                    (values as Map).cast<String, Object>(),
                  ),
                ),
              )
            : const Optional.absent(),
        evaluations: VerificationFeatureFlagEvaluation.mapFromJson(json[r'evaluations']),
      );
    }
    return null;
  }

  static List<VerificationRuntimeConfig> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationRuntimeConfig>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationRuntimeConfig.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerificationRuntimeConfig> mapFromJson(dynamic json) {
    final map = <String, VerificationRuntimeConfig>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerificationRuntimeConfig.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerificationRuntimeConfig-objects as value to a dart map
  static Map<String, List<VerificationRuntimeConfig>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<VerificationRuntimeConfig>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerificationRuntimeConfig.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'schemaVersion',
    'revision',
    'resolvedAt',
    'values',
    'evaluations',
  };
}

enum VerificationRuntimeConfigSchemaVersionEnum {
  number1._(1),
  unknownDefaultOpenApi._(11184809),
  ;

  /// Instantiate a new enum with the provided value.
  const VerificationRuntimeConfigSchemaVersionEnum._(this._value);

  /// The underlying value of this enum member.
  final int _value;

  @override
  String toString() => _value.toString();

  /// Encodes this enum as a value suitable for JSON.
  int toJson() => _value;

  /// Returns the instance of [VerificationRuntimeConfigSchemaVersionEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static VerificationRuntimeConfigSchemaVersionEnum? fromJson(dynamic value) =>
      VerificationRuntimeConfigSchemaVersionEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [VerificationRuntimeConfigSchemaVersionEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<VerificationRuntimeConfigSchemaVersionEnum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationRuntimeConfigSchemaVersionEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationRuntimeConfigSchemaVersionEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [VerificationRuntimeConfigSchemaVersionEnum] to int,
/// and [decode] dynamic data back to [VerificationRuntimeConfigSchemaVersionEnum].
class VerificationRuntimeConfigSchemaVersionEnumTypeTransformer {
  factory VerificationRuntimeConfigSchemaVersionEnumTypeTransformer() =>
      _instance ??= const VerificationRuntimeConfigSchemaVersionEnumTypeTransformer._();

  const VerificationRuntimeConfigSchemaVersionEnumTypeTransformer._();

  int encode(VerificationRuntimeConfigSchemaVersionEnum data) => data._value;

  /// Returns the instance of [VerificationRuntimeConfigSchemaVersionEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  VerificationRuntimeConfigSchemaVersionEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is VerificationRuntimeConfigSchemaVersionEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case 1:
          return VerificationRuntimeConfigSchemaVersionEnum.number1;
        case 11184809:
          return VerificationRuntimeConfigSchemaVersionEnum.unknownDefaultOpenApi;
        default:
          return VerificationRuntimeConfigSchemaVersionEnum.unknownDefaultOpenApi;
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static VerificationRuntimeConfigSchemaVersionEnumTypeTransformer? _instance;
}
