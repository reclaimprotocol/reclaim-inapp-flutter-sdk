//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class VerificationClientRequestResult {
  /// Returns a new [VerificationClientRequestResult] instance.
  VerificationClientRequestResult({
    this.requestId = const Optional.absent(),
    this.url = const Optional.absent(),
    this.method = const Optional.absent(),
    required this.proof,
    this.extractedParameters = const Optional.present(const {}),
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> requestId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> url;

  final Optional<VerificationClientRequestResultMethodEnum?> method;

  final ReclaimRequestProof proof;

  final Optional<Map<String, Object>?> extractedParameters;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VerificationClientRequestResult &&
          other.requestId == requestId &&
          other.url == url &&
          other.method == method &&
          other.proof == proof &&
          _deepEquality.equals(other.extractedParameters, extractedParameters);

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (requestId == null ? 0 : requestId!.hashCode) +
      (url == null ? 0 : url!.hashCode) +
      (method == null ? 0 : method!.hashCode) +
      (proof.hashCode) +
      (extractedParameters.hashCode);

  @override
  String toString() =>
      'VerificationClientRequestResult[requestId=$requestId, url=$url, method=$method, proof=$proof, extractedParameters=$extractedParameters]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.requestId.isPresent) {
      final value = this.requestId.value;
      json[r'requestId'] = value;
    }
    if (this.url.isPresent) {
      final value = this.url.value;
      json[r'url'] = value;
    }
    if (this.method.isPresent) {
      final value = this.method.value;
      json[r'method'] = value;
    }
    json[r'proof'] = this.proof;
    if (this.extractedParameters.isPresent) {
      final value = this.extractedParameters.value;
      json[r'extractedParameters'] = value;
    }
    return json;
  }

  /// Clones this instance of [VerificationClientRequestResult] and returns a new one where some of the
  /// properties have changed.
  VerificationClientRequestResult copyWith({
    Optional<String?>? requestId,
    Optional<String?>? url,
    Optional<VerificationClientRequestResultMethodEnum?>? method,
    ReclaimRequestProof? proof,
    Optional<Map<String, Object>?>? extractedParameters,
  }) =>
      VerificationClientRequestResult(
        requestId: requestId ?? this.requestId,
        url: url ?? this.url,
        method: method ?? this.method,
        proof: proof ?? this.proof,
        extractedParameters: extractedParameters ?? this.extractedParameters,
      );

  /// Returns a new [VerificationClientRequestResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static VerificationClientRequestResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(
            json.containsKey(r'proof'), 'Required key "VerificationClientRequestResult[proof]" is missing from JSON.');
        assert(
            json[r'proof'] != null, 'Required key "VerificationClientRequestResult[proof]" has a null value in JSON.');
        return true;
      }());

      return VerificationClientRequestResult(
        requestId: json.containsKey(r'requestId')
            ? Optional.present(mapValueOfType<String>(json, r'requestId'))
            : const Optional.absent(),
        url:
            json.containsKey(r'url') ? Optional.present(mapValueOfType<String>(json, r'url')) : const Optional.absent(),
        method: json.containsKey(r'method')
            ? Optional.present(VerificationClientRequestResultMethodEnum.fromJson(json[r'method']))
            : const Optional.absent(),
        proof: ReclaimRequestProof.fromJson(json[r'proof'])!,
        extractedParameters: json.containsKey(r'extractedParameters')
            ? Optional.present(mapCastOfType<String, Object>(json, r'extractedParameters'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<VerificationClientRequestResult> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationClientRequestResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationClientRequestResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerificationClientRequestResult> mapFromJson(dynamic json) {
    final map = <String, VerificationClientRequestResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = VerificationClientRequestResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerificationClientRequestResult-objects as value to a dart map
  static Map<String, List<VerificationClientRequestResult>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<VerificationClientRequestResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerificationClientRequestResult.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'proof',
  };
}

enum VerificationClientRequestResultMethodEnum {
  GET._(r'GET'),
  POST._(r'POST'),
  PUT._(r'PUT'),
  PATCH._(r'PATCH'),
  DELETE._(r'DELETE'),
  unknownDefaultOpenApi._(r'unknown_default_open_api'),
  ;

  /// Instantiate a new enum with the provided value.
  const VerificationClientRequestResultMethodEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [VerificationClientRequestResultMethodEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static VerificationClientRequestResultMethodEnum? fromJson(dynamic value) =>
      VerificationClientRequestResultMethodEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [VerificationClientRequestResultMethodEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<VerificationClientRequestResultMethodEnum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <VerificationClientRequestResultMethodEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificationClientRequestResultMethodEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [VerificationClientRequestResultMethodEnum] to Optional<String?>,
/// and [decode] dynamic data back to [VerificationClientRequestResultMethodEnum].
class VerificationClientRequestResultMethodEnumTypeTransformer {
  factory VerificationClientRequestResultMethodEnumTypeTransformer() =>
      _instance ??= const VerificationClientRequestResultMethodEnumTypeTransformer._();

  const VerificationClientRequestResultMethodEnumTypeTransformer._();

  String encode(VerificationClientRequestResultMethodEnum data) => data._value;

  /// Returns the instance of [VerificationClientRequestResultMethodEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  VerificationClientRequestResultMethodEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is VerificationClientRequestResultMethodEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'GET':
          return VerificationClientRequestResultMethodEnum.GET;
        case r'POST':
          return VerificationClientRequestResultMethodEnum.POST;
        case r'PUT':
          return VerificationClientRequestResultMethodEnum.PUT;
        case r'PATCH':
          return VerificationClientRequestResultMethodEnum.PATCH;
        case r'DELETE':
          return VerificationClientRequestResultMethodEnum.DELETE;
        case r'unknown_default_open_api':
          return VerificationClientRequestResultMethodEnum.unknownDefaultOpenApi;
        default:
          return VerificationClientRequestResultMethodEnum.unknownDefaultOpenApi;
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static VerificationClientRequestResultMethodEnumTypeTransformer? _instance;
}
