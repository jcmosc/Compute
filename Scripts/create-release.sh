#!/bin/bash
#
# Create (or update) the GitHub release for a tag and attach the XCFramework.
# Usage: ./Scripts/create-release.sh <tag> [<additional release notes>]
#
# Expects Scripts/create-xcframework.sh to have been run first. The gh CLI must
# be authenticated, and picks the repository from the current checkout (or GH_REPO).

set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: $0 <tag> [<additional release notes>]" >&2
  exit 1
fi

TAG="$1"
additional_notes="${2:-}"
REPOSITORY="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"

zip_path=".build/Xcode/Frameworks/Compute.xcframework.zip"
checksum="$(swift package compute-checksum "$zip_path")"
url="https://github.com/$REPOSITORY/releases/download/$TAG/Compute.xcframework.zip"

notes_path="$(mktemp)"
trap 'rm -f "$notes_path"' EXIT

# Start with the release notes that GitHub generates from the changes since the previous release.
gh api "repos/$REPOSITORY/releases/generate-notes" \
  -f tag_name="$TAG" \
  --jq .body > "$notes_path"
cat >> "$notes_path" <<NOTES

## Binary

Use the prebuilt \`Compute.xcframework\` from a Swift package:

\`\`\`swift
.binaryTarget(
    name: "Compute",
    url: "$url",
    checksum: "$checksum"
)
\`\`\`
NOTES

if [[ -n "$additional_notes" ]]; then
  printf '\n%s\n' "$additional_notes" >> "$notes_path"
fi

prerelease=()
if [[ "$TAG" == *-* ]]; then
  prerelease=(--prerelease)
fi

if gh release view "$TAG" > /dev/null 2>&1; then
  gh release upload "$TAG" "$zip_path" --clobber
  gh release edit "$TAG" --notes-file "$notes_path"
else
  gh release create "$TAG" "$zip_path" \
    --verify-tag \
    --title "Version $TAG" \
    --notes-file "$notes_path" \
    ${prerelease[@]+"${prerelease[@]}"}
fi
