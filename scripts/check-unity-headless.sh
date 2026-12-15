#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
unity_editor="${UNITY_EDITOR:-}"

if [[ -z "$unity_editor" ]]; then
    unity_editor="$(command -v Unity || command -v unity-editor || true)"
elif [[ ! -x "$unity_editor" ]]; then
    unity_editor="$(command -v "$unity_editor" || true)"
fi

if [[ -z "$unity_editor" || ! -x "$unity_editor" ]]; then
    cat >&2 <<'EOF'
Unity Editor was not found. Install the Unity Editor version listed in
ProjectSettings/ProjectVersion.txt, then set UNITY_EDITOR to its executable,
or add Unity/Unity Hub's Editor executable to PATH.
EOF
    exit 127
fi

log_file="$(mktemp "${TMPDIR:-/tmp}/quiet-ledger-unity.XXXXXX")"
echo "Running Unity headless import/compile check. Log: $log_file"

set +e
"$unity_editor" \
    -batchmode \
    -nographics \
    -quit \
    -projectPath "$project_root" \
    -logFile "$log_file"
editor_status=$?
set -e

if grep -Eiq 'error CS[0-9]+|scripts have compiler errors|compilation failed' "$log_file"; then
    compile_errors=1
else
    compile_errors=0
fi

if [[ $editor_status -ne 0 || $compile_errors -ne 0 ]]; then
    echo "Unity headless check failed (Editor exit: $editor_status). Recent log:" >&2
    tail -n 60 "$log_file" >&2
    exit 1
fi

echo "Unity imported the project and completed the script compile check."
echo "Full log: $log_file"
