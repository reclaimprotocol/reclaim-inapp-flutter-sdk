//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of reclaim_builder_bridge_api;

class ReclaimRequestProofWitnessesInnerClaimAttestation {
  /// Returns a new [ReclaimRequestProofWitnessesInnerClaimAttestation] instance.
  ReclaimRequestProofWitnessesInnerClaimAttestation({
    required this.type,
    required this.attestorAddress,
    required this.claimSignature,
    this.attestationReport = const Optional.absent(),
    this.teeAttestation = const Optional.absent(),
  });

  /// `embedded-attestor` — the in-app SDK and the browser extension, whose attestor signs the claim and may return its own `attestation_report`. `confidential-space` — portals, whose browser runtime signs inside a GCP Confidential Space and returns `tee_attestation`. Every client sets this explicitly.
  final ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum type;

  final String attestorAddress;

  final String claimSignature;

  /// `embedded-attestor` only, and optional even then: the attestor's own Confidential Space attestation as an RS256 JWT. Attestors in production sign claims without returning one.
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> attestationReport;

  /// `confidential-space` only: the runtime's TEE attestation, the same payload legacy proofs carry in the proof's top-level `teeAttestation`. Bound to the claim through `context.attestationNonce`. Preserve it exactly.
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
      other is ReclaimRequestProofWitnessesInnerClaimAttestation &&
          other.type == type &&
          other.attestorAddress == attestorAddress &&
          other.claimSignature == claimSignature &&
          other.attestationReport == attestationReport &&
          other.teeAttestation == teeAttestation;

  @override
  int get hashCode =>
      // ignore: unnecessary_parenthesis
      (type.hashCode) +
      (attestorAddress.hashCode) +
      (claimSignature.hashCode) +
      (attestationReport == null ? 0 : attestationReport!.hashCode) +
      (teeAttestation == null ? 0 : teeAttestation!.hashCode);

  @override
  String toString() =>
      'ReclaimRequestProofWitnessesInnerClaimAttestation[type=$type, attestorAddress=$attestorAddress, claimSignature=$claimSignature, attestationReport=$attestationReport, teeAttestation=$teeAttestation]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    json[r'type'] = this.type;
    json[r'attestor_address'] = this.attestorAddress;
    json[r'claim_signature'] = this.claimSignature;
    if (this.attestationReport.isPresent) {
      final value = this.attestationReport.value;
      json[r'attestation_report'] = value;
    }
    if (this.teeAttestation.isPresent) {
      final value = this.teeAttestation.value;
      json[r'tee_attestation'] = value;
    }
    return json;
  }

  /// Clones this instance of [ReclaimRequestProofWitnessesInnerClaimAttestation] and returns a new one where some of the
  /// properties have changed.
  ReclaimRequestProofWitnessesInnerClaimAttestation copyWith({
    ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum? type,
    String? attestorAddress,
    String? claimSignature,
    Optional<String?>? attestationReport,
    Optional<Object?>? teeAttestation,
  }) =>
      ReclaimRequestProofWitnessesInnerClaimAttestation(
        type: type ?? this.type,
        attestorAddress: attestorAddress ?? this.attestorAddress,
        claimSignature: claimSignature ?? this.claimSignature,
        attestationReport: attestationReport ?? this.attestationReport,
        teeAttestation: teeAttestation ?? this.teeAttestation,
      );

  /// Returns a new [ReclaimRequestProofWitnessesInnerClaimAttestation] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReclaimRequestProofWitnessesInnerClaimAttestation? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'attestor_address'),
            'Required key "ReclaimRequestProofWitnessesInnerClaimAttestation[attestor_address]" is missing from JSON.');
        assert(json[r'attestor_address'] != null,
            'Required key "ReclaimRequestProofWitnessesInnerClaimAttestation[attestor_address]" has a null value in JSON.');
        assert(json.containsKey(r'claim_signature'),
            'Required key "ReclaimRequestProofWitnessesInnerClaimAttestation[claim_signature]" is missing from JSON.');
        assert(json[r'claim_signature'] != null,
            'Required key "ReclaimRequestProofWitnessesInnerClaimAttestation[claim_signature]" has a null value in JSON.');
        return true;
      }());

      return ReclaimRequestProofWitnessesInnerClaimAttestation(
        type: ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum.fromJson(json[r'type']) ??
            ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum.embeddedAttestor,
        attestorAddress: mapValueOfType<String>(json, r'attestor_address')!,
        claimSignature: mapValueOfType<String>(json, r'claim_signature')!,
        attestationReport: json.containsKey(r'attestation_report')
            ? Optional.present(mapValueOfType<String>(json, r'attestation_report'))
            : const Optional.absent(),
        teeAttestation: json.containsKey(r'tee_attestation')
            ? Optional.present(mapValueOfType<Object>(json, r'tee_attestation'))
            : const Optional.absent(),
      );
    }
    return null;
  }

  static List<ReclaimRequestProofWitnessesInnerClaimAttestation> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReclaimRequestProofWitnessesInnerClaimAttestation>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReclaimRequestProofWitnessesInnerClaimAttestation.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReclaimRequestProofWitnessesInnerClaimAttestation> mapFromJson(dynamic json) {
    final map = <String, ReclaimRequestProofWitnessesInnerClaimAttestation>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReclaimRequestProofWitnessesInnerClaimAttestation.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReclaimRequestProofWitnessesInnerClaimAttestation-objects as value to a dart map
  static Map<String, List<ReclaimRequestProofWitnessesInnerClaimAttestation>> mapListFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final map = <String, List<ReclaimRequestProofWitnessesInnerClaimAttestation>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReclaimRequestProofWitnessesInnerClaimAttestation.listFromJson(
          entry.value,
          growable: growable,
        );
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'attestor_address',
    'claim_signature',
  };
}

