#!/usr/bin/env bash

set -euo pipefail

readonly SDK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly PRODUCTION_BUILDER_OPENAPI="https://build.reclaimprotocol.org/openapi.yaml"
readonly GENERATED_DIR="${SDK_ROOT}/lib/src/generated/builder_bridge_api"
readonly GENERATOR_TMP="$(mktemp -d)"
readonly PROJECTED_SPEC="${GENERATOR_TMP}/builder-client.openapi.yaml"

cleanup() {
	rm -rf "${GENERATOR_TMP}"
}
trap cleanup EXIT

# Resolution order: an explicit BUILDER_OPENAPI (a local file path or an
# http(s) URL), with BUILDER_BRIDGE_OPENAPI kept as an alias for compatibility,
# otherwise Builder's production contract. There is no adjacent-checkout
# fallback: this repository sits alongside Builder under devtools/, not
# project-new-tools/, so that path never matched a real checkout.
if [[ -n "${BUILDER_OPENAPI:-}" ]]; then
	RESOLVED_SPEC="${BUILDER_OPENAPI}"
	RESOLVED_SOURCE="BUILDER_OPENAPI"
elif [[ -n "${BUILDER_BRIDGE_OPENAPI:-}" ]]; then
	RESOLVED_SPEC="${BUILDER_BRIDGE_OPENAPI}"
	RESOLVED_SOURCE="BUILDER_BRIDGE_OPENAPI"
else
	RESOLVED_SPEC="${PRODUCTION_BUILDER_OPENAPI}"
	RESOLVED_SOURCE="production fallback"
fi

echo "Builder OpenAPI: ${RESOLVED_SPEC} (${RESOLVED_SOURCE})"

# The Dart projector reads a local file only (see project_builder_client_openapi.dart);
# it has no URL support and stays that way so the shell script owns all I/O.
# Download an http(s) source into the generator's temp directory first so the
# projector still receives a local path.
if [[ "${RESOLVED_SPEC}" =~ ^https?:// ]]; then
	OPENAPI_SPEC="${GENERATOR_TMP}/builder-openapi-source.yaml"
	if ! curl --fail --silent --show-error --location --output "${OPENAPI_SPEC}" "${RESOLVED_SPEC}"; then
		echo "Failed to download the Builder OpenAPI contract from ${RESOLVED_SPEC}" >&2
		exit 1
	fi
else
	OPENAPI_SPEC="${RESOLVED_SPEC}"
fi

dart run "${SDK_ROOT}/tool/project_builder_client_openapi.dart" "${OPENAPI_SPEC}" "${PROJECTED_SPEC}"

npx --yes @openapitools/openapi-generator-cli@2.41.0 generate \
	-g dart \
	-i "${PROJECTED_SPEC}" \
	-o "${GENERATOR_TMP}" \
	--additional-properties=pubName=reclaim_builder_bridge_api,pubLibrary=reclaim_builder_bridge_api,useFinalProperties=true,useOptional=true,enumUnknownDefaultCase=true

mkdir -p "${GENERATED_DIR}"
rsync --archive --delete "${GENERATOR_TMP}/lib/" "${GENERATED_DIR}/"
dart run "${SDK_ROOT}/tool/fix_builder_bridge_codegen.dart" "${GENERATED_DIR}"
dart format "${GENERATED_DIR}"
