import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

Future<void> main(List<String> arguments) async {
  if (arguments.length != 2) {
    throw ArgumentError('Usage: project_builder_client_openapi.dart <source> <output>');
  }

  final source = File(arguments[0]);
  final output = File(arguments[1]);
  final document = _requiredMap(_plainValue(loadYaml(await source.readAsString())), 'OpenAPI document');
  final operationIds = <String>{
    'BootstrapVerificationClient',
    'CreateVerificationAttestorAuth',
    'PatchVerificationClaimant',
    'ReportVerificationEvent',
    'ResolveVerificationRuntimeConfig',
    'SubmitVerificationClientResult',
  };
  // OpenAPI Generator 7.25.0 emits invalid Dart for the bootstrap graph's
  // scalar-or-object `ConsentText`, empty-object theme schemas, and enum defaults.
  // Keep only those two responses untyped; all request schemas and the other
  // direct endpoint responses remain generated from Builder's source contract.
  final untypedResponseOperationIds = <String>{'BootstrapVerificationClient', 'PatchVerificationClaimant'};
  final paths = <String, Object?>{};

  for (final path in _requiredMap(document['paths'], 'OpenAPI paths').entries) {
    final methods = <String, Object?>{};
    for (final method in _requiredMap(path.value, 'OpenAPI path methods').entries) {
      final operation = _requiredMap(method.value, 'OpenAPI operation');
      final operationId = operation['operationId'];
      if (operationId is! String || !operationIds.contains(operationId)) continue;
      methods[method.key] = <String, Object?>{
        ...operation,
        if (untypedResponseOperationIds.contains(operationId)) 'responses': _untypedResponses(operation['responses']),
      };
    }
    if (methods.isNotEmpty) paths[path.key] = methods;
  }

  final componentReferences = <String>{};
  _collectComponentReferences(paths, componentReferences);
  final sourceComponents = _requiredMap(document['components'], 'OpenAPI components');
  final components = <String, Map<String, Object?>>{};
  while (componentReferences.isNotEmpty) {
    final reference = componentReferences.first;
    componentReferences.remove(reference);
    final match = RegExp(r'^#/components/([^/]+)/([^/]+)$').firstMatch(reference);
    if (match == null) continue;
    final group = match.group(1)!;
    final name = match.group(2)!;
    final sourceGroup = _requiredMap(sourceComponents[group], 'OpenAPI component group $group');
    final value = sourceGroup[name];
    if (value == null) throw StateError('Missing component $reference');
    final projectedGroup = components.putIfAbsent(group, () => <String, Object?>{});
    if (projectedGroup.containsKey(name)) continue;
    projectedGroup[name] = value;
    _collectComponentReferences(value, componentReferences);
  }
  // The Dart OpenAPI generator keeps only declared properties of an object. An
  // open object (`additionalProperties: true`) with one declared field would
  // drop all others, so remove the declared properties and keep it a
  // `Map<String, Object>`. Enums like `device.category` are enforced by the SDK
  // collector instead.
  for (final schema in (components['schemas'] ?? const <String, Object?>{}).values) {
    _openInlineObjects(schema);
  }
  await output.writeAsString(
    const JsonEncoder.withIndent('  ').convert(<String, Object?>{
      'openapi': document['openapi'],
      'info': document['info'],
      'servers': document['servers'],
      'paths': paths,
      'components': <String, Object?>{...components, 'securitySchemes': sourceComponents['securitySchemes']},
    }),
  );
}

void _openInlineObjects(Object? schema) {
  if (schema is! Map) return;
  final properties = schema['properties'];
  if (properties is! Map) return;
  for (final property in properties.values) {
    if (property is! Map || property.containsKey(r'$ref')) continue;
    if (property['type'] == 'object' && property['additionalProperties'] == true && property['properties'] != null) {
      property.remove('properties');
    } else {
      _openInlineObjects(property);
    }
  }
}

Map<String, Object?> _untypedResponses(Object? value) {
  return <String, Object?>{
    for (final entry in _requiredMap(value, 'OpenAPI responses').entries)
      entry.key: <String, Object?>{
        'description': _requiredMap(entry.value, 'OpenAPI response')['description'] ?? 'HTTP ${entry.key}',
      },
  };
}

void _collectComponentReferences(Object? value, Set<String> references) {
  if (value is Map) {
    final reference = value[r'$ref'];
    if (reference is String) references.add(reference);
    for (final nestedValue in value.values) {
      _collectComponentReferences(nestedValue, references);
    }
  } else if (value is List) {
    for (final nestedValue in value) {
      _collectComponentReferences(nestedValue, references);
    }
  }
}

Map<String, Object?> _requiredMap(Object? value, String name) {
  if (value is! Map) throw FormatException('$name must be an object');
  return <String, Object?>{for (final entry in value.entries) entry.key.toString(): entry.value};
}

Object? _plainValue(Object? value) {
  if (value is YamlMap) {
    return <String, Object?>{for (final entry in value.entries) entry.key.toString(): _plainValue(entry.value)};
  }
  if (value is YamlList) return <Object?>[for (final item in value) _plainValue(item)];
  return value;
}
