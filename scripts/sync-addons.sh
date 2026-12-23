#!/usr/bin/env bash
# Render Dockerfile and config.yaml from versions.env for the single add-on.
# Run after editing versions.env or running scripts/update-versions.sh.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repo_root}"

# shellcheck disable=SC1091
source "${repo_root}/versions.env"

slug="haos_turbo"
dir="${repo_root}/${slug}"
template="${repo_root}/scripts/Dockerfile.tmpl"

content="$(cat "${template}")"
for key in \
  HA_BASE_IMAGE V2RAY_CORE_VERSION XRAY_CORE_VERSION V2RAYA_VERSION \
  RULES_REPO RULES_REF ADDON_VERSION \
  V2RAY_SHA512_AMD64 V2RAY_SHA512_AARCH64 \
  XRAY_SHA512_AMD64 XRAY_SHA512_AARCH64 \
  V2RAYA_SHA256_AMD64 V2RAYA_SHA256_AARCH64; do
  value="${!key}"
  content="$(printf '%s' "${content}" | sed "s|__${key}__|${value}|g")"
done
printf '%s' "${content}" | sed "s|__SLUG__|${slug}|g" > "${dir}/Dockerfile"

cfg="${dir}/config.yaml"
sed -i -E "s|^version: .*|version: \"${ADDON_VERSION}\"|" "${cfg}"
sed -i -E '/^image:[[:space:]]*/d' "${cfg}"
if [[ -n "${IMAGE_PREFIX:-}" ]]; then
  sed -i -E "1a image: \"${IMAGE_PREFIX}/${slug}\"" "${cfg}"
fi

echo "synced ${slug} (version ${ADDON_VERSION}, v2ray-core ${V2RAY_CORE_VERSION}, rules ${RULES_REF})"
