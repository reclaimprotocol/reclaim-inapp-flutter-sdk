# Use Builder mode

Use a Builder link when it contains `api=2` and a non-empty `sessionId` query
parameter:

```text
https://verify.example.com/?sessionId=<session-id>&api=2&redirect_uri=<consumer-uri>
```

The parser retains the original URI, including Consumer-owned query parameters
such as redirect parameters. It does not parse a Builder link as legacy
`template` JSON.

Links without `api=2`, or with another value, use the legacy signed-template
flow. A link with `api=2` but no non-empty `sessionId` is invalid and raises a
`FormatException`; it never falls back to legacy parsing.

## Configure Builder

`BuilderVerificationClient.fromConfiguredOverride()` works with no override: it
targets `ReclaimBuilderVerificationOverride.defaultBaseUrl` (production
Builder) as the in-app SDK Verification Client. Set `baseUrl` only for another
Builder deployment. The HTTPS and non-legacy-origin rules below still apply.

Create one `BuilderVerificationClient` for the app. `baseUrl` must be an HTTPS
URL and `vcId` must be the UUID of the registered Verification Client selected
when the session was created. The client sends `vcId` as `x-reclaim-vc-id` on
each Builder request. `baseUrl` cannot be `https://api.reclaimprotocol.org`;
that origin remains exclusive to legacy mode.

`vcId` identifies the registered Verification Client. It is a public routing
identifier, not an authentication credential. It is separate from
`claimantClientId`, the per-installation claimant device identity. Do not put a
Verification Client signing secret or a callback-encryption key in the app;
Builder owns signing, encryption, and result delivery.

The SDK generates the direct Builder transport from
`builder/packages/app/openapi.yaml`. It calls these session endpoints:
`bootstrap`, `runtime-config`, `claimant`, `events`, `attestor-auth`, and
`results`. Do not add paths, event names, or wire models by hand. After the
contract changes, regenerate the Dart client:

```sh
./tool/generate_builder_bridge_client.sh
```

The generator projects only those Verification Client operations and their
request models. The projector keeps open request objects (such as the claimant
`device`) as maps instead of typing only their declared fields. It resolves its OpenAPI source in two steps: an explicit
`BUILDER_OPENAPI` environment variable (a local file path or an `http(s)`
URL), otherwise Builder's production contract at
`https://build.reclaimprotocol.org/openapi.yaml`. `BUILDER_BRIDGE_OPENAPI`
still works as an alias for `BUILDER_OPENAPI`; neither variable introduces a
bridge service, they only select an OpenAPI source. The script prints the
resolved source before it generates, so a missing `BUILDER_OPENAPI` is visible
instead of silently regenerating against production.

Point `BUILDER_OPENAPI` at a local Builder instance to test an unreleased
contract:

```sh
BUILDER_OPENAPI=http://localhost:4001/openapi.yaml ./tool/generate_builder_bridge_client.sh
```

Or point it at the OpenAPI file in a local Builder checkout:

```sh
BUILDER_OPENAPI=/path/to/builder/packages/app/openapi.yaml ./tool/generate_builder_bridge_client.sh
```

The projection uses the SDK's existing Dart `yaml` dependency; it does not
require Builder's `node_modules`.

You can configure the client directly or through the SDK override registry:

```dart
import 'package:reclaim_inapp_sdk/overrides.dart';
import 'package:reclaim_inapp_sdk/reclaim_inapp_sdk.dart';

// Production Builder, no override needed.
final builderClient = BuilderVerificationClient.fromConfiguredOverride();

// Staging or local Builder.
ReclaimOverride.set(
  const ReclaimBuilderVerificationOverride(baseUrl: 'https://staging.build.example.test'),
);
```

`verificationClientId` defaults to
`ReclaimBuilderVerificationOverride.inAppSdkVerificationClientId`, the in-app
SDK's fixed verification client id. Set it explicitly only when the host acts
as a different Verification Client, such as the verifier app.

For direct Dart integrations, the override also accepts an optional
`httpClient`. Use it to apply host networking policy without replacing the
generated Builder API client.

Builder overrides configure transport only. Builder bootstrap data remains
authoritative for the session, resolved provider recipes, organization and
application branding, attestor authorization, lifecycle events, and result
submission. Legacy provider, application-info, and session overrides continue
to apply only to legacy links.

The Builder server owns `ATTESTOR_AUTH_PRIVATE_KEY`; never include it in a
mobile build or host override. When that server key is configured, the
session-scoped attestor endpoint returns the legacy base64 authorization token
and the SDK forwards it to the selected proof transport. An empty `200` or
`204` response means authorization is not configured, so Builder proof creation
continues without an `authRequest`. The SDK fetches authorization just before each Builder recipe runs and never
caches it across sessions; the server's default token lifetime is 15 minutes.

