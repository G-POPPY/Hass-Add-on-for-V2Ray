#!/usr/bin/env bash
# Check the latest upstream releases and update versions.env + all add-ons.
# Requires: curl, jq, awk, sha512sum/sha256sum (or OpenSSL).
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${repo_root}"

# shellcheck disable=SC1091
source "${repo_root}/versions.env"

api_get() {
  curl -fsSL --retry 3 --retry-delay 2 -H "Accept: application/vnd.github+json" "$1"
}

latest_release_tag() {
  api_get "https://api.github.com/repos/$1/releases/latest" | jq -r '.tag_name'
}

# v2rayA >= v2.4.0 embeds its own core and drops --v2ray-bin / bin_app selection.
# Stay on the newest v2.2.7.x release so external v2ray-core / Xray-core can be updated independently.
latest_v2raya_legacy_tag() {
  api_get "https://api.github.com/repos/v2rayA/v2rayA/releases?per_page=100" \
    | jq -r '[.[].tag_name | select(test("^v2\\.2\\.7\\.[0-9]+$"))] | first'
}

latest_rules_tag() {
  api_get "https://api.github.com/repos/${RULES_REPO}/tags?per_page=1" | jq -r '.[0].name'
}

sha512_of_dgst() {
  # .dgst format: "SHA2-512= <64 hex chars>"
  api_get "$1" | awk -F'= ' '/^SHA2-512=/ {print $2}'
}

sha256_of_txt() {
  api_get "$1" | awk '{print $1}'
}

echo "Checking upstream releases..."
new_v2ray="$(latest_release_tag v2fly/v2ray-core)"
new_xray="$(latest_release_tag XTLS/Xray-core)"
new_v2raya="$(latest_v2raya_legacy_tag)"
new_rules="$(latest_rules_tag)"

echo "  v2ray-core : ${V2RAY_CORE_VERSION} -> ${new_v2ray}"
echo "  Xray-core  : ${XRAY_CORE_VERSION} -> ${new_xray}"
echo "  v2rayA     : ${V2RAYA_VERSION} -> ${new_v2raya} (v2.2.7.x line)"
echo "  rules dat  : ${RULES_REF} -> ${new_rules}"

set_var() {
  local key="$1" value="$2" file="${repo_root}/versions.env"
  sed -i -E "s|^${key}=.*|${key}=${value}|" "${file}"
}

changed=0
if [[ "${new_v2ray}" != "${V2RAY_CORE_VERSION}" ]]; then
  set_var V2RAY_SHA512_AMD64 "$(sha512_of_dgst "https://github.com/v2fly/v2ray-core/releases/download/${new_v2ray}/v2ray-linux-64.zip.dgst")"
  set_var V2RAY_SHA512_AARCH64 "$(sha512_of_dgst "https://github.com/v2fly/v2ray-core/releases/download/${new_v2ray}/v2ray-linux-arm64-v8a.zip.dgst")"
  set_var V2RAY_CORE_VERSION "${new_v2ray}"
  changed=1
fi

if [[ "${new_xray}" != "${XRAY_CORE_VERSION}" ]]; then
  set_var XRAY_SHA512_AMD64 "$(sha512_of_dgst "https://github.com/XTLS/Xray-core/releases/download/${new_xray}/Xray-linux-64.zip.dgst")"
  set_var XRAY_SHA512_AARCH64 "$(sha512_of_dgst "https://github.com/XTLS/Xray-core/releases/download/${new_xray}/Xray-linux-arm64-v8a.zip.dgst")"
  set_var XRAY_CORE_VERSION "${new_xray}"
  changed=1
fi

if [[ "${new_v2raya}" != "${V2RAYA_VERSION}" ]]; then
  v2raya_ver="${new_v2raya#v}"
  set_var V2RAYA_SHA256_AMD64 "$(sha256_of_txt "https://github.com/v2rayA/v2rayA/releases/download/${new_v2raya}/v2raya_linux_x64_${v2raya_ver}.sha256.txt")"
  set_var V2RAYA_SHA256_AARCH64 "$(sha256_of_txt "https://github.com/v2rayA/v2rayA/releases/download/${new_v2raya}/v2raya_linux_arm64_${v2raya_ver}.sha256.txt")"
  set_var V2RAYA_VERSION "${new_v2raya}"
  changed=1
fi

if [[ "${new_rules}" != "${RULES_REF}" ]]; then
  set_var RULES_REF "${new_rules}"
  changed=1
fi

sed -i -E "s|^# Last checked: .*|# Last checked: $(date -u +%Y-%m-%d)|" "${repo_root}/versions.env"

if [[ "${changed}" -eq 1 ]]; then
  IFS='.' read -r major minor patch <<< "${ADDON_VERSION}"
  set_var ADDON_VERSION "${major}.${minor}.$((patch + 1))"
  echo "Upstream changed: bumped add-on version to ${major}.${minor}.$((patch + 1))"
  "${repo_root}/scripts/sync-addons.sh"
else
  echo "Already up to date."
fi
