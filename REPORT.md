# Technical Report — Deskline

## Submission profile

- **Domain:** `corporate_enterprise`
- **Devpost project:** Deskline (`slate-offline-ai-teacher-assistant-for-rural-schools`)
- **Load-bearing discipline:** education
- **Model:** Qwen2.5-1.5B-Instruct, GGUF Q4_K_M
- **Runtime:** CPU-only `llama.cpp`; the ADTC profiler and audit environment provide the evaluation runtime through their documented system prerequisites

## Problem and users

Teachers, school administrators, and education officers routinely convert curriculum documents, circulars, attendance summaries, and policy notes into operational documents. In low-connectivity settings, a cloud-only assistant can be unavailable, costly to access, or unsuitable for records that should remain on the institution's laptop.

This project performs three bounded document operations locally:

1. convert supplied curriculum excerpts into structured lesson plans;
2. extract roles, obligations, dates, and reporting frequencies from school policies;
3. draft administrative summaries grounded in text supplied by the user.

The education pairing is load-bearing because both evaluation prompts require education-specific source material and outputs used in school operations. The model runner explicitly instructs the model not to invent missing curriculum or policy facts.

## Architecture

Qwen2.5-1.5B-Instruct was selected because its 1.78 billion parameters provide more capacity than sub-billion models while remaining practical for CPU inference. Q4_K_M reduces the public model file to 1,117,320,736 bytes. The measured process peak is below 1.9 GB on the development profile, leaving substantial headroom below the 7,000 MB limit.

The local entry point fixes GPU layers to zero, uses four CPU threads, and limits the context to 4,096 tokens. The model and prompts remain on disk and in local process memory during inference. Network access occurs only when the operator explicitly runs `download_model.sh` before inference.

Sub-billion models offer lower latency but less capacity for long structured documents. Models at 3B and above require more memory bandwidth on the target CPU class. Higher-precision quantization increases model size, while lower-bit quantization can reduce output quality.

## Reproducibility

The downloader uses the public Qwen Hugging Face repository and verifies:

- expected size: `1,117,320,736` bytes;
- SHA-256: `6a1a2eb6d15622bf3c96857206351ba97e1af16c30d7a74ee38970e434e9407e`;
- file signature: `GGUF`.

`verify_submission.sh` checks metadata structure, prompt count, shell syntax, Git exclusions, and model integrity without making a network request when the verified model is already present.

## Measurements

Measurements were produced by `adtc-profiler 0.1.0` on an Intel i7-7600U CPU using CPU inference. The host had 15 GB of installed RAM; eligibility is supported by measured process RSS rather than installed capacity.

| Metric | Observed result |
|---|---:|
| Peak RSS | 1,826.75–1,827.42 MB |
| Steady-state RSS | 1,714.68–1,768.71 MB |
| Generation throughput | 10.36–16.01 tokens/s |
| First-token latency, 512-token prompt | 14,398.27–23,025.50 ms |
| ARC-Easy, 50 samples, `acc_norm` | 0.74 |
| Parameter count | 1,777,088,000 |
| Parameter-claim validation | passed |

Throughput varied with machine temperature; thermal throttling was detected during profiling. The memory result remained below 27% of the 7,000 MB ceiling. The final participant report should be regenerated from the exact committed revision after the machine has cooled so the report and Git commit identifier describe the same submission state.

## Limitations

The declared language scope is English. Generated lesson plans and policy summaries require human review, especially where the source text is incomplete or an institutional decision depends on local rules not included in the prompt. The 4,096-token operational context favors bounded document sections rather than entire curriculum volumes in one pass.
