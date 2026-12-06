//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class SubmitVerificationClientResultRequest {
  /// Returns a new [SubmitVerificationClientResultRequest] instance.
  SubmitVerificationClientResultRequest({
    required this.status,
    this.results = const [],
    this.problem = const Optional.absent(),
  });

  final SubmitVerificationClientResultRequestStatusEnum status;

  final List<VerificationClientProviderResult> results;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<SubmitVerificationClientResultRequestProblem?> problem;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubmitVerificationClientResultRequest &&
          other.status == status &&
          _deepEquality.equals(other.results, results) &&
          other.problem == problem;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (status.hashCode) + (results.hashCode) + (problem == null ? 0 : problem!.hashCode);

  @override
  String toString() => 'SubmitVerificationClientResultRequest[status=$status, results=$results, problem=$problem]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'status'] = this.status;
    json[r'results'] = this.results;
    if (this.problem.isPresent) {
      final value = this.problem.value;
      json[r'problem'] = value;
    }
    return json;
  }

  /// Clones this instance of [SubmitVerificationClientResultRequest] and returns a new one where some of the
  /// properties have changed.
  SubmitVerificationClientResultRequest copyWith({
    SubmitVerificationClientResultRequestStatusEnum? status,
    List<VerificationClientProviderResult>? results,
    Optional<SubmitVerificationClientResultRequestProblem?>? problem,
  }) =>
      SubmitVerificationClientResultRequest(
        status: status ?? this.status,
        results: results ?? this.results,
        problem: problem ?? this.problem,
      );

  /// Returns a new [SubmitVerificationClientResultRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SubmitVerificationClientResultRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'status'),
            'Required key "SubmitVerificationClientResultRequest[status]" is missing from JSON.');
        assert(json[r'status'] != null,
            'Required key "SubmitVerificationClientResultRequest[status]" has a null value in JSON.');
        assert(json.containsKey(r'results'),
            'Required key "SubmitVerificationClientResultRequest[results]" is missing from JSON.');
        assert(json[r'results'] != null,
            'Required key "SubmitVerificationClientResultRequest[results]" has a null value in JSON.');
        return true;
      }());

      return SubmitVerificationClientResultRequest(
        status: SubmitVerificationClientResultRequestStatusEnum.fromJson(json[r'status'])!,
        results: VerificationClientProviderResult.listFromJson(json[r'results']),
        problem: json.containsKey(r'problem')
            ? Optional.present(SubmitVerificationClientResultRequestProblem.fromJson(json[r'problem']))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<SubmitVerificationClientResultRequest> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <SubmitVerificationClientResultRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubmitVerificationClientResultRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SubmitVerificationClientResultRequest> mapFromJson(dynamic json) {
    final map = <String, SubmitVerificationClientResultRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SubmitVerificationClientResultRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SubmitVerificationClientResultRequest-objects as value to a dart map
  static Map<String, List<SubmitVerificationClientResultRequest>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<SubmitVerificationClientResultRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SubmitVerificationClientResultRequest.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'status',
    'results',
  };
}

enum SubmitVerificationClientResultRequestStatusEnum {
  success._(r'success'),
  rejected._(r'rejected'),
  error._(r'error'),
  cancelled._(r'cancelled'),
  unknownDefaultOpenApi._(r'unknown_default_open_api'),
  ;

  /// Instantiate a new enum with the provided value.
  const SubmitVerificationClientResultRequestStatusEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [SubmitVerificationClientResultRequestStatusEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static SubmitVerificationClientResultRequestStatusEnum? fromJson(dynamic value) =>
      SubmitVerificationClientResultRequestStatusEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [SubmitVerificationClientResultRequestStatusEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<SubmitVerificationClientResultRequestStatusEnum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <SubmitVerificationClientResultRequestStatusEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubmitVerificationClientResultRequestStatusEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [SubmitVerificationClientResultRequestStatusEnum] to String,
/// and [decode] dynamic data back to [SubmitVerificationClientResultRequestStatusEnum].
class SubmitVerificationClientResultRequestStatusEnumTypeTransformer {
  factory SubmitVerificationClientResultRequestStatusEnumTypeTransformer() =>
      _instance ??= const SubmitVerificationClientResultRequestStatusEnumTypeTransformer._();

  const SubmitVerificationClientResultRequestStatusEnumTypeTransformer._();

  String encode(SubmitVerificationClientResultRequestStatusEnum data) => data._value;

  /// Returns the instance of [SubmitVerificationClientResultRequestStatusEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  SubmitVerificationClientResultRequestStatusEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is SubmitVerificationClientResultRequestStatusEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'success':
          return SubmitVerificationClientResultRequestStatusEnum.success;
        case r'rejected':
          return SubmitVerificationClientResultRequestStatusEnum.rejected;
        case r'error':
          return SubmitVerificationClientResultRequestStatusEnum.error;
        case r'cancelled':
          return SubmitVerificationClientResultRequestStatusEnum.cancelled;
        case r'unknown_default_open_api':
          return SubmitVerificationClientResultRequestStatusEnum.unknownDefaultOpenApi;
        default:
          return SubmitVerificationClientResultRequestStatusEnum.unknownDefaultOpenApi;
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static SubmitVerificationClientResultRequestStatusEnumTypeTransformer? _instance;
}
