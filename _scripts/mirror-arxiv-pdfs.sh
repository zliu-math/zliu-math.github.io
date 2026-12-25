#!/usr/bin/env bash
# Mirror the four publicly available arXiv papers authored by Ziran Liu.
# Download original PDF files, never overwrite existing files, and verify page counts.
# Run from the repository root.
set -euo pipefail
mkdir -p assets/pdf
download_pdf() {
  local version="$1" filename="$2" pages="$3"
  local target="assets/pdf/$filename"
  if [[ -f "$target" ]]; then
    printf 'Already present: %s\n' "$target"
  else
    local tmp
    tmp="$(mktemp)"
    if ! curl --fail --location --silent --show-error --retry 3 --retry-delay 2 --connect-timeout 20 --max-time 180 "https://arxiv.org/pdf/$version" -o "$tmp"; then
      rm -f "$tmp"; return 1
    fi
    if [[ "$(head -c 5 "$tmp")" != "%PDF-" ]] || [[ "$(pdfinfo "$tmp" | awk '/^Pages:/ {print $2}')" != "$pages" ]]; then
      echo "PDF validation failed for $version" >&2
      rm -f "$tmp"; return 1
    fi
    mv "$tmp" "$target"
  fi
  [[ "$(head -c 5 "$target")" == "%PDF-" ]]
  [[ "$(pdfinfo "$target" | awk '/^Pages:/ {print $2}')" == "$pages" ]]
  sha256sum "$target"
}
download_pdf '2608.17366v2' '2608.17366v2.pdf' '27'
download_pdf '2611.26906v1' '2611.26906v1.pdf' '16'
download_pdf '2612.01142v1' '2612.01142v1.pdf' '33'
download_pdf '2612.41102v1' '2612.41102v1.pdf' '47'
