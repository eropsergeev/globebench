#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

key_file=/tmp/anymodel_token
if [[ ! -s "$key_file" ]]; then
  echo "missing or empty API key: $key_file" >&2
  exit 1
fi

export ANYMODEL_API_KEY
ANYMODEL_API_KEY="$(< "$key_file")"

out_dir=runs/subject_anymodel_cx_gpt6astra
mkdir -p "$out_dir"
log_file="$out_dir/run.log"

if ! python3 -u harness.py \
  --items data/eval.parts \
  --judge-contracts data/judge_scoring_contracts.jsonl \
  --out "$out_dir" \
  --subject-model cx/gpt-6-astra \
  --subject-api-profile anymodel \
  --api-base https://anymodel.org/v1 \
  --api-key-env ANYMODEL_API_KEY \
  --subject-reasoning high \
  --subject-max-tokens 65536 \
  --concurrency 8 \
  --timeout 600 \
  --retries 0 2>&1 \
  | tee "$log_file"; then
  echo "run failed; see $log_file" >&2
  exit 1
fi

echo "run complete: $out_dir"