/// `embedded-attestor` — the in-app SDK and the browser extension, whose attestor signs the claim and may return its own `attestation_report`. `confidential-space` — portals, whose browser runtime signs inside a GCP Confidential Space and returns `tee_attestation`. Every client sets this explicitly.
enum ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum {
  embeddedAttestor._(r'embedded-attestor'),
  confidentialSpace._(r'confidential-space'),
  unknownDefaultOpenApi._(r'unknown_default_open_api'),
  ;

  /// Instantiate a new enum with the provided value.
  const ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum._(this._value);

  /// The underlying value of this enum member.
  final String _value;

  @override
  String toString() => _value;

  /// Encodes this enum as a value suitable for JSON.
  String toJson() => _value;

  /// Returns the instance of [ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum] that was successfully decoded
  /// from the passed [value] on success, null otherwise.
  static ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum? fromJson(dynamic value) =>
      ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnumTypeTransformer().decode(value);

  /// Returns a [List] containing instances of [ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum]
  /// that were successfully decoded from the passed [JSON][json].
  static List<ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum> listFromJson(
    dynamic json, {
    bool growable = false,
  }) {
    final result = <ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }
}

/// Transformation class that can [encode] an instance of [ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum] to String,
/// and [decode] dynamic data back to [ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum].
class ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnumTypeTransformer {
  factory ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnumTypeTransformer() =>
      _instance ??= const ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnumTypeTransformer._();

  const ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnumTypeTransformer._();

  String encode(ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum data) => data._value;

  /// Returns the instance of [ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum] that was successfully decoded
  /// from the passed [data] value on success, null otherwise.
  ///
  /// If [allowNull] is true and the [dynamic value][data] cannot be decoded successfully,
  /// then null is returned. However, if [allowNull] is false and the [dynamic value][data]
  /// cannot be decoded successfully, then an [UnimplementedError] is thrown.
  ///
  /// The [allowNull] is very handy when an API changes and a new enum value is added or removed,
  /// and users are still using an old app with the old code.
  ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum? decode(dynamic data, {bool allowNull = true}) {
    if (data is ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum) {
      return data;
    }
    if (data != null) {
      switch (data) {
        case r'embedded-attestor':
          return ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum.embeddedAttestor;
        case r'confidential-space':
          return ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum.confidentialSpace;
        case r'unknown_default_open_api':
          return ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum.unknownDefaultOpenApi;
        default:
          return ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnum.unknownDefaultOpenApi;
      }
    }
    return null;
  }

  /// The singleton instance of this transformer.
  static ReclaimRequestProofWitnessesInnerClaimAttestationTypeEnumTypeTransformer? _instance;
}
