#!/usr/bin/env bash

set -e;

flutter config --enable-swift-package-manager

# `pod lib lint` resolves `Flutter` from CocoaPods trunk, whose stub podspec
# declares iOS 11.0. Xcode 27 rejects deployment targets below 15.0, so lint
# against a local Flutter pod that vendors the installed engine instead.
# Ask Flutter for its root rather than resolving the (often symlinked) binary
# with `readlink -f`, which older macOS readlink lacks.
FLUTTER_ROOT="${FLUTTER_ROOT:-$(flutter --version --machine \
    | sed -n 's/.*"flutterRoot": *"\([^"]*\)".*/\1/p')}"
[ -d "$FLUTTER_ROOT/bin/cache/artifacts/engine/ios/Flutter.xcframework" ] || {
    echo "Flutter iOS engine not found under '$FLUTTER_ROOT'; run flutter precache --ios" >&2
    exit 1
}
LINT_FLUTTER_POD="$(mktemp -d)"
trap 'rm -rf "$LINT_FLUTTER_POD"' EXIT
ln -s "$FLUTTER_ROOT/bin/cache/artifacts/engine/ios/Flutter.xcframework" \
    "$LINT_FLUTTER_POD/Flutter.xcframework"
cat > "$LINT_FLUTTER_POD/Flutter.podspec" <<'PODSPEC'
Pod::Spec.new do |s|
  s.name                = 'Flutter'
  s.version             = '1.0.0'
  s.summary             = 'Flutter engine, vendored for pod lib lint only.'
  s.homepage            = 'https://flutter.dev'
  s.license             = { :type => 'BSD' }
  s.author              = { 'Flutter Dev Team' => 'flutter-dev@googlegroups.com' }
  s.source              = { :git => 'https://github.com/flutter/engine', :tag => s.version.to_s }
  s.platform            = :ios, '15.0'
  s.vendored_frameworks = 'Flutter.xcframework'
end
PODSPEC

cd ios;
pod lib lint reclaim_tee_operator_flutter.podspec  --configuration=Debug --skip-tests --use-modular-headers --use-libraries --allow-warnings --include-podspecs="$LINT_FLUTTER_POD/Flutter.podspec"
pod lib lint reclaim_tee_operator_flutter.podspec  --configuration=Debug --skip-tests --use-modular-headers --allow-warnings --include-podspecs="$LINT_FLUTTER_POD/Flutter.podspec"
cd ../;
dart analyze;
dart format . --set-exit-if-changed;

# Validate the SwiftPM manifest parses/evaluates correctly (does not resolve
# dependencies, so it works without the Flutter-generated FlutterFramework).
swift package --package-path ios/reclaim_tee_operator_flutter dump-package > /dev/null

# Lint Swift sources (formatting check). --strict turns findings into errors so
# the gate fails, mirroring `dart format --set-exit-if-changed` above.
# To auto-fix locally, run:
#   swift format format --in-place --recursive ios/reclaim_tee_operator_flutter/Sources
swift format lint --strict --recursive ios/reclaim_tee_operator_flutter/Sources
