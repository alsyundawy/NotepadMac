#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
EXPECTED_VERSION="$(tr -d '[:space:]' <"${ROOT_DIR}/VERSION")"

if [[ -z ${EXPECTED_VERSION} ]]; then
  printf "FAIL: VERSION file is empty\n" >&2
  exit 1
fi

check_contains() {
  local file_path="$1"
  local needle="$2"
  if [[ ! -f ${file_path} ]]; then
    printf "FAIL: Missing required file: %s\n" "${file_path}" >&2
    exit 1
  fi
  if ! grep -Fq "${needle}" "${file_path}"; then
    printf "FAIL: '%s' does not contain expected version '%s'\n" "${file_path}" "${needle}" >&2
    exit 1
  fi
  printf "OK: %s matches %s\n" "$(basename "${file_path}")" "${needle}"
}

check_contains "${ROOT_DIR}/Sources/NotepadMac/Models/AppMetadata.swift" "public static let version = \"${EXPECTED_VERSION}\""
check_contains "${ROOT_DIR}/Resources/Info.plist" "<string>${EXPECTED_VERSION}</string>"
check_contains "${ROOT_DIR}/sonar-project.properties" "sonar.projectVersion=${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/_config.yml" "version: \"${EXPECTED_VERSION}\""
check_contains "${ROOT_DIR}/index.html" "v${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/README.md" "${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/README-id.md" "${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/DOCNOTE.md" "${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/CHANGELOG.md" "[${EXPECTED_VERSION}]"
check_contains "${ROOT_DIR}/GUIDE.md" "${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/SPEC.md" "${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/WIKI.md" "${EXPECTED_VERSION}"
check_contains "${ROOT_DIR}/DEPLOYMENT.md" "${EXPECTED_VERSION}"

printf "PASS: All NotepadMac artifacts synchronized at version %s\n" "${EXPECTED_VERSION}"
