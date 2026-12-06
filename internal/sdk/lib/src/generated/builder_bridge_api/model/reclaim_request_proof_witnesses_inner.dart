//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ReclaimRequestProofWitnessesInner {
  /// Returns a new [ReclaimRequestProofWitnessesInner] instance.
  ReclaimRequestProofWitnessesInner({
    required this.id,
    required this.url,
    this.claimAttestation = const Optional.absent(),
  });

  final String id;

  final String url;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<ReclaimRequestProofWitnessesInnerClaimAttestation?> claimAttestation;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReclaimRequestProofWitnessesInner &&
          other.id == id &&
          other.url == url &&
          other.claimAttestation == claimAttestation;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (id.hashCode) + (url.hashCode) + (claimAttestation == null ? 0 : claimAttestation!.hashCode);

  @override
  String toString() => 'ReclaimRequestProofWitnessesInner[id=$id, url=$url, claimAttestation=$claimAttestation]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'id'] = this.id;
    json[r'url'] = this.url;
    if (this.claimAttestation.isPresent) {
      final value = this.claimAttestation.value;
      json[r'claimAttestation'] = value;
    }
    return json;
  }

  /// Clones this instance of [ReclaimRequestProofWitnessesInner] and returns a new one where some of the
  /// properties have changed.
  ReclaimRequestProofWitnessesInner copyWith({
    String? id,
    String? url,
    Optional<ReclaimRequestProofWitnessesInnerClaimAttestation?>? claimAttestation,
  }) =>
      ReclaimRequestProofWitnessesInner(
        id: id ?? this.id,
        url: url ?? this.url,
        claimAttestation: claimAttestation ?? this.claimAttestation,
      );

  /// Returns a new [ReclaimRequestProofWitnessesInner] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReclaimRequestProofWitnessesInner? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "ReclaimRequestProofWitnessesInner[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ReclaimRequestProofWitnessesInner[id]" has a null value in JSON.');
        assert(json.containsKey(r'url'), 'Required key "ReclaimRequestProofWitnessesInner[url]" is missing from JSON.');
        assert(json[r'url'] != null, 'Required key "ReclaimRequestProofWitnessesInner[url]" has a null value in JSON.');
        return true;
      }());

      return ReclaimRequestProofWitnessesInner(
        id: mapValueOfType<String>(json, r'id')!,
        url: mapValueOfType<String>(json, r'url')!,
        claimAttestation: json.containsKey(r'claimAttestation')
            ? Optional.present(ReclaimRequestProofWitnessesInnerClaimAttestation.fromJson(json[r'claimAttestation']))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ReclaimRequestProofWitnessesInner> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReclaimRequestProofWitnessesInner>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReclaimRequestProofWitnessesInner.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReclaimRequestProofWitnessesInner> mapFromJson(dynamic json) {
    final map = <String, ReclaimRequestProofWitnessesInner>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReclaimRequestProofWitnessesInner.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReclaimRequestProofWitnessesInner-objects as value to a dart map
  static Map<String, List<ReclaimRequestProofWitnessesInner>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ReclaimRequestProofWitnessesInner>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReclaimRequestProofWitnessesInner.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'url',
  };
}
