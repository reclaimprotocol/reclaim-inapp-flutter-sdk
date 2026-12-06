//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class SubmitVerificationClientResult202Response {
  /// Returns a new [SubmitVerificationClientResult202Response] instance.
  SubmitVerificationClientResult202Response({
    required this.deliveries,
  });

  /// Minimum value: 0
  final int deliveries;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SubmitVerificationClientResult202Response && other.deliveries == deliveries;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (deliveries.hashCode);

  @override
  String toString() => 'SubmitVerificationClientResult202Response[deliveries=$deliveries]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'deliveries'] = this.deliveries;
    return json;
  }

  /// Clones this instance of [SubmitVerificationClientResult202Response] and returns a new one where some of the
  /// properties have changed.
  SubmitVerificationClientResult202Response copyWith({
    int? deliveries,
  }) =>
      SubmitVerificationClientResult202Response(
        deliveries: deliveries ?? this.deliveries,
      );

  /// Returns a new [SubmitVerificationClientResult202Response] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SubmitVerificationClientResult202Response? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'deliveries'),
            'Required key "SubmitVerificationClientResult202Response[deliveries]" is missing from JSON.');
        assert(json[r'deliveries'] != null,
            'Required key "SubmitVerificationClientResult202Response[deliveries]" has a null value in JSON.');
        return true;
      }());

      return SubmitVerificationClientResult202Response(
        deliveries: mapValueOfType<int>(json, r'deliveries')!,
      );
    }
    return null;
  }

  static List<SubmitVerificationClientResult202Response> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <SubmitVerificationClientResult202Response>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SubmitVerificationClientResult202Response.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SubmitVerificationClientResult202Response> mapFromJson(dynamic json) {
    final map = <String, SubmitVerificationClientResult202Response>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SubmitVerificationClientResult202Response.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SubmitVerificationClientResult202Response-objects as value to a dart map
  static Map<String, List<SubmitVerificationClientResult202Response>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<SubmitVerificationClientResult202Response>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SubmitVerificationClientResult202Response.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'deliveries',
  };
}
