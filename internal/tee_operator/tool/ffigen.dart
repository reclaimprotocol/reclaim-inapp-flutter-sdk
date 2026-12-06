import 'dart:io';

import 'package:ffigen/ffigen.dart';

Future<void> main() async {
  final packageRoot = Platform.script.resolve('../');
  await FfiGenerator(
    // Required. Output path for the generated bindings.
    output: Output(
      dart: DartOutput(path: packageRoot.resolve('lib/src/common/libreclaim/libreclaim.g.dart')),
      preamble: '''// ignore_for_file: type=lint, unused_element''',
    ),
    // Optional. Where to look for header files.
    input: Input(entryPoints: [packageRoot.resolve('src/libreclaim.h')]),
    // Optional. What declarations to generate bindings for.
    visitors: [Visitor(func: (node) => node.isIncluded = true)],
  ).generate();
}
