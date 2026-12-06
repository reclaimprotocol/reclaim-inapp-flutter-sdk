import 'dart:io';

void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln('Usage: dart run tool/fix_builder_bridge_codegen.dart <generated-dir>');
    exitCode = 64;
    return;
  }

  final generatedDir = arguments.single;
  if (!_narrowProviderValues(generatedDir) ||
      !_encodePathParameters(generatedDir) ||
      !_decodeUnknownEnumValues(generatedDir) ||
      !_defaultLegacyAttestationType(generatedDir)) {
    exitCode = 1;
  }
}

bool _narrowProviderValues(String generatedDir) {
  final model = File('$generatedDir/model/verification_runtime_config.dart');
  final source = model.readAsStringSync();
  const generated = "Optional.present(mapCastOfType<String, dynamic>(json, r'providerValues'))";
  const corrected = '''Optional.present(
                mapCastOfType<String, dynamic>(json, r'providerValues')?.map(
                  (providerId, values) => MapEntry(
                    providerId,
                    // OpenAPI Generator represents the nested object as dynamic;
                    // validate and narrow it to the declared map value type here.
                    (values as Map).cast<String, Object>(),
                  ),
                ),
              )''';

  if (source.contains(corrected)) return true; // Already repaired.

  final occurrences = generated.allMatches(source).length;
  if (occurrences != 1) {
    stderr.writeln('Expected one nested-map deserializer to repair, found $occurrences.');
    return false;
  }

  model.writeAsStringSync(source.replaceFirst(generated, corrected));
  return true;
}

/// OpenAPI Generator interpolates path parameters raw, so a session id with
/// `/`, `?` or `#` would change which URL is requested. Encode each one.
bool _encodePathParameters(String generatedDir) {
  final substitution = RegExp(r"\.replaceAll\('\{(\w+)\}', (\w+)\)");
  var replaced = 0;
  for (final file in Directory('$generatedDir/api').listSync().whereType<File>()) {
    final source = file.readAsStringSync();
    replaced += 'Uri.encodeComponent('.allMatches(source).length; // Rerun.
    final encoded = source.replaceAllMapped(substitution, (match) {
      replaced++;
      return ".replaceAll('{${match[1]}}', Uri.encodeComponent(${match[2]}))";
    });
    if (encoded != source) file.writeAsStringSync(encoded);
  }

  if (replaced == 0) {
    stderr.writeln('Expected path parameters to encode, found none.');
    return false;
  }

  return true;
}

/// With `enumUnknownDefaultCase`, OpenAPI Generator adds an
/// `unknownDefaultOpenApi` case but still decodes an unrecognised wire value
/// to null, which required fields then force-unwrap. Builder enums are
/// additive, so a value added server-side must decode to the unknown case.
bool _decodeUnknownEnumValues(String generatedDir) {
  final defaultBranch = RegExp(
    r"default:\n(\s+)if \(!allowNull\) \{\n\s+throw ArgumentError\('Unknown enum value to decode: \$data'\);\n\s+\}",
  );
  final enumName = RegExp(r'class (\w+)TypeTransformer');
  var repaired = 0;
  for (final file in Directory('$generatedDir/model').listSync().whereType<File>()) {
    final source = file.readAsStringSync();
    final name = enumName.firstMatch(source)?[1];
    if (name == null || !source.contains('$name.unknownDefaultOpenApi')) continue;
    if (source.contains('default:\n')) {
      final decoded = source.replaceAllMapped(
        defaultBranch,
        (match) => 'default:\n${match[1]}return $name.unknownDefaultOpenApi;',
      );
      if (decoded == source && !source.contains('return $name.unknownDefaultOpenApi;\n')) {
        stderr.writeln('Unrecognised enum decoder shape in ${file.path}.');
        return false;
      }
      if (decoded != source) file.writeAsStringSync(decoded);
      repaired++;
    }
  }

  if (repaired == 0) {
    stderr.writeln('Expected enum decoders to repair, found none.');
    return false;
  }
  return true;
}

/// Proofs minted before `claimAttestation.type` existed omit it, and the
/// contract reads an absent value as `embedded-attestor`. The generated model
/// requires the key, so default it at decode time instead.
bool _defaultLegacyAttestationType(String generatedDir) {
  const name = 'ReclaimRequestProofWitnessesInnerClaimAttestation';
  final model = File('$generatedDir/model/reclaim_request_proof_witnesses_inner_claim_attestation.dart');
  final source = model.readAsStringSync();
  const generated = "type: ${name}TypeEnum.fromJson(json[r'type'])!,";
  const corrected = "type: ${name}TypeEnum.fromJson(json[r'type']) ?? ${name}TypeEnum.embeddedAttestor,";
  // `dart format` may wrap the repaired line, so match its tail only.
  if (RegExp('\\?\\?\\s+${name}TypeEnum\\.embeddedAttestor,').hasMatch(source)) return true; // Already repaired.

  final requiredAsserts = RegExp(
    "\\s+assert\\(json(?:\\.containsKey\\(r'type'\\)|\\[r'type'\\] != null),\\s+'Required key \"$name\\[type\\]\" [^']+'\\);",
  );
  final requiredKey = RegExp(r"(static const requiredKeys = <String>\{\s+)'type',\s+");
  if (!source.contains(generated) ||
      requiredAsserts.allMatches(source).length != 2 ||
      requiredKey.allMatches(source).length != 1) {
    stderr.writeln('Unrecognised claim attestation decoder shape in ${model.path}.');
    return false;
  }

  model.writeAsStringSync(
    source
        .replaceFirst(generated, corrected)
        .replaceAll(requiredAsserts, '')
        .replaceFirstMapped(requiredKey, (match) => match[1]!),
  );
  return true;
}
