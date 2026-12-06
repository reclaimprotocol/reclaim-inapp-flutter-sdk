//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ReclaimRequestProofClaimData {
  /// Returns a new [ReclaimRequestProofClaimData] instance.
  ReclaimRequestProofClaimData({
    required this.provider,
    required this.parameters,
    required this.owner,
    required this.timestampS,
    required this.context,
    required this.identifier,
    required this.epoch,
  });

  final String provider;

  final String parameters;

  final String owner;

  final int timestampS;

  final String context;

  final String identifier;

  final int epoch;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReclaimRequestProofClaimData &&
          other.provider == provider &&
          other.parameters == parameters &&
          other.owner == owner &&
          other.timestampS == timestampS &&
          other.context == context &&
          other.identifier == identifier &&
          other.epoch == epoch;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (provider.hashCode) +
      (parameters.hashCode) +
      (owner.hashCode) +
      (timestampS.hashCode) +
      (context.hashCode) +
      (identifier.hashCode) +
      (epoch.hashCode);

  @override
  String toString() =>
      'ReclaimRequestProofClaimData[provider=$provider, parameters=$parameters, owner=$owner, timestampS=$timestampS, context=$context, identifier=$identifier, epoch=$epoch]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'provider'] = this.provider;
    json[r'parameters'] = this.parameters;
    json[r'owner'] = this.owner;
    json[r'timestampS'] = this.timestampS;
    json[r'context'] = this.context;
    json[r'identifier'] = this.identifier;
    json[r'epoch'] = this.epoch;
    return json;
  }

  /// Clones this instance of [ReclaimRequestProofClaimData] and returns a new one where some of the
  /// properties have changed.
  ReclaimRequestProofClaimData copyWith({
    String? provider,
    String? parameters,
    String? owner,
    int? timestampS,
    String? context,
    String? identifier,
    int? epoch,
  }) =>
      ReclaimRequestProofClaimData(
        provider: provider ?? this.provider,
        parameters: parameters ?? this.parameters,
        owner: owner ?? this.owner,
        timestampS: timestampS ?? this.timestampS,
        context: context ?? this.context,
        identifier: identifier ?? this.identifier,
        epoch: epoch ?? this.epoch,
      );

  /// Returns a new [ReclaimRequestProofClaimData] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReclaimRequestProofClaimData? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'provider'),
            'Required key "ReclaimRequestProofClaimData[provider]" is missing from JSON.');
        assert(json[r'provider'] != null,
            'Required key "ReclaimRequestProofClaimData[provider]" has a null value in JSON.');
        assert(json.containsKey(r'parameters'),
            'Required key "ReclaimRequestProofClaimData[parameters]" is missing from JSON.');
        assert(json[r'parameters'] != null,
            'Required key "ReclaimRequestProofClaimData[parameters]" has a null value in JSON.');
        assert(json.containsKey(r'owner'), 'Required key "ReclaimRequestProofClaimData[owner]" is missing from JSON.');
        assert(json[r'owner'] != null, 'Required key "ReclaimRequestProofClaimData[owner]" has a null value in JSON.');
        assert(json.containsKey(r'timestampS'),
            'Required key "ReclaimRequestProofClaimData[timestampS]" is missing from JSON.');
        assert(json[r'timestampS'] != null,
            'Required key "ReclaimRequestProofClaimData[timestampS]" has a null value in JSON.');
        assert(
            json.containsKey(r'context'), 'Required key "ReclaimRequestProofClaimData[context]" is missing from JSON.');
        assert(
            json[r'context'] != null, 'Required key "ReclaimRequestProofClaimData[context]" has a null value in JSON.');
        assert(json.containsKey(r'identifier'),
            'Required key "ReclaimRequestProofClaimData[identifier]" is missing from JSON.');
        assert(json[r'identifier'] != null,
            'Required key "ReclaimRequestProofClaimData[identifier]" has a null value in JSON.');
        assert(json.containsKey(r'epoch'), 'Required key "ReclaimRequestProofClaimData[epoch]" is missing from JSON.');
        assert(json[r'epoch'] != null, 'Required key "ReclaimRequestProofClaimData[epoch]" has a null value in JSON.');
        return true;
      }());

      return ReclaimRequestProofClaimData(
        provider: mapValueOfType<String>(json, r'provider')!,
        parameters: mapValueOfType<String>(json, r'parameters')!,
        owner: mapValueOfType<String>(json, r'owner')!,
        timestampS: mapValueOfType<int>(json, r'timestampS')!,
        context: mapValueOfType<String>(json, r'context')!,
        identifier: mapValueOfType<String>(json, r'identifier')!,
        epoch: mapValueOfType<int>(json, r'epoch')!,
      );
    }
    return null;
  }

  static List<ReclaimRequestProofClaimData> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReclaimRequestProofClaimData>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReclaimRequestProofClaimData.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReclaimRequestProofClaimData> mapFromJson(dynamic json) {
    final map = <String, ReclaimRequestProofClaimData>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReclaimRequestProofClaimData.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReclaimRequestProofClaimData-objects as value to a dart map
  static Map<String, List<ReclaimRequestProofClaimData>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ReclaimRequestProofClaimData>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReclaimRequestProofClaimData.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'provider',
    'parameters',
    'owner',
    'timestampS',
    'context',
    'identifier',
    'epoch',
  };
}
