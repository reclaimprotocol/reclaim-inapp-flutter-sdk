import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/data/providers.dart';
import 'package:reclaim_inapp_sdk/src/services/request_matcher.dart';
import 'package:reclaim_inapp_sdk/src/webview_utils.dart';

void main() {
  group('RequestMatcher URL matching', () {
    RequestMatcher matcherFor(String url, UrlType urlType) {
      final request = DataProviderRequest.fromJson({
        'url': url,
        'urlType': urlType.name,
        'method': 'GET',
        'responseMatches': [],
        'responseRedactions': [],
      });
      return RequestMatcher(
        devtoolProviderRequests: InjectionRequest.fromDataRequests([
          request,
        ], const {}).toList(),
      );
    }

    bool matches(RequestMatcher matcher, String url) {
      return matcher.findMatch({'url': url, 'method': 'GET'}).isNotEmpty;
    }

    test('a constant URL matches only that exact URL, since the claim proves the requested URL', () {
      final matcher = matcherFor(
        'https://studio.youtube.com/',
        UrlType.CONSTANT,
      );

      expect(matches(matcher, 'https://studio.youtube.com/'), isTrue);
      expect(
        matches(
          matcher,
          'https://studio.youtube.com/?approve_browser_access=true',
        ),
        isFalse,
      );
      expect(
        matches(matcher, 'https://studio.youtube.com/channel/UC123'),
        isFalse,
      );
      expect(
        matches(
          matcher,
          'https://example.com/?next=https://studio.youtube.com/',
        ),
        isFalse,
      );
    });

    test(
      'a template URL is anchored at the start and may match a longer URL',
      () {
        final matcher = matcherFor(
          'https://studio.youtube.com/{{query}}',
          UrlType.TEMPLATE,
        );

        expect(matches(matcher, 'https://studio.youtube.com/'), isTrue);
        expect(
          matches(
            matcher,
            'https://studio.youtube.com/?approve_browser_access=true',
          ),
          isTrue,
        );
        expect(
          matches(
            matcher,
            'https://example.com/?next=https://studio.youtube.com/',
          ),
          isFalse,
        );
      },
    );

    test('a template URL with a parameter in the path still matches a URL with a query', () {
      final matcher = matcherFor(
        'https://api.example.com/users/{{id}}/profile',
        UrlType.TEMPLATE,
      );

      expect(
        matches(matcher, 'https://api.example.com/users/42/profile?fields=all'),
        isTrue,
      );
    });
  });
}
