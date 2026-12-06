# Get an attestor authentication request with curl

This guide shows you how to call the Reclaim SDK API directly with `curl` to
initialize a session and obtain an *attestor authentication request*. You then
pass that authentication request to an attestor when you create a claim.

Use this guide when you're integrating from a language or environment that the
Reclaim SDKs don't cover, when you're debugging a failing verification, or when
you want to understand what the SDKs do on your behalf.

## Before you begin

Gather the following:

*   **Application ID** (`appId`): the address-style identifier of your
    application, for example `0x1234...`.
*   **Application secret** (`appSecret`): the private key that pairs with your
    application ID. Keep it on a server. Never ship it in a client app.
*   **Provider ID** (`providerId`): the identifier of the provider you want to
    verify against.

Install the following tools:

*   `curl`
*   `jq`, to read JSON responses.
*   Node.js with [ethers](https://docs.ethers.org/), or an equivalent library in
    your language, to sign the session payload.

The examples use the production API host. To target another environment, replace
the host in every request:

```bash
export RECLAIM_API="https://api.reclaimprotocol.org"
export APP_ID="0xYourAppId"
export PROVIDER_ID="your-provider-id"
```

## How the flow works

Claim creation involves three parties: your backend, the Reclaim SDK API, and an
attestor.

1.  Your backend signs a payload with the application secret and calls the
    Reclaim SDK API to create a session. The API returns a session ID and the
    resolved provider version.
2.  Your backend calls the attestor-auth endpoint with the same signature and
    timestamp. The API returns an authentication request: a signed grant that
    tells the attestor your session is allowed to create claims.
3.  Your client passes the authentication request to the attestor in the
    `createClaim` message.

The signature and timestamp you generate in step 1 are reused in step 2. Don't
generate a new timestamp between the two calls.

## Step 1: Sign the session payload

The `signature` field is an Ethereum `personal_sign` signature over the
`keccak256` hash of a compact JSON payload that contains the provider ID and a
timestamp.

The payload must serialize with no whitespace and with `providerId` before
`timestamp`. Any other ordering or spacing produces a different hash, and the
API rejects the signature.

Save the following as `sign.js`:

```js
const { ethers } = require('ethers');

const providerId = process.env.PROVIDER_ID;
const appSecret = process.env.APP_SECRET;
const timestamp = Date.now().toString();

// Key order and the absence of whitespace both matter.
const payload = JSON.stringify({ providerId, timestamp });
const hash = ethers.getBytes(ethers.keccak256(ethers.toUtf8Bytes(payload)));
const signature = new ethers.Wallet(appSecret).signMessageSync(hash);

console.log(JSON.stringify({ timestamp, signature }));
```

Run it and export the results:

```bash
eval "$(APP_SECRET=0xYourAppSecret node sign.js | jq -r '
  "export TIMESTAMP=\(.timestamp) SIGNATURE=\(.signature)"')"
```

The timestamp is epoch time in **milliseconds**, sent as a string. A timestamp
in seconds fails validation.

## Step 2: Initialize a session

Send the signed payload to the session endpoint:

```bash
curl -sS -X POST "$RECLAIM_API/api/sdk/init/session" \
  -H 'Content-Type: application/json' \
  -d "$(jq -n \
    --arg providerId "$PROVIDER_ID" \
    --arg appId "$APP_ID" \
    --arg timestamp "$TIMESTAMP" \
    --arg signature "$SIGNATURE" \
    '{providerId: $providerId,
      appId: $appId,
      timestamp: $timestamp,
      signature: $signature,
      versionNumber: ""}')" | jq .
```

### Request fields

| Field | Type | Description |
| --- | --- | --- |
| `providerId` | string | The provider to verify against. |
| `appId` | string | Your application ID. |
| `timestamp` | string | Epoch milliseconds, from step 1. |
| `signature` | string | The signature from step 1. |
| `versionNumber` | string | The provider version you want. Use an empty string to accept any version. |

### Response

The response is plain JSON:

```json
{
  "sessionId": "abc123...",
  "resolvedProviderVersion": "1.4.0",
  "sessionToken": "eyJhbGciOi..."
}
```

Export the values you need in the next step:

```bash
export SESSION_ID="abc123..."
export RESOLVED_VERSION="1.4.0"
```

`resolvedProviderVersion` is the concrete version the API selected. Step 3
requires this resolved value, not the `versionNumber` you requested.

### Optional: Mark the session as started

Report session progress so that it appears correctly in the dashboard:

```bash
curl -sS -X POST "$RECLAIM_API/api/sdk/update/session" \
  -H 'Content-Type: application/json' \
  -d "$(jq -n --arg sessionId "$SESSION_ID" \
    '{sessionId: $sessionId, status: "USER_INIT_VERIFICATION"}')"
```

This call is optional. It doesn't affect whether the attestor accepts your
claim.

## Step 3: Request the attestor authentication request

Call the attestor-auth endpoint with the session ID from step 2 and the same
signature and timestamp from step 1:

```bash
curl -sS -X POST "$RECLAIM_API/api/sdk/attestorauth/session" \
  -H 'Content-Type: application/json' \
  -d "$(jq -n \
    --arg appId "$APP_ID" \
    --arg providerId "$PROVIDER_ID" \
    --arg sessionId "$SESSION_ID" \
    --arg signature "$SIGNATURE" \
    --arg timestamp "$TIMESTAMP" \
    --arg resolvedVersion "$RESOLVED_VERSION" \
    '{appId: $appId,
      providerId: $providerId,
      sessionId: $sessionId,
      signature: $signature,
      timestamp: $timestamp,
      resolvedVersion: $resolvedVersion}')" \
  | tee auth.b64 | base64 -d | jq .
```

### Request fields

| Field | Type | Description |
| --- | --- | --- |
| `appId` | string | Your application ID. |
| `providerId` | string | The provider ID from step 2. |
| `sessionId` | string | The session ID returned in step 2. |
| `signature` | string | The signature from step 1. Don't re-sign. |
| `timestamp` | string | The timestamp from step 1. Don't regenerate. |
| `resolvedVersion` | string | The `resolvedProviderVersion` returned in step 2. |

This endpoint takes no authorization header. The signature and timestamp pair is
the credential.

### Response

The response body is **base64-encoded JSON**, not JSON. Decode it before you
parse it:

```bash
base64 -d < auth.b64 | jq .
```

The decoded object is the authentication request:

```json
{
  "data": {
    "id": "...",
    "createdAt": 1739880000,
    "expiresAt": 1739880900,
    "hostWhitelist": []
  },
  "signature": "MEUCIQD..."
}
```

| Field | Description |
| --- | --- |
| `data` | The claims the attestor grants, such as the allowed hosts and an expiry. Treat this object as opaque and forward it unchanged. |
| `signature` | Standard-base64 Ethereum signature over the protobuf-encoded `data`. |

An empty response body is a valid response. It means the attestor doesn't
require authentication for this application and provider, so you create the
claim without an `authRequest` field.

The authentication request is short-lived. Request it as part of each
verification rather than caching it across sessions.

## Step 4: Create a claim with the authentication request

Attestors don't expose a REST endpoint for claim creation, so this step isn't a
`curl` call. An attestor accepts a `createClaim` RPC over a WebSocket
connection, typically `wss://attestor.reclaimprotocol.org/ws`. Use the
[attestor-core](https://github.com/reclaimprotocol/attestor-core) client, a
Reclaim SDK, or your own WebSocket client.

Whichever client you use, add the decoded authentication request to the
`createClaim` message under the `authRequest` key:

```json
{
  "name": "http",
  "params": { "url": "https://api.example.com/profile", "method": "GET" },
  "secretParams": { "cookieStr": "..." },
  "ownerPrivateKey": "0x...",
  "authRequest": {
    "data": { "id": "...", "expiresAt": 1739880900, "hostWhitelist": [] },
    "signature": "MEUCIQD..."
  }
}
```

Note the following:

*   Forward `data` and the decoded signature bytes unchanged.
*   Some transports, such as native TEE attestor clients, expect `authRequest`
    as a single base64 string instead of an object. In that case, send
    the original response body unchanged.
*   The URL you claim against must match the host whitelist in `data`. A
    mismatch fails at the attestor, not at the SDK API.

## Reference

### Endpoints

| Purpose | Method and path |
| --- | --- |
| Initialize a session | `POST /api/sdk/init/session` |
| Update session status | `POST /api/sdk/update/session` |
| Request attestor auth | `POST /api/sdk/attestorauth/session` |

All three are relative to the SDK API host, `https://api.reclaimprotocol.org` by
default.

### Environment hosts

| Service | Default URL |
| --- | --- |
| SDK API | `https://api.reclaimprotocol.org` |
| Attestor WebSocket | `wss://attestor.reclaimprotocol.org/ws` |
| Attestor browser RPC | `https://attestor.reclaimprotocol.org:444/browser-rpc` |

## Troubleshooting

**`400` or `401` from `/api/sdk/init/session`**

The signature doesn't match. Confirm that you hashed the compact JSON
`{"providerId":"...","timestamp":"..."}` with `keccak256`, signed the resulting
hash with `personal_sign`, and sent the same timestamp in the request body that
you signed.

**A response that contains "session already exists"**

Treat this as an expired or reused session. Generate a new timestamp and
signature and start again from step 1.

**Empty body from `/api/sdk/attestorauth/session`**

This is a success case, not an error. Attestor authentication isn't required for
this application and provider. Create the claim without an `authRequest` field.

**`jq` reports a parse error on the attestor-auth response**

You're parsing the raw response. Pipe it through `base64 -d` first.

**The attestor rejects the claim as unauthorized**

Check the following:

*   The `expiresAt` value in `data` hasn't passed.
*   The host you're claiming against appears in the host whitelist in `data`.
*   `resolvedVersion` in step 3 matched `resolvedProviderVersion` from step 2.
