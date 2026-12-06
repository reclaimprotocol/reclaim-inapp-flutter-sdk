import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/reclaim_inapp_sdk.dart';

void main() {
  test('carries Hawkeye interceptorSettings only for a HAWKEYE recipe', () {
    HttpProvider convert(String interceptorType) => BuilderRecipeAdapter.toHttpProvider({
      'providerId': 'p',
      'initialUrl': 'https://example.test',
      'clientOptions': {
        'inapp': {
          'interceptorOptions': {
            'interceptorType': interceptorType,
            'interceptorSettings': '{"interceptionMethod":"GETTER_SETTER"}',
          },
        },
      },
      'requests': [
        {'url': 'https://example.test/api', 'method': 'GET'},
      ],
    });

    expect(convert('HAWKEYE').interceptorSettings, '{"interceptionMethod":"GETTER_SETTER"}');
    expect(convert('MSWJS').interceptorSettings, isNull);
  });

  test('converts legacy-compatible Builder recipes in server order', () {
    final providers = BuilderRecipeAdapter.toHttpProviders([
      {
        'providerId': 'first',
        'provider': {'id': 'first', 'name': 'Example provider', 'logoUrl': 'https://example.test/logo.png'},
        'resolvedVersion': '1.0.0',
        'initialUrl': 'https://example.test/login',
        'geoLocation': '{{DYNAMIC_GEO}}',
        'jsUserScripts': 'window.reclaim = true;',
        'clientOptions': {
          'inapp': {
            'interceptorOptions': {'interceptorType': 'HAWKEYE', 'isDocumentRequestReplayEnabled': false},
            'userAgents': {'android': 'android-agent'},
          },
        },
        'requests': [
          {
            'url': 'https://example.test/api/me',
            'method': 'GET',
            'requestBodyTemplate': '{"account":"{{context.accountId}}"}',
            'headers': {'x-api-key': '{{context.SECRET_apiKey}}', 'x-client': 'reclaim-mobile'},
            'responseMatches': [
              {'type': 'contains', 'value': '{{email}}'},
            ],
            'responseRedactions': [
              {'jsonPath': 'email'},
            ],
          },
        ],
      },
      {
        'providerId': 'second',
        'initialUrl': 'https://second.test',
        'requests': [
          {'url': 'https://second.test/api', 'method': 'POST'},
        ],
      },
    ]);

    expect(providers.map((provider) => provider.name), ['first', 'second']);
    expect(providers.first.displayName, 'Example provider');
    expect(providers.first.logoUrl, 'https://example.test/logo.png');
    expect(providers.first.requestData.single.method, RequestMethodType.GET);
    expect(providers.first.geoLocation, '{{DYNAMIC_GEO}}');
    expect(providers.first.customInjection, 'window.reclaim = true;');
    expect(providers.first.userAgent?.android, 'android-agent');
    expect(providers.first.disableRequestReplay, isTrue);
    expect(providers.first.requestData.single.bodySniff?.template, '{"account":"{{context.accountId}}"}');
    expect(providers.first.requestData.single.headers, {
      'x-api-key': '{{context.SECRET_apiKey}}',
      'x-client': 'reclaim-mobile',
    });
    expect(providers.first.requestData.single.responseMatches.single.value, '{{email}}');
    expect(providers.first.requestData.single.responseRedactions.single.jsonPath, 'email');
  });

  test('supports every HTTP method carried by the WebView interception pipeline', () {
    final recipe = {
      'providerId': 'provider',
      'initialUrl': 'https://example.test',
      'requests': [
        {'url': 'https://example.test/get', 'method': 'GET'},
        {'url': 'https://example.test/post', 'method': 'POST'},
        {'url': 'https://example.test/put', 'method': 'PUT'},
        {'url': 'https://example.test/patch', 'method': 'PATCH'},
        {'url': 'https://example.test/delete', 'method': 'DELETE'},
      ],
    };

    final provider = BuilderRecipeAdapter.toHttpProvider(recipe);

    expect(provider.requestData.map((request) => request.method), [
      RequestMethodType.GET,
      RequestMethodType.POST,
      RequestMethodType.PUT,
      RequestMethodType.PATCH,
      RequestMethodType.DELETE,
    ]);
    expect(
      () => BuilderRecipeAdapter.toHttpProvider({
        ...recipe,
        'requests': [
          {'url': 'https://example.test', 'method': 'OPTIONS'},
        ],
      }),
      throwsFormatException,
    );
  });

  test('preserves different client options for each request', () {
    final provider = BuilderRecipeAdapter.toHttpProvider({
      'providerId': 'provider',
      'initialUrl': 'https://example.test',
      'additionalClientOptions': {'providerOption': true, 'shared': 'provider'},
      'requests': [
        {
          'url': 'https://example.test/api/one',
          'additionalClientOptions': {'userAgent': 'one'},
        },
        {
          'url': 'https://example.test/api/two',
          'additionalClientOptions': {'userAgent': 'two'},
        },
      ],
    });

    expect(provider.additionalClientOptions, {'providerOption': true, 'shared': 'provider'});
    expect(provider.requestData[0].additionalClientOptions, {'userAgent': 'one'});
    expect(provider.requestData[1].additionalClientOptions, {'userAgent': 'two'});
  });

  test('ignores Builder allowed JavaScript request metadata', () {
    final provider = BuilderRecipeAdapter.toHttpProvider({
      'providerId': 'provider',
      'initialUrl': 'https://example.test',
      'requests': [
        {'url': 'https://example.test/api', 'method': 'GET'},
      ],
      'allowedJsRequests': [
        {
          'required': 'not-a-boolean',
          'multiple': false,
          'templateParams': 'not-an-array',
          'templateParamsMode': 'unknown',
        },
      ],
    });

    expect(provider.requestData.single.method, RequestMethodType.GET);
  });
}
