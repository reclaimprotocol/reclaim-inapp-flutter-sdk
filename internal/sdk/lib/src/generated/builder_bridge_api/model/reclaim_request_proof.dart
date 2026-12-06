//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ReclaimRequestProof {
  /// Returns a new [ReclaimRequestProof] instance.
  ReclaimRequestProof({
    required this.identifier,
    required this.claimData,
    this.signatures = const [],
    this.witnesses = const [],
    required this.extractedParameterValues,
    this.publicData = const Optional.absent(),
    this.taskId = const Optional.absent(),
    this.teeAttestation = const Optional.absent(),
  });

  final String identifier;

  final ReclaimRequestProofClaimData claimData;

  final List<String> signatures;

  final List<ReclaimRequestProofWitnessesInner> witnesses;

  /// Extraction values carried by the proof. Consumers trust only the values returned by `verifyRequestProof` after successful verification.
  final Object? extractedParameterValues;

  /// Provider-supplied data. This field isn't verified.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<Object?> publicData;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> taskId;

  /// Legacy TEE attestation payload. Clients preserve this value exactly; historical proofs may encode it as an object or a JSON string.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<Object?> teeAttestation;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReclaimRequestProof &&
          other.identifier == identifier &&
          other.claimData == claimData &&
          _deepEquality.equals(other.signatures, signatures) &&
          _deepEquality.equals(other.witnesses, witnesses) &&
          other.extractedParameterValues == extractedParameterValues &&
          other.publicData == publicData &&
          other.taskId == taskId &&
          other.teeAttestation == teeAttestation;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (identifier.hashCode) +
      (claimData.hashCode) +
      (signatures.hashCode) +
      (witnesses.hashCode) +
      (extractedParameterValues == null ? 0 : extractedParameterValues!.hashCode) +
      (publicData == null ? 0 : publicData!.hashCode) +
      (taskId == null ? 0 : taskId!.hashCode) +
      (teeAttestation == null ? 0 : teeAttestation!.hashCode);

  @override
  String toString() =>
      'ReclaimRequestProof[identifier=$identifier, claimData=$claimData, signatures=$signatures, witnesses=$witnesses, extractedParameterValues=$extractedParameterValues, publicData=$publicData, taskId=$taskId, teeAttestation=$teeAttestation]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'identifier'] = this.identifier;
    json[r'claimData'] = this.claimData;
    json[r'signatures'] = this.signatures;
    json[r'witnesses'] = this.witnesses;
    if (this.extractedParameterValues != null) {
      json[r'extractedParameterValues'] = this.extractedParameterValues;
    } else {
      json[r'extractedParameterValues'] = null;
    }
    if (this.publicData.isPresent) {
      final value = this.publicData.value;
      json[r'publicData'] = value;
    }
    if (this.taskId.isPresent) {
      final value = this.taskId.value;
      json[r'taskId'] = value;
    }
    if (this.teeAttestation.isPresent) {
      final value = this.teeAttestation.value;
      json[r'teeAttestation'] = value;
    }
    return json;
  }

  /// Clones this instance of [ReclaimRequestProof] and returns a new one where some of the
  /// properties have changed.
  ReclaimRequestProof copyWith({
    String? identifier,
    ReclaimRequestProofClaimData? claimData,
    List<String>? signatures,
    List<ReclaimRequestProofWitnessesInner>? witnesses,
    Object? extractedParameterValues,
    bool extractedParameterValuesSetToNull = false,
    Optional<Object?>? publicData,
    Optional<int?>? taskId,
    Optional<Object?>? teeAttestation,
  }) =>
      ReclaimRequestProof(
        identifier: identifier ?? this.identifier,
        claimData: claimData ?? this.claimData,
        signatures: signatures ?? this.signatures,
        witnesses: witnesses ?? this.witnesses,
        extractedParameterValues:
            extractedParameterValuesSetToNull ? null : extractedParameterValues ?? this.extractedParameterValues,
        publicData: publicData ?? this.publicData,
        taskId: taskId ?? this.taskId,
        teeAttestation: teeAttestation ?? this.teeAttestation,
      );

  /// Returns a new [ReclaimRequestProof] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReclaimRequestProof? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'identifier'), 'Required key "ReclaimRequestProof[identifier]" is missing from JSON.');
        assert(json[r'identifier'] != null, 'Required key "ReclaimRequestProof[identifier]" has a null value in JSON.');
        assert(json.containsKey(r'claimData'), 'Required key "ReclaimRequestProof[claimData]" is missing from JSON.');
        assert(json[r'claimData'] != null, 'Required key "ReclaimRequestProof[claimData]" has a null value in JSON.');
        assert(json.containsKey(r'signatures'), 'Required key "ReclaimRequestProof[signatures]" is missing from JSON.');
        assert(json[r'signatures'] != null, 'Required key "ReclaimRequestProof[signatures]" has a null value in JSON.');
        assert(json.containsKey(r'witnesses'), 'Required key "ReclaimRequestProof[witnesses]" is missing from JSON.');
        assert(json[r'witnesses'] != null, 'Required key "ReclaimRequestProof[witnesses]" has a null value in JSON.');
        assert(json.containsKey(r'extractedParameterValues'),
            'Required key "ReclaimRequestProof[extractedParameterValues]" is missing from JSON.');
        return true;
      }());

      return ReclaimRequestProof(
        identifier: mapValueOfType<String>(json, r'identifier')!,
        claimData: ReclaimRequestProofClaimData.fromJson(json[r'claimData'])!,
        signatures: json[r'signatures'] is Iterable
            ? (json[r'signatures'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        witnesses: ReclaimRequestProofWitnessesInner.listFromJson(json[r'witnesses']),
        extractedParameterValues: mapValueOfType<Object>(json, r'extractedParameterValues'),
        publicData: json.containsKey(r'publicData')
            ? Optional.present(mapValueOfType<Object>(json, r'publicData'))
            : const Optional.absent(),
        taskId: json.containsKey(r'taskId')
            ? Optional.present(mapValueOfType<int>(json, r'taskId'))
            : const Optional.absent(),
        teeAttestation: json.containsKey(r'teeAttestation')
            ? Optional.present(mapValueOfType<Object>(json, r'teeAttestation'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ReclaimRequestProof> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReclaimRequestProof>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReclaimRequestProof.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReclaimRequestProof> mapFromJson(dynamic json) {
    final map = <String, ReclaimRequestProof>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReclaimRequestProof.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReclaimRequestProof-objects as value to a dart map
  static Map<String, List<ReclaimRequestProof>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ReclaimRequestProof>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReclaimRequestProof.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'identifier',
    'claimData',
    'signatures',
    'witnesses',
    'extractedParameterValues',
  };
}
