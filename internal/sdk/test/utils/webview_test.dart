import 'package:flutter_test/flutter_test.dart';
import 'package:reclaim_inapp_sdk/src/data/providers.dart';
import 'package:reclaim_inapp_sdk/src/webview_utils.dart';

void testResult(ConvertedTemplateResult actual, ConvertedTemplateResult expected) {
  expect(actual.$1, expected.$1);
  expect(actual.$2, expected.$2);
  expect(actual.$3, expected.$3);
}

void main() {
  group('convertTemplateToRegex', () {
    test('should create regex template', () {
      testResult(convertTemplateToRegex(template: '{{name}}'), ('(.*?)', ['name'], ['name']));
      testResult(convertTemplateToRegex(template: '{{name}}', matchTypeOverride: MatchType.LAZY), (
        '(.*?)',
        ['name'],
        ['name'],
      ));
      testResult(convertTemplateToRegex(template: '{{name}}', matchTypeOverride: MatchType.GREEDY), (
        '(.*)',
        ['name'],
        ['name'],
      ));
      testResult(convertTemplateToRegex(template: '{{name_GRD}}'), ('(.*)', ['name_GRD'], ['name_GRD']));
      testResult(convertTemplateToRegex(template: '{{name_GRD}}', matchTypeOverride: MatchType.LAZY), (
        '(.*)',
        ['name_GRD'],
        ['name_GRD'],
      ));
      testResult(convertTemplateToRegex(template: '{{name}}', parameters: {'name': 'example'}), (
        'example',
        ['name'],
        [],
      ));
      testResult(convertTemplateToRegex(template: ''), ('', [], []));
      testResult(convertTemplateToRegex(template: 'name'), ('name', [], []));
      testResult(convertTemplateToRegex(template: '{{hello}} {{world}}'), (
        '(.*?) (.*?)',
        ['hello', 'world'],
        ['hello', 'world'],
      ));
      testResult(convertTemplateToRegex(template: '{{hello}} {{world}}', parameters: {'hello': 'hi'}), (
        'hi (.*?)',
        ['hello', 'world'],
        ['world'],
      ));
      testResult(
        convertTemplateToRegex(template: '{{hello}} {{world}}', parameters: {'hello': 'hi', 'world': 'there'}),
        ('hi there', ['hello', 'world'], []),
      );
    });
  });

  // Rules from https://github.com/reclaimprotocol/reclaim-inapp-reactnative-sdk/issues/64
  const historyStart = '<h2 class="govuk-heading-m govuk-!-margin-top-0"';
  const lazyBeforeTag = '(?<history>$historyStart[\\s\\S]*?</p>)\\s*</div>\\s*</div>';
  const lazyBeforeMain = '(?<history>$historyStart[\\s\\S]*?)</main>';

  group('getRegexTemplateVariables', () {
    test('returns named groups in order', () {
      expect(getRegexTemplateVariables(r'(?<first>\w+) and (?<second>\d+)'), ['first', 'second']);
      expect(getRegexTemplateVariables(lazyBeforeMain), ['history']);
      expect(getRegexTemplateVariables(r'(?<año>\d{4})'), ['año']);
    });

    test('ignores a lazy quantifier followed by a tag', () {
      expect(getRegexTemplateVariables(lazyBeforeTag), ['history']);
      expect(getRegexTemplateVariables(r'(?<a>x+?<b>)'), ['a']);
    });

    test('ignores lookbehinds, escapes, and character classes', () {
      expect(getRegexTemplateVariables(r'(?<=x)(?<!y)(?<value>z)'), ['value']);
      expect(getRegexTemplateVariables(r'\(?<notGroup>(?<value>z)'), ['value']);
      expect(getRegexTemplateVariables(r'[(?<notGroup>](?<value>z)'), ['value']);
      expect(getRegexTemplateVariables(r'[\]](?<value>z)'), ['value']);
    });

    test('returns nothing without named groups', () {
      expect(getRegexTemplateVariables(r'(\w+)'), isEmpty);
      expect(getRegexTemplateVariables(''), isEmpty);
    });
  });

  group('getRegexParameterValues', () {
    const page = '<main>$historyStart>History</h2><div><div><p>2024</p> </div> </div></main>';

    test('extracts a value when the regex has a lazy quantifier before a tag', () {
      final match = RegExp(lazyBeforeTag, dotAll: true).firstMatch(page)!;
      final values = getRegexParameterValues(match, getRegexTemplateVariables(lazyBeforeTag).toList());
      expect(values, ['$historyStart>History</h2><div><div><p>2024</p>']);
    });

    test('takes values by group name before position', () {
      final match = RegExp(r'(\d+)-(?<year>\d{4})').firstMatch('12-2024')!;
      expect(getRegexParameterValues(match, ['year']), ['2024']);
    });

    test('falls back to position, and to null past the last group', () {
      final match = RegExp(r'(\d+)-(\d+)').firstMatch('12-34')!;
      expect(getRegexParameterValues(match, ['a', 'b', 'c']), ['12', '34', null]);
    });
  });
}
