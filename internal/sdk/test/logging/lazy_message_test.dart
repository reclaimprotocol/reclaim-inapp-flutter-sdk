import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';

void main() {
  test('a closure message is only built when the level is loggable', () {
    hierarchicalLoggingEnabled = true;
    final logger = Logger('lazy_message_test');
    var built = 0;
    String expensive() {
      built++;
      return 'expensive';
    }

    logger.level = Level.INFO;
    logger.finest(() => expensive());
    expect(built, 0, reason: 'must not build the payload on the default log level');

    logger.level = Level.ALL;
    logger.finest(() => expensive());
    expect(built, 1, reason: 'must build it in troubleshooting mode');
  });
}
