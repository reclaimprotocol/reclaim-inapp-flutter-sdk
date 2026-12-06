import '../constants.dart';
import '../data/providers.dart';

/// Converts Builder recipes supported by the legacy mobile provider model.
///
/// This adapter is intentionally strict. Unsupported Builder fields are
/// rejected instead of being silently discarded.
class BuilderRecipeAdapter {
  const BuilderRecipeAdapter._();

  /// Converts [recipes] in the order returned by Builder.
  static List<HttpProvider> toHttpProviders(
    List<Map<String, dynamic>> recipes, {
    Map<String, String> Function(Map<String, dynamic> recipe)? templateParametersForRecipe,
  }) {
    return [
      for (var index = 0; index < recipes.length; index++)
        toHttpProvider(
          recipes[index],
          index: index,
          templateParameters: templateParametersForRecipe?.call(recipes[index]) ?? const {},
        ),
    ];
  }

  /// Converts one recipe that uses only supported provider-model features.
  static HttpProvider toHttpProvider(
    Map<String, dynamic> recipe, {
    int? index,
    Map<String, String> templateParameters = const {},
  }) {
    final providerId = _requiredString(recipe['providerId'], 'providerId', index);
    final initialUrl = _requiredString(recipe['initialUrl'], 'initialUrl', index);
    final requestsValue = recipe['requests'];
    if (requestsValue is! List) {
      throw FormatException('${_prefix(index)}requests must be an array');
    }

    if (recipe['preferAiAgent'] == true || recipe['verificationType'] == 'llm' || recipe['verificationType'] == 'AI') {
      throw FormatException('${_prefix(index)}AI recipes are not supported in Builder mobile mode');
    }
    final recipeOptions = recipe['additionalClientOptions'];
    if (recipeOptions != null && recipeOptions is! Map) {
      throw FormatException('${_prefix(index)}additionalClientOptions must be an object');
    }
    final webClientOptions = _webClientOptions(recipe, index);

    return HttpProvider(
      name: providerId,
      displayName: _providerBranding(recipe)?['name']?.toString(),
      logoUrl: _providerBranding(recipe)?['logoUrl']?.toString() ?? '',
      loginUrl: initialUrl,
      injectionType: webClientOptions.injectionType,
      verificationType: 'structured',
      version: recipe['resolvedVersion'],
      geoLocation: _optionalString(recipe['geoLocation'], 'geoLocation', index),
      customInjection: _optionalString(recipe['jsUserScripts'], 'jsUserScripts', index),
      userAgent: webClientOptions.userAgent,
      disableRequestReplay: webClientOptions.disableRequestReplay,
      interceptorSettings: webClientOptions.interceptorSettings,
      additionalClientOptions: recipeOptions == null ? null : _asMap(recipeOptions, 'additionalClientOptions', index),
      requestData: [
        for (var requestIndex = 0; requestIndex < requestsValue.length; requestIndex++)
          _toRequest(
            _asMap(requestsValue[requestIndex], 'requests[$requestIndex]', index),
            index: index,
            templateParameters: templateParameters,
          ),
      ],
      useIncognitoWebview: false,
    );
  }

  static Map<String, dynamic>? _providerBranding(Map<String, dynamic> recipe) {
    final provider = recipe['provider'];
    if (provider is! Map) return null;
    return <String, dynamic>{for (final entry in provider.entries) entry.key.toString(): entry.value};
  }

  static DataProviderRequest _toRequest(Object? value, {int? index, required Map<String, String> templateParameters}) {
    final request = _asMap(value, 'request', index);
    final method = _requiredString(request['method'] ?? 'GET', 'method', index).toUpperCase();
    try {
      RequestMethodType.fromString(method);
    } on Exception {
      throw FormatException('${_prefix(index)}Builder method $method is not supported by the mobile proof engine');
    }

    final requestBodyTemplate = request['requestBodyTemplate'];
    if (requestBodyTemplate != null && requestBodyTemplate is! String) {
      throw FormatException('${_prefix(index)}requestBodyTemplate must be a string');
    }
    final requestOptions = request['additionalClientOptions'] ?? request['clientOptions'];
    if (requestOptions != null && requestOptions is! Map) {
      throw FormatException('${_prefix(index)}additionalClientOptions must be an object');
    }

    return DataProviderRequest.fromJson({
      'url': _requiredString(request['url'], 'url', index),
      'urlType': request['urlType'] ?? _urlTypeFor(request['url']),
      'method': method,
      'responseMatches': request['responseMatches'] ?? const <dynamic>[],
      'responseRedactions': request['responseRedactions'] ?? const <dynamic>[],
      'writeRedactionMode': request['writeRedactionMode'],
      'headers': _interpolateHeaders(_stringMap(request['headers'], 'headers', index), templateParameters),
      if (requestOptions case final Map value)
        'additionalClientOptions': <String, dynamic>{
          for (final entry in value.entries) entry.key.toString(): entry.value,
        },
      if (requestBodyTemplate is String && requestBodyTemplate.isNotEmpty)
        'bodySniff': <String, dynamic>{'enabled': true, 'template': requestBodyTemplate},
      'credentials': request['credentials'] ?? 'include',
    });
  }

