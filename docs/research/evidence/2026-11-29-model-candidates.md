# Model candidates for first Orange Pi 6 Plus LLM tests

- Date: 2026-11-29 (updated 2026-12-09)
- Status: pinned to exact GGUF files and hashes. No hardware validation yet.
- Previous draft listed Qwen3.5 and Qwen3. Those names were not pinned to a file. This version replaces them with Qwen2.5 files that have a visible hash.

## Selection rule

- Use GGUF models with llama.cpp.
- Start with small instruct models. Measure quality, tok/s, TTFT, RSS, and thermals.
- Record the exact file name, quantization, size, and SHA256 before download.
- Keep one 3B-class model, one 7B-class model, and one alternative family.

## Pinned candidates

All sizes are bytes. All hashes are the Hugging Face LFS SHA256 for the file.

| Priority | Model | Quant | File | Size | SHA256 |
|---:|---|---|---:|---:|---|
| 1 | Qwen2.5-3B-Instruct | Q4_K_M | `qwen2.5-3b-instruct-q4_k_m.gguf` | 2,104,932,768 | `626b4a6678b86442240e33df819e00132d3ba7dddfe1cdc4fbb18e0a9615c62d` |
| 2 | Qwen2.5-7B-Instruct | Q4_K_M | `Qwen2.5-7B-Instruct-Q4_K_M.gguf` | 4,683,074,240 | `65b8fcd92af6b4fefa935c625d1ac27ea29dcb6ee14589c55a8f115ceaaa1423` |
| 3 | Phi-3.5-mini-instruct | Q4_K_M | `Phi-3.5-mini-instruct-Q4_K_M.gguf` | 2,393,232,672 | `e4165e3a71af97f1b4820da61079826d8752a2088e313af0c7d346796c38eff5` |
| 4 | DeepSeek-R1-Distill-Qwen-7B | Q4_K_M | `DeepSeek-R1-Distill-Qwen-7B-Q4_K_M.gguf` | 4,683,073,504 | `731ece8d06dc7eda6f6572997feb9ee1258db0784827e642909d9b565641937b` |

### Repos and URLs

| Model | Repo | Direct file URL |
|---|---|---|
| Qwen2.5-3B-Instruct | `Qwen/Qwen2.5-3B-Instruct-GGUF` | `https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/main/qwen2.5-3b-instruct-q4_k_m.gguf` |
| Qwen2.5-7B-Instruct | `bartowski/Qwen2.5-7B-Instruct-GGUF` | `https://huggingface.co/bartowski/Qwen2.5-7B-Instruct-GGUF/resolve/main/Qwen2.5-7B-Instruct-Q4_K_M.gguf` |
| Phi-3.5-mini-instruct | `bartowski/Phi-3.5-mini-instruct-GGUF` | `https://huggingface.co/bartowski/Phi-3.5-mini-instruct-GGUF/resolve/main/Phi-3.5-mini-instruct-Q4_K_M.gguf` |
| DeepSeek-R1-Distill-Qwen-7B | `bartowski/DeepSeek-R1-Distill-Qwen-7B-GGUF` | `https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-7B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-7B-Q4_K_M.gguf` |

### Official Qwen 7B alternative

The official repo splits the 7B Q4_K_M file into two parts. Use it if official provenance matters more than single-file handling.

| File | Size | SHA256 |
|---|---:|---|
| `qwen2.5-7b-instruct-q4_k_m-00001-of-00002.gguf` | 3,993,201,344 | `dfce12e3862a5283ccfb88221b48480e58745165de856439950d0f22590580db` |
| `qwen2.5-7b-instruct-q4_k_m-00002-of-00002.gguf` | 689,872,288 | `539cf93f78e887edea1c04e2d7d8cdaca9d01dae9c9025bcb8accbe29df3d72a` |

Repo: `https://huggingface.co/Qwen/Qwen2.5-7B-Instruct-GGUF`.

## llama.cpp pin

| Field | Value |
|---|---|
| Project | `ggml-org/llama.cpp` |
| Recommended tag | `v1.1.1` |
| Tag date | 2026-12-04 |
| Commit | `1579b02545274244eb159d204218d8dfab37baf0` |
| Release page | `https://github.com/ggml-org/llama.cpp/releases/tag/v1.1.1` |

- Use the `v1.1.1` tag for a reproducible build.
- Newer rolling builds exist, for example `b13107` on 2026-12-09. Use a rolling build only to test a specific fix.
- Build with Vulkan when the GPU path works: `cmake -B build -DGGML_VULKAN=ON`.
- Build with CPU only as the fallback: `cmake -B build`.

## How to obtain and verify

```bash
# Example: Qwen2.5-3B official single file
FILE=qwen2.5-3b-instruct-q4_k_m.gguf
URL=https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/main/$FILE
curl -fL -o "$FILE" "$URL"
sha256sum "$FILE"
# Expect: 626b4a6678b86442240e33df819e00132d3ba7dddfe1cdc4fbb18e0a9615c62d
```

Or use the Hugging Face CLI:

```bash
hf download Qwen/Qwen2.5-3B-Instruct-GGUF qwen2.5-3b-instruct-q4_k_m.gguf --local-dir models
```

## Why this order

1. Qwen2.5-3B is small enough for a fast first pass on CPU. It fits thermal and RAM limits with margin.
2. Qwen2.5-7B gives the quality target if the 3B is too weak. The 4.68 GB file fits 16GB RAM with the OS.
3. Phi-3.5-mini is a different family. It tests tokenizer and chat-template differences.
4. DeepSeek-R1-Distill-Qwen-7B is optional. It tests reasoning output and a longer answer pattern. It is not a first-line chat model.

## Do not do now

- Do not download large model files in this repo.
- Do not claim performance before measured runs.
- Do not assume the NPU path. Keep the test on CPU and Vulkan.
