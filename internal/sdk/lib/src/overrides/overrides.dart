import '../data/app_info.dart' show AppInfo;
import '../data/feature_flag_data.dart' show ReclaimFeatureFlagData;
import '../data/providers_override.dart' show ReclaimProviderOverride;
import '../logging/override.dart' show LogConsumerOverride;
import '../services/capability/access_token.dart' show CapabilityAccessToken;
import '../services/version.dart' show SDKUpdateRequirement;
import '../utils/session/session_override.dart' show ReclaimSessionOverride;
import 'builder_verification.dart' show ReclaimBuilderVerificationOverride;
import 'override.dart';

export 'package:reclaim_inapp_sdk/src/data/app_info.dart' show AppInfo;
export 'package:reclaim_inapp_sdk/src/data/feature_flag_data.dart' show ReclaimFeatureFlagData;
export 'package:reclaim_inapp_sdk/src/data/providers_override.dart' show ReclaimProviderOverride;
export 'package:reclaim_inapp_sdk/src/logging/override.dart' show LogConsumerOverride, LogLevelChangeHandler;
export 'package:reclaim_inapp_sdk/src/utils/session/session_override.dart' show ReclaimSessionOverride;

export 'builder_verification.dart' show ReclaimBuilderVerificationOverride;
export 'override.dart';

interface class ReclaimOverrides {
  /// Direct Builder API transport configured for `api=2` sessions.
  static ReclaimBuilderVerificationOverride? get builderVerification {
    return ReclaimOverride.get<ReclaimBuilderVerificationOverride>();
  }

  static ReclaimFeatureFlagData? get featureFlag {
    return ReclaimOverride.get<ReclaimFeatureFlagData>();
  }

  static ReclaimProviderOverride? get provider {
    return ReclaimOverride.get<ReclaimProviderOverride>();
  }

  static LogConsumerOverride? get logsConsumer {
    return ReclaimOverride.get<LogConsumerOverride>();
  }

  static ReclaimSessionOverride? get session {
    return ReclaimOverride.get<ReclaimSessionOverride>();
  }

  static AppInfo? get appInfo {
    return ReclaimOverride.get<AppInfo>();
  }

  static CapabilityAccessToken? get capabilityAccessToken {
    return ReclaimOverride.get<CapabilityAccessToken>();
  }

  static SDKUpdateRequirement? get sdkUpdateRequirements {
    return ReclaimOverride.get<SDKUpdateRequirement>();
  }
}