  static Map<String, String> _stringMap(Object? value, String field, int? index) {
    if (value == null) return const {};
    final map = _asMap(value, field, index);
    if (map.values.any((item) => item is! String)) {
      throw FormatException('${_prefix(index)}$field values must be strings');
    }
    return {for (final entry in map.entries) entry.key: entry.value.toString()};
  }

  static Map<String, String> _interpolateHeaders(Map<String, String> headers, Map<String, String> parameters) {
    if (headers.isEmpty || parameters.isEmpty) return headers;
    return {
      for (final entry in headers.entries)
        entry.key: entry.value.replaceAllMapped(templateParamRegex, (match) {
          final parameter = match.group(1);
          return parameter == null ? match.group(0)! : parameters[parameter] ?? match.group(0)!;
        }),
    };
  }

  static _WebClientOptions _webClientOptions(Map<String, dynamic> recipe, int? index) {
    final value = recipe['clientOptions'];
    if (value == null) return const _WebClientOptions();
    final clientOptions = _asMap(value, 'clientOptions', index);
    final inappValue = clientOptions['inapp'];
    if (inappValue == null) return const _WebClientOptions();
    final inapp = _asMap(inappValue, 'clientOptions.inapp', index);
    final interceptorValue = inapp['interceptorOptions'];
    final interceptor = interceptorValue == null
        ? const <String, dynamic>{}
        : _asMap(interceptorValue, 'clientOptions.inapp.interceptorOptions', index);
    final interceptorType = interceptor['interceptorType'];
    final injectionType = interceptorType == null
        ? InjectionType.HAWKEYE
        : InjectionType.fromString(
            _requiredString(interceptorType, 'clientOptions.inapp.interceptorOptions.interceptorType', index),
          );
    if (injectionType == InjectionType.UNKNOWN) {
      throw FormatException('${_prefix(index)}clientOptions.inapp.interceptorOptions.interceptorType is unsupported');
    }
    final userAgentsValue = inapp['userAgents'];
    final userAgents = userAgentsValue == null
        ? null
        : _asMap(userAgentsValue, 'clientOptions.inapp.userAgents', index);
    return _WebClientOptions(
      injectionType: injectionType,
      userAgent: userAgents == null
          ? null
          : UserAgentSettings(
              android: _optionalString(userAgents['android'], 'clientOptions.inapp.userAgents.android', index),
              ios: _optionalString(userAgents['ios'], 'clientOptions.inapp.userAgents.ios', index),
            ),
      disableRequestReplay: interceptor['isDocumentRequestReplayEnabled'] is bool
          ? !(interceptor['isDocumentRequestReplayEnabled'] as bool)
          : null,
      // Only Hawkeye reads these settings in the in-app SDK.
      interceptorSettings: injectionType == InjectionType.HAWKEYE
          ? _optionalString(
              interceptor['interceptorSettings'],
              'clientOptions.inapp.interceptorOptions.interceptorSettings',
              index,
            )
          : null,
    );
  }

  static String? _optionalString(Object? value, String field, int? index) {
    if (value == null) return null;
    if (value is! String) {
      throw FormatException('${_prefix(index)}$field must be a string');
    }
    return value.isEmpty ? null : value;
  }

  static String _urlTypeFor(Object? url) {
    return url is String && url.contains('{{') ? 'TEMPLATE' : 'CONSTANT';
  }

  static Map<String, dynamic> _asMap(Object? value, String field, int? index) {
    if (value is! Map) {
      throw FormatException('${_prefix(index)}$field must be an object');
    }
    return <String, dynamic>{for (final entry in value.entries) entry.key.toString(): entry.value};
  }

  static String _requiredString(Object? value, String field, int? index) {
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('${_prefix(index)}$field must be a non-empty string');
    }
    return value;
  }

  static String _prefix(int? index) => index == null ? 'Builder recipe: ' : 'Builder recipe $index: ';
}

class _WebClientOptions {
  const _WebClientOptions({
    this.injectionType = InjectionType.HAWKEYE,
    this.userAgent,
    this.disableRequestReplay,
    this.interceptorSettings,
  });

  final InjectionType injectionType;
  final UserAgentSettings? userAgent;
  final String? interceptorSettings;
  final bool? disableRequestReplay;
}
