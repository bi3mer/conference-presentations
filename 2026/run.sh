#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
npx -y @marp-team/marp-cli -s -w .
