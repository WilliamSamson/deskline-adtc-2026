# Deskline — Offline Education Operations Assistant

An air-gapped document assistant for teachers, school administrators, and education officers working on CPU-only laptops. It turns curriculum excerpts and institutional policies into lesson plans, compliance tables, and administrative reports without sending source material to an external service.

## Runtime profile

- Model: Qwen2.5-1.5B-Instruct, GGUF Q4_K_M
- Runtime: `llama.cpp` (`llama-cli`)
- Hardware target: 4 vCPUs, 8 GB RAM, integrated graphics
- Network use: required only by `download_model.sh`; inference is local

## Setup

Install or copy a CPU build of `llama-cli` into `PATH`, then download the public model:

```bash
bash download_model.sh
```

The downloader verifies the expected file size, SHA-256 digest, and GGUF signature. Re-running it does not download an already verified model.

## Run

```bash
./run_assistant.sh --prompt "Draft a three-part lesson plan from this curriculum excerpt: ..."
./run_assistant.sh --file policy.txt
cat policy.txt | ./run_assistant.sh
```

The runner disables GPU offload and fixes the context window at 4,096 tokens to keep memory use predictable. Override generation length with `MAX_TOKENS`, for example `MAX_TOKENS=256 ./run_assistant.sh --file policy.txt`.

## Validate

```bash
./verify_submission.sh
adtc-profiler run --submission . --mode participant --output submission.json --skip-accuracy
```

`verify_submission.sh` performs local structural checks and makes no network requests. Omit `--skip-accuracy` for the complete profiler run.

## Submission contents

- `metadata.json`: evaluator configuration and two domain prompts
- `download_model.sh`: credential-free, verified model download
- `run_assistant.sh`: offline CPU inference entry point
- `verify_submission.sh`: deterministic pre-submission checks
- `REPORT.md`: design rationale and measured results

Model weights and profiler output are excluded from Git.
