import 'package:json_annotation/json_annotation.dart';
import 'package:meta/meta.dart';

import 'providers.dart';

part 'create_claim.g.dart';

@JsonSerializable()
class ProviderClaimData {
  final String provider;
  final String parameters;
  final String owner;
  final int timestampS;
  final String context;
  final String identifier;
  final int epoch;

  const ProviderClaimData({
    required this.provider,
    required this.parameters,
    required this.owner,
    required this.timestampS,
    required this.context,
    required this.identifier,
    required this.epoch,
  });

  factory ProviderClaimData.fromJson(Map<String, dynamic> json) => _$ProviderClaimDataFromJson(json);

  Map<String, dynamic> toJson() => _$ProviderClaimDataToJson(this);
}

/// How a witness attested the claim, as carried in `witnesses[].claimAttestation`.
///
/// Every Verification Client emits the same envelope so consumers branch on
/// [VerificationCredentials.type] rather than on which client produced the
/// proof. This SDK's attestor runs alongside the client, so it always reports
/// `embedded-attestor`; portals reports `confidential-space`. Consumers read
/// an absent `type` as this value, so proofs minted before the field existed
/// keep verifying unchanged.
///
/// Declared top-level because `json_serializable` writes defaults into the
/// generated file's own scope, where a class static isn't in scope.
const embeddedAttestorType = 'embedded-attestor';

@JsonSerializable()
class VerificationCredentials {
  @JsonKey(defaultValue: embeddedAttestorType)
  final String type;
  @JsonKey(name: 'attestor_address')
  final String attestorAddress;
  @JsonKey(name: 'claim_signature')
  final String claimSignature;
  @JsonKey(includeIfNull: false, name: 'attestation_report')
  final String? attestationReport;

  const VerificationCredentials({
    this.type = embeddedAttestorType,
    required this.attestorAddress,
    required this.claimSignature,
    this.attestationReport,
  });

  factory VerificationCredentials.fromJson(Map<String, dynamic> json) => _$VerificationCredentialsFromJson(json);

  Map<String, dynamic> toJson() => _$VerificationCredentialsToJson(this);
}

@JsonSerializable()
class WitnessData {
  final String id;
  final String url;
  @JsonKey(includeIfNull: false)
  final VerificationCredentials? claimAttestation;

  WitnessData({required this.id, required this.url, this.claimAttestation});

  factory WitnessData.fromJson(Map<String, dynamic> json) => _$WitnessDataFromJson(json);

  Map<String, dynamic> toJson() => _$WitnessDataToJson(this);
}

@JsonSerializable()
final class CreateClaimOutput {
  final String identifier;
  final ProviderClaimData claimData;
  final List<String> signatures;
  final List<WitnessData> witnesses;
  @JsonKey(includeIfNull: false)
  final int? taskId;
  final Object? publicData;
  // Used for tracking the proof by provider request
  @JsonKey(includeIfNull: false)
  DataProviderRequest? providerRequest;

  CreateClaimOutput({
    required this.identifier,
    required this.claimData,
    required this.signatures,
    required this.witnesses,
    required this.publicData,
    this.taskId,
    this.providerRequest,
  });

  CreateClaimOutput copyWith({int? taskId, Object? publicData}) {
    return CreateClaimOutput(
      identifier: identifier,
      claimData: claimData,
      signatures: signatures,
      witnesses: witnesses,
      providerRequest: providerRequest,
      taskId: taskId,
      publicData: publicData ?? this.publicData,
    );
  }

  factory CreateClaimOutput.fromJson(Map<String, dynamic> json) => _$CreateClaimOutputFromJson(json);

  Map<String, dynamic> toJson() => _$CreateClaimOutputToJson(this);

  static List<CreateClaimOutput> fromMeChainJson(Map<String, dynamic> json) {
    final taskId = json['taskId'] as int;
    final data = json['data'] as List<dynamic>;

    return data.map((item) {
      final createClaimOutput = CreateClaimOutput.fromJson(item);
      return createClaimOutput.copyWith(taskId: taskId);
    }).toList();
  }
}

@immutable
class ExtractedData {
  final String url;
  final Map<String, String> headers;
  final String cookies;
  final String requestBody;
  final String method;
  final List<ResponseRedaction> responseRedactions;
  final Map<String, String> witnessParams;
  final List<ResponseMatch> responseMatches;
  final String? geoLocation;
  final WriteRedactionMode? writeRedactionMode;

  const ExtractedData({
    required this.url,
    required this.headers,
    required this.cookies,
    required this.requestBody,
    required this.method,
    required this.responseRedactions,
    required this.witnessParams,
    required this.responseMatches,
    required this.geoLocation,
    required this.writeRedactionMode,
  });

  ExtractedData copyWith({
    String? url,
    Map<String, String>? headers,
    String? cookies,
    String? requestBody,
    String? method,
    List<ResponseRedaction>? responseRedactions,
    Map<String, String>? witnessParams,
    List<ResponseMatch>? responseMatches,
    String? geoLocation,
    WriteRedactionMode? writeRedactionMode,
  }) {
    return ExtractedData(
      url: url ?? this.url,
      headers: headers ?? this.headers,
      cookies: cookies ?? this.cookies,
      requestBody: requestBody ?? this.requestBody,
      method: method ?? this.method,
      responseRedactions: responseRedactions ?? this.responseRedactions,
      witnessParams: witnessParams ?? this.witnessParams,
      responseMatches: responseMatches ?? this.responseMatches,
      geoLocation: geoLocation ?? this.geoLocation,
      writeRedactionMode: writeRedactionMode ?? this.writeRedactionMode,
    );
  }
}

class StepMeta {
  final String title;
  final int iconIndex;

  const StepMeta({required this.title, required this.iconIndex});
}