| Override | Builder mode | Legacy mode |
| --- | --- | --- |
| `ReclaimBuilderVerificationOverride` | Configures the Builder URL, verification client id (defaults to the in-app SDK's fixed id), and optional HTTP client; the URL defaults to production Builder | Ignored |
| `ReclaimFeatureFlagData` | Applies to supported shared proof-engine behavior | Applies |
| `LogConsumerOverride` | Applies | Applies |
| `ReclaimProviderOverride` | Ignored; the resolved Builder recipe is authoritative | Applies |
| `ReclaimSessionOverride` | Ignored; Builder owns its session lifecycle | Applies |
| `AppInfo` | Ignored; Builder bootstrap branding and theme are authoritative | Applies |

Builder bootstrap carries the feature configuration resolved when the session
was created. `BuilderVerificationSession.load` runs in this order: bootstrap,
`verification_client_opened`, the diagnostics event (diagnostic mode only), the
claimant patch, `runtime-config` with `claimantClientId` and `clientVersion`,
then `verification_client_ready`. Builder derives the operating system from the
claimant details, so the refresh runs after the patch; if the patch fails,
operating-system rules do not apply. If the refresh fails, the SDK keeps the
bootstrap configuration so that verification can still start.

`clientVersion` defaults to the SDK package version and can be overridden with
`load(clientVersion:)`. Values outside 1 to 64 characters are omitted. It is
first-write-wins and self-asserted. Builder also reads the `sdk/` token of the
`reclaim-api-client` header, so pass it explicitly when a host-supplied
`httpClient` may not send that header.

For each flag, the SDK first checks
`providerValues[currentProviderId]`, then `values`, then the safe SDK default.
This keeps a provider-scoped rule from affecting other providers in the same
session. Remote-capable flags never call the legacy feature-flag API in Builder
mode. Explicit `ReclaimFeatureFlagData` developer overrides still take
precedence.

## Run a session

Load the session, run its recipes in order, then report and submit the terminal
outcome. Persist `claimantClientId` for the installation. The add-to-app module
reuses the SDK's existing persistent device identity, which keeps Builder
claimant identity consistent with legacy mobile diagnostics.
`collectBuilderClaimantDetails` reports the app and SDK versions, device model,
CPU architecture and bitness, phone/tablet form factor, operating-system
version, time zone, locale, orientation, viewport, and physical display once
when the client connects to each Builder session.

Builder bootstrap may include organization branding in `session.application`
(`id`, `name`, and optional `logoUrl`) and provider branding in each recipe's
`provider` object (`id`, `name`, and optional `logoUrl`). The SDK consumes
these fields when present and keeps verification working when optional
branding fields are absent.

```dart
final session = await BuilderVerificationSession.load(
  client: builderClient,
  sessionId: link.sessionId!,
  claimantClientId: claimantClientId,
);
final result = await ReclaimVerification.of(context).startBuilderVerification(
  session: session,
);

await session.submitResult(status: 'success', results: result.results);
```

`startBuilderVerification` uses the existing proof engine but does not call
legacy session or provider endpoints. It returns raw proofs from that engine
and Builder-ready `results`; it does not submit results itself. `results` preserves
nested witness `claimAttestation` data without rebuilding or locally verifying
the proof. Builder records the terminal outcome as part of durable result
storage, so clients must not report `verification_success` before submitting.

`submitResult` and `submitResultWithRetry` report the submission lifecycle
themselves: `verification_result_submitting` before the attempt, and
`verification_result_submission_failed` — with the real one-based `attempt`
number and a bounded `problem` — when the attempt throws. Both reports are
best-effort and cannot change the submission's own outcome, so a host must not
report either event itself; doing so double-reports the same attempt to
Builder.

`verification_result_submitting` also carries `expectedProviderCount`,
`completedProviderCount`, `expectedRequestCount`, `completedRequestCount`, and
`completedProofCount`, derived from the session's recipes and the `results`
being submitted. A host cannot pass its own counts; the SDK derives them so a
session that submits fewer completed proofs than its recipes expect — a
PARTIAL result — is identifiable from this one event.

For Builder sessions, scalar context values resolve as `{{context.key}}`, then
`{{context_key}}`, then `{{key}}`. A lower-priority alias is used only when the
recipe does not use a higher-priority spelling. A recipe `scriptParamValues`
entry with the same exact key, including an empty value, takes precedence.
The rule applies to URLs, headers, bodies, response matches and redactions,
custom injection, and interceptor-created claims. Builder-owned `reclaimSessionId` and
`attestationNonce` are not exposed as bare aliases. Legacy requests keep their
existing parameter behavior.

A `422` response with reason `invalid-proof` is terminal. Builder has already
stored an error result for the session, so the SDK never retries it and the host
must not submit another result. The failure event carries the problem reason
code `INVALID_PROOF` with `retryable: false`.

If bootstrap, recipe conversion, proof generation, or result submission fails,
stop the Builder flow and report the applicable canonical failure event. Do not
retry the request as a legacy link. For a rejected or error outcome, submit the
corresponding `status` and problem data when Builder can accept a result.

## Recipe compatibility

`BuilderRecipeAdapter` maps supported Builder recipes to the existing mobile
provider model. It preserves `GET`, `POST`, `PUT`, `PATCH`, and `DELETE`, static
request headers, request bodies, geolocation, provider scripts, and provider-
or request-specific TLS client options. It rejects unknown HTTP methods,
malformed option objects, and AI recipes instead of silently dropping them.

Verification Clients do not evaluate `allowedJsRequests`, including its
`required`, `multiple`, or template fields. Provider scripts can initiate
normal proof creation; Consumers enforce proof requirements with `verifyProof`.
The mobile script runtime does not implement `window.Reclaim.refetch` or
`window.Reclaim.browserRequest`; those methods are available only in the portal.
