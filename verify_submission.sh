#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

python3 - <<'PY'
import json
import pathlib
import subprocess

root = pathlib.Path.cwd()
metadata = json.loads((root / "metadata.json").read_text())
required = ["metadata.json", "download_model.sh", "REPORT.md", ".gitignore"]
missing = [name for name in required if not (root / name).is_file()]
assert not missing, f"missing required files: {missing}"
assert metadata["domain"] == "corporate_enterprise"
assert metadata["budget_laptop_claim"] is True
assert metadata["model"]["runtime"] == "llama.cpp"
assert metadata["model"]["quantization"] == "GGUF Q4_K_M"
assert len(metadata["test_prompts"]) == 2
assert len({item["prompt_id"] for item in metadata["test_prompts"]}) == 2
placeholders = []
for field, value in {
    "team_id": metadata["team_id"],
    "submitter.name": metadata["submitter"]["name"],
    "submitter.email": metadata["submitter"]["email"],
    "submitter.github_handle": metadata["submitter"]["github_handle"],
}.items():
    if value.startswith("REPLACE_WITH_"):
        placeholders.append(field)
if placeholders:
    print("required submission inputs: " + ", ".join(placeholders))
model_path = metadata["_runtime"]["model_path"]
ignored = subprocess.run(
    ["git", "check-ignore", "--quiet", "--", model_path], check=False
).returncode == 0
assert ignored, f"model path is not ignored by Git: {model_path}"
tracked_gguf = subprocess.run(
    ["git", "ls-files", "*.gguf"], check=True, capture_output=True, text=True
).stdout.strip()
assert not tracked_gguf, f"GGUF file is tracked: {tracked_gguf}"
print("metadata: valid")
print("test prompts: 2 unique prompts")
print("model weights: ignored and untracked")
if placeholders and not bool(__import__("os").environ.get("ALLOW_PLACEHOLDERS")):
    raise SystemExit(2)
PY

bash -n download_model.sh run_assistant.sh verify_submission.sh
printf 'shell syntax: valid\n'

if [[ -f model/qwen2.5-1.5b-instruct-q4_k_m.gguf ]]; then
  bash download_model.sh
else
  printf 'model integrity: deferred until download\n'
fi

printf 'submission checks: passed\n'
