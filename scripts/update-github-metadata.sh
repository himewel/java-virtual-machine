#!/usr/bin/env bash
# Updates the GitHub repository description and topics.
# Requires: gh CLI authenticated with repo admin access.
# Usage: ./scripts/update-github-metadata.sh [owner/repo]

set -euo pipefail

REPO="${1:-himewel/java-virtual-machine}"

DESCRIPTION="A simplified Java Virtual Machine implemented in VHDL for Altera Cyclone III FPGAs, with Quartus synthesis and ModelSim RTL simulation."

TOPICS_JSON='{
  "names": [
    "altera",
    "computer-architecture",
    "cyclone-iii",
    "digital-systems",
    "embedded-systems",
    "fpga",
    "java",
    "java-virtual-machine",
    "jvm",
    "modelsim",
    "quartus",
    "unipampa",
    "vhdl"
  ]
}'

echo "Updating description for ${REPO}..."
gh repo edit "${REPO}" --description "${DESCRIPTION}"

echo "Updating topics for ${REPO}..."
gh api "repos/${REPO}/topics" \
  --method PUT \
  -H "Accept: application/vnd.github+json" \
  --input - <<< "${TOPICS_JSON}"

echo "Done."
gh repo view "${REPO}" --json description,repositoryTopics
